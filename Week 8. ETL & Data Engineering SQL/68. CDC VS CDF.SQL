Here is the unified structure for **Change Data Capture (CDC)** and **Change Data Feed (CDF)**, showcasing how they read changes from a staging/log layer and apply them to a final target table using metadata operation flags.

---

## 1. Change Data Capture (CDC) Implementation

CDC operates at the **database engine level** by reading transaction logs (like Postgres WAL or MySQL binlogs). When applying these logs from a staging/log table to a target table, we evaluate the action flag (`I` for Insert, `U` for Update, `D` for Delete).

### The SQL Implementation

```sql
-- Step 1: Process raw database transaction logs applied to the target table
MERGE INTO dim_customers AS target
USING stg_cdc_log AS staging
ON (target.customer_id = staging.customer_id)

-- Scenario A: The log captures a delete operation
WHEN MATCHED AND staging.cdc_operation_metadata = 'D' THEN
    DELETE

-- Scenario B: The log captures an update operation
WHEN MATCHED AND staging.cdc_operation_metadata = 'U' THEN
    UPDATE SET 
        target.customer_name = staging.customer_name,
        target.email = staging.email,
        target.region = staging.region

-- Scenario C: The log captures a new insert operation
WHEN NOT MATCHED AND staging.cdc_operation_metadata = 'I' THEN
    INSERT (customer_id, customer_name, email, region)
    VALUES (staging.customer_id, staging.customer_name, staging.email, staging.region);

```

* **Pros:** Zero impact on application performance; captures hard deletes natively from the database engine.
* **Cons:** Requires deep database-level permissions and specific log-scraping tools (like Debezium).

---

## 2. Change Data Feed (CDF) Implementation

CDF operates at the **storage/application layer** (like Databricks Delta Lake). Instead of generic logs, it exposes a structured stream containing the exact state of the data before and after a change, using systemic metadata flags (`insert`, `update_preimage`, `update_postimage`, `delete`).

To update our target table efficiently, we only care about the **final look** of the data—which means we filter for `insert` and `update_postimage`.

### The SQL Implementation

```sql
-- Step 1: Read and filter the Change Data Feed stream for actionable states
WITH cdf_filtered_delta AS (
    SELECT 
        customer_id,
        customer_name,
        email,
        region,
        _change_type,
        _commit_timestamp,
        -- Rank changes so we only apply the absolute latest state per customer
        ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY _commit_timestamp DESC) as rn
    FROM stg_cdf_feed
    WHERE _change_type IN ('insert', 'update_postimage', 'delete')
)
-- Step 2: Merge the latest feed state into the Target Table
MERGE INTO dim_customers AS target
USING (SELECT * FROM cdf_filtered_delta WHERE rn = 1) AS staging
ON (target.customer_id = staging.customer_id)

-- Scenario A: The row was explicitly deleted in the data lake
WHEN MATCHED AND staging._change_type = 'delete' THEN
    DELETE

-- Scenario B: The row was modified (we use the postimage to update target)
WHEN MATCHED AND staging._change_type = 'update_postimage' THEN
    UPDATE SET 
        target.customer_name = staging.customer_name,
        target.email = staging.email,
        target.region = staging.region

-- Scenario C: The row is brand new
WHEN NOT MATCHED AND staging._change_type = 'insert' THEN
    INSERT (customer_id, customer_name, email, region)
    VALUES (staging.customer_id, staging.customer_name, staging.email, staging.region);

```

### Explanation of the Mechanics:

* **The Preimage vs. Postimage:** CDF logs two rows for every single update: `update_preimage` (what the row looked like *before*) and `update_postimage` (what it looks like *now*). We intentionally bypass the preimage because we only need the newest values to update our target.
* **The Window Function (`ROW_NUMBER`):** If a customer record changes 5 times within a single batch run, CDF will capture all 5 changes. The `ROW_NUMBER()` filter guarantees we only merge the latest, most up-to-date state into our target database.