Here is the unified structure for implementing **Deduplication using `ROW_NUMBER()**`, showcasing the difference between a raw staging table containing duplicate streaming events and how we isolate clean records to load into our final target table.

---

## 1. The Raw Staging Table vs. The Deduplication Logic

Streaming ingestion pipelines or frequent webhooks often land duplicate events in your staging table (`stg_web_logs`). To prevent polluting your target analytical table (`fact_web_clicks`), you use a Common Table Expression (CTE) with a window function to assign an incremental integer to rows within specific data clusters.

Depending on your business logic, you will sort the sequence differently:

* **`ORDER BY timestamp DESC`**: Keeps the **latest/most recent** event.
* **`ORDER BY timestamp ASC`**: Keeps the **earliest/first** event.

### The SQL Implementation

```sql
-- Step 1: Use a CTE to isolate and flag duplicate rows inside the staging data
WITH deduplicated_staging AS (
    SELECT 
        event_id,
        user_id,
        action,
        timestamp,
        -- Sequence rows within the same event/user cluster, starting with the earliest entry
        ROW_NUMBER() OVER (
            PARTITION BY event_id, user_id, action 
            ORDER BY timestamp ASC
        ) AS row_num
    FROM stg_web_logs
)
-- Step 2: Insert only the clean, distinct records (row_num = 1) into the target table
INSERT INTO fact_web_clicks (event_id, user_id, action, timestamp)
SELECT 
    event_id, 
    user_id, 
    action, 
    timestamp
FROM deduplicated_staging
WHERE row_num = 1;

```

* **Pros:** Extremely reliable; handles complex duplicates where records are mostly identical but arrive at slightly different times.
* **Cons:** Sorting large partitions in memory can cause performance bottlenecks if the staging volume is massive without proper clustering keys.

---

## 2. Deduplicating and Merging Directly into a Target Table

In real-world data lakehouses, you often want to deduplicate your staging layer *while* simultaneously merging those records into an existing target table so you don't create duplicates there either.

### The SQL Implementation

```sql
-- Step 1: Wrap the staging deduplication into a subquery inside a MERGE statement
MERGE INTO fact_web_clicks AS target
USING (
    SELECT event_id, user_id, action, timestamp
    FROM (
        SELECT event_id, user_id, action, timestamp,
               ROW_NUMBER() OVER (PARTITION BY event_id, user_id, action ORDER BY timestamp ASC) AS rn
        FROM stg_web_logs
    ) sub
    WHERE rn = 1
) AS staging
ON (target.event_id = staging.event_id AND target.user_id = staging.user_id)

-- Scenario A: If it somehow already exists in the target, update the timestamp to the earliest known
WHEN MATCHED THEN
    UPDATE SET 
        target.action = staging.action,
        target.timestamp = staging.timestamp

-- Scenario B: If it is completely new to our target table, insert it safely
WHEN NOT MATCHED THEN
    INSERT (event_id, user_id, action, timestamp)
    VALUES (staging.event_id, staging.user_id, staging.action, staging.timestamp);

```

### Explanation of the Mechanics:

* **The `PARTITION BY` Boundary:** This acts like a temporary `GROUP BY`. It groups rows that share the exact same `event_id`, `user_id`, and `action`.
* **The Sequence Filter Rule (`WHERE rn = 1`):** The query engine assigns `1` to the row that matches your sorting rule (`ORDER BY timestamp ASC`). Any duplicate rows that arrive later get assigned `2`, `3`, `4`, etc., and are completely discarded by the outer filter. This guarantees that only one unique record per event enters your target table.