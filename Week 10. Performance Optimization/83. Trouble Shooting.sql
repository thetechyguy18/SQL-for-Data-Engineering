Troubleshooting: Why is a Query Slow?
When an application query bogs down, it's typically caused by one of these anti-patterns:

1. Non-SARGable Queries (Search Argument Able)
Applying functions to columns in the WHERE clause forces a full table scan because the engine cannot use the index pre-calculation.

SQL
-- ❌ SLOW (Non-SARGable: Index cannot be used)
SELECT * FROM Orders WHERE YEAR(OrderDate) = 2026;

--  FAST (SARGable: Index can be used)
SELECT * FROM Orders WHERE OrderDate >= '2026-01-01' AND OrderDate <= '2026-12-31';
2. Missing Indexes or SELECT *
Fetching all columns (SELECT *) can ruin index optimization by forcing heavy disk lookups instead of utilizing covering indexes.

3. Implicit Data Type Conversion
If a column is a VARCHAR but your query passes an INT, the database engine transforms every single row to match the types, bypassing the index.

5. Partitioning
Partitioning breaks down a massive table into smaller, more manageable physical pieces (partitions), while keeping a single logical interface for the user.

Partition Pruning: The query optimizer skips reading partitions that don't match the filtering criteria, radically boosting speed.

SQL
-- Example: PostgreSQL Range Partitioning by Year
CREATE TABLE Sales (
    SalesID INT,
    SaleDate DATE,
    Amount DECIMAL(10,2)
) PARTITION BY RANGE (SaleDate);

-- Create physical partition chunks
CREATE TABLE Sales_2025 PARTITION OF Sales
    FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');

CREATE TABLE Sales_2026 PARTITION OF Sales
    FOR VALUES FROM ('2026-01-01') TO ('2027-01-01');