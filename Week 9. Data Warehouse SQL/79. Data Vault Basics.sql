Data Vault Basics
Unlike Kimball (Star Schema) which is optimized for user queries and BI reporting, Data Vault 2.0 is an agile modeling methodology designed specifically for enterprise data warehouse (EDW) ingestion, offering auditing, historical tracking, and parallel loading capabilities.

It splits data into three distinct architectural core components:

1. Hubs
Represent core business concepts (e.g., Customer, Product, Invoice). They contain a business key, a surrogate/hash key, and load metadata. No descriptive context is stored here.

Columns: hk_customer_hash, customer_id (Business Key), load_date, record_source.

2. Links
Represent relationships or transactions between Hubs. They act as the physical mapping components.

Columns: hk_link_hash, hk_customer_hash (FK), hk_store_hash (FK), load_date, record_source.

3. Satellites
Store the descriptive attributes, contexts, and history of either a Hub or a Link. All change-tracking happens here. If a customer's address changes, a new row is appended to the Customer Satellite.

Columns: hk_customer_hash (FK), customer_name, email, address, load_date, load_end_date, record_source.

Which of these architectures or components are you looking to implement or optimize for your current data pipelines?