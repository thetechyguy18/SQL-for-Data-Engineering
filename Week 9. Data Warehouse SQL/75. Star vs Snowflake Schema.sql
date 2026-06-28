Star Schema vs. Snowflake Schema
Star Schema
In a Star Schema, the fact table sits at the center, directly connected to denormalized dimension tables. It resembles a star shape.

Pros: Highly optimized for query performance (fewer JOINs), simple for BI tools to navigate.

Cons: Data redundancy in dimensions (since they are denormalized).

Example: fact_sales connects directly to dim_product, where dim_product contains both product info and its sub-category/category text directly in the same row.

Snowflake Schema
A Snowflake Schema is an extension of the Star Schema where dimension tables are normalized into multiple related tables to reduce data redundancy.

Pros: Saves storage space, easier to maintain data integrity.

Cons: Slower query performance because it requires complex, multi-level JOINs.

Example: fact_sales connects to dim_product, which joins to dim_subcategory, which further joins to dim_category