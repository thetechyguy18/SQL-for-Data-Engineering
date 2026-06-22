-- Finding **missing IDs** (also known as gaps in sequential IDs) is a common task when auditing databases. It helps you find deleted records, failed transaction inserts, or sequence jumps in auto-incrementing primary keys (like invoice numbers, user IDs, or order tracking numbers).

-- The strategy is exactly like finding missing dates: you generate a perfect, unbroken sequence of numbers, and then check which ones are missing from your actual table.

-- ---

-- ## 1. Setup (The Problem)

-- Let's assume we have an `orders` table where some IDs are missing because those orders were deleted or rolled back (notice IDs **3** and **6** are missing):

-- ```sql
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    amount DECIMAL(10,2)
);

INSERT INTO orders VALUES (1, 50.00), (2, 30.00), (4, 99.00), (5, 15.00), (7, 45.00);

-- ```

-- ---

-- ## 2. The Solution: Finding the Gaps

-- We can find the missing IDs by generating a complete sequence from the minimum ID (1) to the maximum ID (7) and using a `LEFT JOIN` to see where the actual data returns `NULL`.

-- ### Modern MySQL 8.0+ / PostgreSQL / SQL Server (Using a Recursive CTE)

-- ```sql
WITH RECURSIVE CompleteSequence AS (
    -- 1. Start at the lowest ID currently in your table
    SELECT MIN(order_id) AS seq_id FROM orders
    UNION ALL
    -- 2. Increment by 1 up to the highest ID in your table
    SELECT seq_id + 1 
    FROM CompleteSequence 
    WHERE seq_id < (SELECT MAX(order_id) FROM orders)
)
-- 3. Find the IDs in the sequence that do NOT exist in the orders table
SELECT s.seq_id AS missing_id
FROM CompleteSequence s
LEFT JOIN orders o ON s.seq_id = o.order_id
WHERE o.order_id IS NULL;

```

-- **Expected Result:**

-- | missing_id |
-- | --- |
-- | 3 |
-- | 6 |

-- ---

-- ## 3. Alternative: The Quick "Lead/Lag" Method (No Sequence Generated)

-- If your table is massive and generating a sequence of millions of numbers is too slow, you can use the `LEAD()` window function to look ahead to the next available ID. If the next ID is greater than the current ID + 1, you've found a gap.

-- ```sql
SELECT 
    order_id AS gap_start_after,
    (next_id - 1) AS gap_end_before
FROM (
    SELECT 
        order_id, 
        LEAD(order_id) OVER (ORDER BY order_id) AS next_id
    FROM orders
) AS T
WHERE next_id - order_id > 1;

-- ```

-- **Expected Result:**

-- | gap_start_after | gap_end_before |
-- | --- | --- |
-- | 2 | 4 |
-- | 5 | 7 |

-- ---

-- ## 💡 Use Case Summary

-- * Use the **Recursive CTE method** if you need a clean, literal list of every single individual missing ID number.
-- * Use the **`LEAD()` method** on massive datasets where you just need to know the *range* of where data gaps start and end.