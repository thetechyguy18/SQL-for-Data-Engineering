Slowly Changing Dimensions (SCD)
SCDs handle how changes to dimension attributes are tracked over time. While there are types 0 through 6, the three most critical types are:

SCD Type 1: Overwrite
The old data is overwritten with new data. No historical tracking.

Use Case: Correcting a typo or data entry error.

Example: * Original: User_ID: 99, City: Chicago

Update: User moves to New York.

Result: User_ID: 99, City: New York (The fact that they ever lived in Chicago is permanently lost).

SCD Type 2: Add a New Row (Historical Tracking)
A new record is inserted with a new surrogate key whenever a change occurs. Split-time tracking columns (valid_from, valid_to, is_current) are used.

Use Case: Crucial for accurate historical reporting (e.g., sales shouldn't retroactively shift regions).

Example:customer_key (SK),customer_id,city,valid_from,valid_to,is_current
101,C99,Chicago,2025-01-01,2026-06-28,False
504,C99,New York,2026-06-29,9999-12-31,True

SCD Type 3: Add a New Column
The current and previous values are kept in the same row by adding an "original" or "previous" column. It tracks limited history (usually just the last change).

Example:customer_id,current_city,previous_city,change_date
C99,New York,Chicago,2026-06-29