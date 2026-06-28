Here is the unified structure for **Slowly Changing Dimensions (SCD)** Type 1 and Type 2, demonstrating how data moves from a staging table containing the latest updates into a historical target dimension table.

---

## 1. SCD Type 1 Implementation (Overwrite History)

SCD Type 1 does not retain historical changes. If an attribute (like a customer's region) changes in the staging table, the existing record in the target table is updated in place, completely overwriting the old value.

### The SQL Implementation

```sql
-- Step 1: Merge staging updates directly into the target table, overwriting old data
MERGE INTO dim_customers AS target
USING stg_customers AS staging
ON (target.customer_id = staging.customer_id)

-- Scenario A: The customer exists, so overwrite their old attributes with new values
WHEN MATCHED THEN
    UPDATE SET 
        target.customer_name = staging.customer_name,
        target.email = staging.email,
        target.region = staging.region

-- Scenario B: The customer is new, so insert the record
WHEN NOT MATCHED THEN
    INSERT (customer_id, customer_name, email, region)
    VALUES (staging.customer_id, staging.customer_name, staging.email, staging.region);

```

* **Pros:** Simple to design; keeps target tables small and easy to query.
* **Cons:** Destroys historical context. You cannot track what a customer's region was prior to the update.

---

## 2. SCD Type 2 Implementation (Track History with Timestamps)

SCD Type 2 tracks history by keeping the old record and creating a brand-new row for the change. It uses tracking metadata columns: `valid_from`, `valid_to`, and `is_active`.

To handle this cleanly in a single script, a common pattern is to split the staging data into two actions: **updating/closing** old active records and **inserting** new active records.

### The SQL Implementation

```sql
-- Step 1: Handle existing active records that have changes (Close the old history window)
UPDATE dim_customers AS target
SET 
    target.valid_to = '2026-06-29 00:00:00', -- Close out the old record at current runtime
    target.is_active = FALSE
FROM stg_customers AS staging
WHERE target.customer_id = staging.customer_id
  AND target.is_active = TRUE
  AND (
      target.customer_name <> staging.customer_name OR 
      target.email <> staging.email OR 
      target.region <> staging.region
  );

-- Step 2: Insert the new versions of changed records AND brand new customer records
INSERT INTO dim_customers (
    customer_id, 
    customer_name, 
    email, 
    region, 
    valid_from, 
    valid_to, 
    is_active
)
SELECT 
    staging.customer_id,
    staging.customer_name,
    staging.email,
    staging.region,
    '2026-06-29 00:00:00' AS valid_from, -- Starts being active right now
    '9999-12-31 23:59:59' AS valid_to,   -- Open-ended future date
    TRUE AS is_active
FROM stg_customers AS staging
LEFT JOIN dim_customers AS target
  ON staging.customer_id = target.customer_id 
  AND target.is_active = TRUE
-- Insert if it's a brand new customer OR if the active record's attributes don't match staging
WHERE target.customer_id IS NULL 
   OR target.customer_name <> staging.customer_name
   OR target.email <> staging.email
   OR target.region <> staging.region;

```

### Explanation of the Mechanics:

* **The Logically Closed Row (Step 1):** Instead of deleting or overwriting, we look for records where the staging data differs from our current active row. We "soft-close" the current row by changing `is_active` to `FALSE` and setting `valid_to` to the exact timestamp of the pipeline execution.
* **The Open-Ended Future Row (Step 2):** We insert the brand-new data state from staging. This new row is given a `valid_from` matching the pipeline execution time, and a `valid_to` set to a distant future placeholder (like `9999-12-31`) to show it is the currently active profile.