Here is a complete, unified look at how Full and Incremental loads work when moving data from a **Staging Table (`stg_customers`)** to a **Target/Base Table (`dim_customers`)**.

---

## 1. The Full Load Strategy (Truncate & Load)

In a Full Load, you completely wipe out the existing data in the target table and replace it with a fresh snapshot from the staging table. This is simple but can be resource-intensive for large datasets.

### The SQL Implementation

```sql
-- Step 1: Empty the target table completely
TRUNCATE TABLE dim_customers;

-- Step 2: Insert everything from the staging table
INSERT INTO dim_customers (
    customer_id, 
    customer_name, 
    email, 
    region, 
    last_updated
)
SELECT 
    customer_id, 
    customer_name, 
    email, 
    region, 
    last_updated
FROM stg_customers;

```

* **Pros:** Easy to maintain; automatically handles hard deletes from the source system.
* **Cons:** Highly inefficient for millions of rows; causes temporary downtime/empty tables during the transaction if not wrapped properly.

---

## 2. The Incremental Load Strategy (Staging vs. Base Table)

In an Incremental Load, the Staging table acts as a temporary landing zone containing *only* the data that has changed or been created since the last pipeline run. We use a **High-Watermark** timestamp to grab these changes, and then use an `UPSERT` (Merge) logic to update existing records or insert new ones into the Base table.

### The SQL Implementation (Using a MERGE Statement)

```sql
-- Step 1: Assume our High-Watermark variable holds the last run time
-- '2026-06-27 00:00:00'
-- (The staging table would ideally be populated with rows where last_updated > this timestamp)

-- Step 2: Merge the Staging delta into the Base/Target Table
MERGE INTO dim_customers AS target
USING stg_customers AS staging
ON (target.customer_id = staging.customer_id)

-- Scenario A: The record already exists, so update it with the new details
WHEN MATCHED AND staging.last_updated > target.last_updated THEN
    UPDATE SET 
        target.customer_name = staging.customer_name,
        target.email = staging.email,
        target.region = staging.region,
        target.last_updated = staging.last_updated

-- Scenario B: The record is brand new, so insert it
WHEN NOT MATCHED THEN
    INSERT (customer_id, customer_name, email, region, last_updated)
    VALUES (staging.customer_id, staging.customer_name, staging.email, staging.region, staging.last_updated);

```

### Explanation of the Mechanics:

* **The Delta Isolation:** The staging table only holds the "delta" (new/changed records) filtered by your High-Watermark.
* **The `MATCHED` Clause:** If a `customer_id` from staging already exists in the base table, it means an update occurred (e.g., a customer changed their email). The query overwrites the old data.
* **The `NOT MATCHED` Clause:** If the `customer_id` doesn't exist in the base table yet, it’s a brand-new customer profile, so it gets appended as a new row.