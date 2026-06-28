Here is the unified structure for implementing an **Upsert (MERGE)** operation, showcasing how a Staging table acts as the source data layer to update or insert records atomically into your Target table.

---

## 1. Traditional Upsert Logic (Separate Actions)

Before modern `MERGE` statements became widely supported, data pipelines handled upserts by splitting the logic into two separate, non-atomic database steps: an `UPDATE` statement followed by an `INSERT` statement.

### The SQL Implementation

```sql
-- Step 1: Update rows that already exist in the target table
UPDATE dim_customers AS target
SET 
    target.customer_name = staging.customer_name,
    target.region = staging.region
FROM stg_customers AS staging
WHERE target.customer_id = staging.customer_id;

-- Step 2: Insert rows that do not exist in the target table
INSERT INTO dim_customers (customer_id, customer_name, region, is_active)
SELECT 
    staging.customer_id, 
    staging.customer_name, 
    staging.region, 
    TRUE AS is_active
FROM stg_customers AS staging
LEFT JOIN dim_customers AS target 
  ON staging.customer_id = target.customer_id
WHERE target.customer_id IS NULL;

```

* **Pros:** Highly compatible across legacy relational databases that lack native `MERGE` engine capabilities.
* **Cons:** Inefficient and prone to race conditions. The database engine has to scan and scan again across two completely separate transactions.

---

## 2. Modern Atomic Upsert Logic (The MERGE Statement)

The native `MERGE` statement combines both operations into a single, atomic pass. The engine compares the **Staging Table** against the **Target Table** concurrently, executing conditional branches depending on whether a matching key is found.

### The SQL Implementation

```sql
-- Execute an atomic upsert from the Staging table into the Target table
MERGE INTO dim_customers AS target
USING stg_customers AS staging
ON (target.customer_id = staging.customer_id)

-- Scenario A: If the natural key matches, overwrite the mutable attributes
WHEN MATCHED THEN
    UPDATE SET 
        target.customer_name = staging.customer_name,
        target.region = staging.region

-- Scenario B: If the key doesn't exist, generate metadata and insert the row
WHEN NOT MATCHED THEN
    INSERT (customer_hk, customer_id, customer_name, region, is_active)
    VALUES (
        MD5(CAST(staging.customer_id AS VARCHAR)), -- Generate a Hash Key for indexing
        staging.customer_id, 
        staging.customer_name, 
        staging.region, 
        TRUE
    );

```

### Explanation of the Mechanics:

* **The `ON` Join Criteria:** This acts as a logical bridge. The query engine matches records based on a unique identifier (`customer_id`).
* **Atomic Integrity:** Because it executes as a single statement, the target table is locked once, avoiding data inconsistency problems that can occur when running disconnected `UPDATE` and `INSERT` steps.
* **Surrogate/Hash Key Generation (`customer_hk`):** In contemporary data warehousing architecture (like Data Vault or Kimball dimensional modeling), generating a deterministic MD5 hash key on insertion provides a fast, fixed-width index for down-stream relationship joining.