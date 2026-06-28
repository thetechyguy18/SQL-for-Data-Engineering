Specialized Fact Tables
Factless Fact Table
A fact table that contains no numerical metrics or measures. It only contains foreign keys representing the occurrence of an event or a relationship.

Type 1 (Event Tracking): Logs that an event happened.

Example: Student attendance. fact_attendance(date_key, student_key, course_key). There is no numeric value to sum up; the value is simply the fact that the student was there.

Type 2 (Coverage): Maps relationships to show what should happen.

Example: Product promotion tracking. fact_promo_coverage(product_key, store_key, promo_key) to track which items were on sale at which store, even if none were sold.

Aggregate Fact Tables
A pre-calculated summary table built from an atomic (grain-level) fact table. It is used to accelerate BI dashboard performance for high-level queries.

Example: Instead of querying billions of rows in fact_sales for annual reports, an ETL pipeline aggregates the data into fact_sales_monthly_summary(year, month, product_key, total_monthly_revenue)