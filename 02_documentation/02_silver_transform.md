# 02 – Silver Layer Transformation

## 1 Customer Transformation

### Hybrid Transformation Approach

The customer dataset uses a hybrid approach combining SQL prepared views and SSIS Data Flow transformations. The prepared view handles initial cleansing and standardization, while SSIS performs additional transformations, validation, error routing, and loading.

### 1. SQL Prepared View

**View:** [silver].[vw_customers_prepared]  
**Source:** [olist_dwh].[bronze].[customers]

The prepared view performs the following operations:

- Trims unnecessary spaces from customer city and state values.
- Standardizes ZIP prefixes by removing spaces, adding leading zeros where necessary, and converting them to CHAR(5).
- Retains customer identifiers.
- Preserves dwh_load_ts, dwh_source_file, and dwh_batch_id for data lineage.

Proper-case city formatting and uppercase state conversion are handled later in SSIS.

### 2. SSIS Data Flow

**Data Flow Task:** 04_load_silver_customers

The Data Flow reads from [silver].[vw_customers_prepared] and performs the following operations:

| Component | Responsibility |
|---|---|
| ole_src_customers_prepared_view | Reads prepared customer records from the SQL view in olist_dwh. |
| data_conversion_customer_identifiers | Converts customer identifier columns to the required data types. |
| derived_column_customer_state_uppercase | Converts customer state values to uppercase. |
| script_component_customer_city_proper_case | Applies proper-case formatting to customer city values. |
| conditional_split_customer_validity | Separates valid customer records from invalid records. |
| ole_dest_silver_customers | Loads valid customer records into the Silver customers table. |
| derived_column_customer_error_metadata | Adds error-related metadata to invalid records before logging. |
| ole_dest_etl_error_rows | Routes invalid records to the ETL error destination. |

### 3. How the Hybrid Approach Works

The SQL view handles initial cleansing, ZIP formatting, and metadata retention. SSIS completes the standardization by converting state values to uppercase, applying proper case to city names, converting identifiers, and separating valid from invalid records.

Valid records proceed to the Silver customers table, while invalid records are routed to etl.error_rows instead of being silently discarded.


# 02 – Silver Layer Transformation

## 2. Sellers Transformation

### Hybrid Transformation Approach

The sellers dataset uses a hybrid approach combining SQL prepared views and SSIS Data Flow transformations. The prepared view handles initial cleansing and standardization, while SSIS performs additional transformations, validation, error routing, and loading.

### 1. SQL Prepared View

**View:** [silver].[vw_sellers_prepared]  
**Source:** [olist_dwh].[bronze].[sellers]

The prepared view performs the following operations:

- Trims unnecessary spaces from seller city and state values.
- Standardizes ZIP prefixes by removing spaces, adding leading zeros where necessary, and converting them to CHAR(5).
- Retains the seller identifier.
- Preserves dwh_load_ts, dwh_source_file, and dwh_batch_id for data lineage.

Proper-case city formatting and uppercase state conversion are handled later in SSIS.

### 2. SSIS Data Flow

**Data Flow Task:** 06_load_silver_sellers

The Data Flow reads from [silver].[vw_sellers_prepared] and performs the following operations:

| Component | Responsibility |
|---|---|
| ole_src_sellers_prepared_view | Reads prepared seller records from the SQL view in olist_dwh. |
| data_conversion_seller_identifiers | Converts seller identifier columns to the required data types. |
| derived_column_seller_state_uppercase | Converts seller state values to uppercase. |
| script_component_seller_city_proper_case | Applies proper-case formatting to seller city values. |
| conditional_split_seller_validity | Separates valid seller records from invalid records. |
| ole_dest_silver_sellers | Loads valid seller records into the Silver sellers table. |
| derived_column_seller_error_metadata | Adds error-related metadata to invalid records before logging. |
| ole_dest_etl_error_rows | Routes invalid records to the ETL error destination. |

### 3. How the Hybrid Approach Works

The SQL view handles initial cleansing, ZIP formatting, and metadata retention. SSIS completes the standardization by converting state values to uppercase, applying proper case to city names, converting seller identifiers, and separating valid from invalid records.

Valid records proceed to the Silver sellers table, while invalid records are routed to etl.error_rows instead of being silently discarded.


