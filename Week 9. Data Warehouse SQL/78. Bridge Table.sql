Bridge Tables
A Bridge Table resolves a many-to-many (M:M) relationship between a fact table and a dimension table, or handles a multi-valued dimension.

Example Scenario: A single bank account (fact_account_balance) can be owned by multiple customers (Joint Account), and a single customer can have multiple accounts.

Implementation: You place a bridge table between the dimension and the fact.

[dim_customer] 1 ----> N [bridge_account_customer] N <---- 1 [fact_account_balance]
Bridge Table Schema Example:
account_key,customer_key,allocation_percentage
A-5501,Cust-12,50.00
A-5501,Cust-13,50.00