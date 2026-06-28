Fact Tables vs. Dimension Tables
At the core of dimensional modeling (Kimball architecture) are Facts (the measurements) and Dimensions (the context).

Fact Tables
Fact tables store the quantitative measurements, metrics, or facts resulting from a business process or event. They consist mostly of numerical values and foreign keys that connect to dimension tables.

Characteristics: High row count (millions/billions), narrow width (few columns), frequently updated with new events.

Example: A fact_sales table tracking retail transactions.

sales_id (PK),date_key (FK),product_key (FK),store_key (FK),quantity_sold,total_revenue
1001,20260629,455,12,2,150.00


Dimension Tables
Dimension tables store the descriptive attributes or context surrounding a business process event (the "who, what, where, when, and why").

Characteristics: Low row count (compared to facts), wide columns (many text attributes), flat text or descriptive fields.

Example: A dim_product table.

product_key (PK),product_name,category,brand,cost_price
455,Ultra Wireless Mouse,Electronics,LogiTech,45.00