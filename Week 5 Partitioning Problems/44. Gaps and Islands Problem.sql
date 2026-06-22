The **Gaps and Islands Problem** is a classic data modeling and advanced SQL dilemma. It occurs when you have a sequence of data points (usually dates or sequential integers) and you need to identify continuous sub-sequences (**Islands**) separated by missing sections (**Gaps**).

Common real-world examples include tracking consecutive user login streaks, finding periods when a server went offline, or detecting empty seats grouped together in a theater row.

---

## 1. Visualizing Gaps vs. Islands

Imagine a sequence of numbers where a few items are missing. Your goal is to group the continuous blocks together so you can calculate their start points, end points, and lengths:

```text
Sequence:  1,  2,  3,  [ ],  [ ],  6,  7,  [ ],  9
Reality:   |— Island 1 —|   Gap    |— Island 2 —| Gap | Island 3 |

```

---

## 2. The Universal Trick: `ROW_NUMBER()` Subtraction

The most elegant and efficient way to solve this in modern SQL uses a fascinating mathematical property of sequences:

> **If you subtract a perfectly sequential row number ($1, 2, 3...$) from a sequence of consecutive values, the resulting difference will remain exactly the same.**

When a gap occurs, the data sequence jumps forward but the row number only increments by 1. This misalignment forces the subtraction to compute a brand-new constant value, automatically starting a new group.

---

## 3. Step-by-Step Practical Problem: Server Uptime

Let's say we track a server's health day-by-day. We want to find out all the periods where the server ran continuously without crashing.

### The Setup

```sql
CREATE TABLE server_status (
    status_date DATE,
    is_online INT
);

INSERT INTO server_status VALUES 
('2026-01-01', 1), -- Active
('2026-01-02', 1), -- Active
('2026-01-03', 1), -- Active
-- Jan 4th & 5th: Server crashed (Gaps)
('2026-01-06', 1), -- Active
('2026-01-07', 1), -- Active
-- Jan 8th: Server crashed (Gap)
('2026-01-09', 1); -- Active

```

### The Solution Query

```sql
WITH SequencedData AS (
    SELECT 
        status_date,
        -- 1. Generate a continuous sequence of integers
        ROW_NUMBER() OVER (ORDER BY status_date) AS rn,
        
        -- 2. Subtract the sequence from the actual date to create our Island ID
        status_date - INTERVAL (ROW_NUMBER() OVER (ORDER BY status_date)) DAY AS island_id
    FROM server_status
    WHERE is_online = 1
)
-- 3. Group by the calculated Island ID to isolate and measure the continuous blocks
SELECT 
    MIN(status_date) AS island_start,
    MAX(status_date) AS island_end,
    COUNT(*) AS consecutive_days_online
FROM SequencedData
GROUP BY island_id
ORDER BY island_start;

```

---

## 4. The Math Revealed Line-by-Line

Look closely at the intermediate table generated inside `SequencedData`. Because the calendar dates and row numbers increase at the exact same speed from Jan 1st to Jan 3rd, the `island_id` calculates to a perfectly stable anchor date (`2025-12-31`):

| status_date | Row Number (`rn`) | `status_date - rn` (**island_id**) | Classification |
| --- | --- | --- | --- |
| **2026-01-01** | 1 | **2025-12-31** | 🏝️ *Island 1* |
| **2026-01-02** | 2 | **2025-12-31** | 🏝️ *Island 1* |
| **2026-01-03** | 3 | **2025-12-31** | 🏝️ *Island 1* |
| *2026-01-04* | *Gap* | *Skipped by WHERE filter* | 🌊 *Gap* |
| *2026-01-05* | *Gap* | *Skipped by WHERE filter* | 🌊 *Gap* |
| **2026-01-06** | 4 | **2026-01-02** *(Changed!)* | 🏝️ *Island 2* |
| **2026-01-07** | 5 | **2026-01-02** | 🏝️ *Island 2* |
| *2026-01-08* | *Gap* | *Skipped by WHERE filter* | 🌊 *Gap* |
| **2026-01-09** | 6 | **2026-01-03** *(Changed!)* | 🏝️ *Island 3* |

### Final Output Summary

| island_start | island_end | consecutive_days_online |
| --- | --- | --- |
| 2026-01-01 | 2026-01-03 | 3 |
| 2026-01-06 | 2026-01-07 | 2 |
| 2026-01-09 | 2026-01-09 | 1 |

---

## 💡 Summary Rule of Thumb

Whenever you are asked to track **streaks**, **ranges**, or **continuous periods** in SQL, do not write complex nested cursor loops. Reach immediately for the **Gaps and Islands method** by pairing `ROW_NUMBER()` with arithmetic subtraction.