-- CLEAR PREVIOUS SESSIONS
DROP TABLE IF EXISTS fact_sales;
DROP TABLE IF EXISTS stg_web_logs;
DROP TABLE IF EXISTS dim_customers;

-- 1. DIM_CUSTOMERS (For Full, Incremental, SCD, Keys, and Early Dimensions)
CREATE TABLE dim_customers (
    customer_hk VARCHAR(32) PRIMARY KEY,     -- Surrogate Hash Key
    customer_id INT,                         -- Natural Business Key
    customer_name VARCHAR(100),
    email VARCHAR(100),
    region VARCHAR(50),
    is_active BOOLEAN,                       -- For SCD Type 1 / Current Check
    valid_from DATE,                         -- For SCD Type 2
    valid_to DATE                            -- For SCD Type 2
);

INSERT INTO dim_customers VALUES 
('4a8a08f09d37b73795649038408b5f33', 101, 'Alice Smith', 'alice@mail.com', 'North', TRUE, '2026-01-01', '9999-12-31'),
('8d5ee315024d943da003dfa10526e0e0', 102, 'Bob Jones', 'bob@mail.com', 'South', TRUE, '2026-01-01', '9999-12-31');

-- 2. STG_WEB_LOGS (For Deduplication with ROW_NUMBER)
CREATE TABLE stg_web_logs (
    event_id INT,
    user_id INT,
    action VARCHAR(50),
    timestamp TIMESTAMP
);

INSERT INTO stg_web_logs VALUES 
(1, 501, 'click_home', '2026-06-28 10:00:00'),
(2, 501, 'click_home', '2026-06-28 10:00:01'), -- Duplicate action within a second
(3, 502, 'view_item',  '2026-06-28 10:05:00'),
(1, 501, 'click_home', '2026-06-28 10:00:00'); -- Explicit exact duplicate record insert

-- 3. FACT_SALES (For Late Arriving Data & Processing)
CREATE TABLE fact_sales (
    sale_id INT PRIMARY KEY,
    sale_date DATE,
    customer_id INT,                         -- Matches Natural Key
    customer_hk VARCHAR(32),                 -- Matches Surrogate Key
    amount DECIMAL(10,2)
);

INSERT INTO fact_sales VALUES 
(2001, '2026-06-25', 101, '4a8a08f09d37b73795649038408b5f33', 150.00);