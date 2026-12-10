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



## 3. Orders Transformation

### Hybrid Transformation Approach

The orders dataset uses a hybrid approach combining SQL prepared views and SSIS Data Flow transformations. The prepared view handles initial data cleansing, timestamp conversion, and delivery flag derivation, while SSIS performs additional standardization, validation, error routing, and loading.

### 1. SQL Prepared View

**View:** [silver].[vw_orders_prepared]  
**Source:** [olist_dwh].[bronze].[orders]

The prepared view performs the following operations:

- Trims unnecessary spaces from order_status and converts values to lowercase.
- Converts all five order timestamp columns to DATETIME2.
- Derives is_delivered using a CASE statement, returning Yes for delivered orders and No for all other statuses.
- Retains order_id and customer_id.
- Preserves dwh_load_ts, dwh_source_file, and dwh_batch_id for data lineage.

### 2. SSIS Data Flow

**Data Flow Task:** 08_load_silver_orders

The Data Flow reads from [silver].[vw_orders_prepared] and performs the following operations:

| Component | Responsibility |
|---|---|
| ole_src_orders_prepared_view | Reads prepared order records from the SQL view in olist_dwh. |
| data_conversion_order_identifiers | Converts order identifier columns to the required data types. |
| derived_column_order_status_and_delivery_flag | Creates order_status_clean by trimming spaces and converting order status to uppercase. It also carries the existing `is_delivered value into the Data Flow as a Boolean output. |
| conditional_split_order_validity | Separates valid order records from invalid records. |
| ole_dest_silver_orders` | Loads valid order records into the Silver orders table. |
| derived_column_order_error_metadata | Adds error-related metadata to invalid records before logging. |
| ole_dest_etl_error_rows | Routes invalid records to the ETL error destination. |

### 3. How the Hybrid Approach Works

The SQL view handles initial order status standardization, converts all five timestamps to DATETIME2, and derives the delivery flag.

SSIS further standardizes order status by converting it to uppercase, prepares the delivery flag as a Boolean output, converts order identifiers, and separates valid from invalid records.

Valid records proceed to the Silver orders table, while invalid records are routed to etl.error_rows instead of being silently discarded.


## 4. Order Items Transformation

### Hybrid Transformation Approach

The order items dataset uses a hybrid approach combining SQL prepared views and SSIS Data Flow transformations. The prepared view handles initial data type standardization, while SSIS performs additional conversions, calculates item values, validates records, routes errors, and loads the data.

### 1. SQL Prepared View

**View:** [silver].[vw_order_items_prepared]  
**Source:** [olist_dwh].[bronze].[order_items]

The prepared view performs the following operations:

- Retains order_id, order_item_id, product_id, and seller_id.
- Converts shipping_limit_date to DATETIME2.
- Converts price and freight_value to DECIMAL(10,2).
- Preserves dwh_load_ts, dwh_source_file, and dwh_batch_id for data lineage.

The calculation of total_item_value is handled later in SSIS.

### 2. SSIS Data Flow

**Data Flow Task:** 10_load_silver_order_items

The Data Flow reads from [silver].[vw_order_items_prepared] and performs the following operations:

| Component | Responsibility |
|---|---|
| ole_src_order_items_prepared_view | Reads prepared order item records from the SQL view in olist_dwh. |
| data_conversion_order_items_identifiers | Converts order item identifier columns to the required data types. |
| data_conversion_order_items_values | Handles monetary column data type conversions for downstream processing. |
| derived_column_total_item_value | Calculates the total item value using the price and freight value columns. |
| conditional_split_order_items_validity | Separates valid order item records from invalid records. |
| ole_dest_silver_order_items | Loads valid records into the Silver order items table. |
| derived_column_order_items_error_metadata | Adds error-related metadata to invalid records before logging. |
| ole_dest_error_order_items | Routes invalid order item records to the error destination. |

### 3. How the Hybrid Approach Works

The SQL view handles initial preparation by retaining the order item identifiers, converting the shipping date to DATETIME2, and standardizing the monetary columns to DECIMAL(10,2).

SSIS performs additional identifier and monetary data type conversions, derives total_item_value using price and freight value, and separates valid from invalid records.

Valid records proceed to the Silver order items table, while invalid records are routed to the order items error destination instead of being silently discarded.



## 5. Order Payments Transformation

### Hybrid Transformation Approach

The order payments dataset uses a hybrid approach combining SQL prepared views and SSIS Data Flow transformations. The prepared view handles initial data type conversion and payment standardization, while SSIS performs additional data conversion, validation, error routing, and loading.

### 1. SQL Prepared View

**View:** [silver].[vw_order_payments_prepared]  
**Source:** [olist_dwh].[bronze].[order_payments]

The prepared view performs the following operations:

- Converts payment_sequential and payment_installments to INT.
- Trims unnecessary spaces from payment_type.
- Replaces not_defined with Unknown.
- Converts payment_value to DECIMAL(10,2).
- Retains order_id.
- Preserves dwh_load_ts, dwh_source_file, and dwh_batch_id for data lineage.

### 2. SSIS Data Flow

**Data Flow Task:** 12_load_silver_order_payments

The Data Flow reads from [silver].[vw_order_payments_prepared] and performs the following operations:

| Component | Responsibility |
|---|---|
| ole_src_order_payments_prepared_view | Reads prepared payment records from the SQL view in olist_dwh. |
| data_conversion_payment_identifiers | Converts payment identifier and sequencing columns to the required data types. |
| conditional_split_payment_validity | Separates valid payment records from invalid records. |
| ole_dest_silver_order_payments | Loads valid payment records into the Silver order payments table. |
| derived_column_payment_error_metadata | Adds error-related metadata to invalid records before logging. |
| ole_dest_etl_error_rows | Routes invalid payment records to the ETL error destination. |

### 3. How the Hybrid Approach Works

The SQL view handles initial payment preparation by converting sequencing and installment columns to INT, standardizing payment types, replacing not_defined with Unknown, and converting payment values to DECIMAL(10,2).

SSIS performs additional data type conversion where required, separates valid from invalid records, and manages the loading and error-routing processes.

Valid records proceed to the Silver order payments table, while invalid records are routed to etl.error_rows instead of being silently discarded.


## 6. Order Reviews Transformation

### Hybrid Transformation Approach

The order reviews dataset uses a hybrid approach combining SQL prepared views and SSIS Data Flow transformations. The prepared view handles deduplication, data type standardization, and comment preservation, while SSIS performs additional identifier conversion, validation, error routing, and loading.

### 1. SQL Prepared View

**View:** [silver].[vw_order_reviews_prepared]  
**Source:** [olist_dwh].[bronze].[order_reviews]

The prepared view performs the following operations:

- Deduplicates review records using review_id and ROW_NUMBER(), retaining the latest record based on review_answer_timestamp, with order_id as a secondary sorting column.
- Converts review_score to TINYINT.
- Converts review_comment_title and review_comment_message to NVARCHAR(MAX) to prevent text truncation.
- Converts review_creation_date and review_answer_timestamp to DATETIME2.
- Retains review_id and order_id.
- Preserves dwh_load_ts, dwh_source_file, and dwh_batch_id for data lineage.

### 2. SSIS Data Flow

**Data Flow Task:** 14_load_silver_order_reviews

The Data Flow reads from [silver].[vw_order_reviews_prepared] and performs the following operations:

| Component | Responsibility |
|---|---|
| ole_src_order_reviews_prepared_view | Reads prepared review records from the SQL view in olist_dwh. |
| data_conversion_review_identifiers | Converts review identifier columns to the required data types. |
| conditional_split_order_reviews_validity | Separates valid review records from invalid records. |
| ole_dest_silver_order_reviews | Loads valid review records into the Silver order reviews table. |
| derived_column_order_review_error_metadata | Adds error-related metadata to invalid records before logging. |
| ole_dest_etl_error_rows | Routes invalid review records to the ETL error destination. |

### 3. How the Hybrid Approach Works

The SQL view handles initial review preparation by removing duplicate records based on review_id, converting review scores to TINYINT, preserving comments as NVARCHAR(MAX), and converting review timestamps to DATETIME2.

SSIS performs additional identifier conversion, separates valid from invalid records, and manages the loading and error-routing processes.

Valid records proceed to the Silver order reviews table, while invalid records are routed to etl.error_rows instead of being silently discarded.



## 7. Products Transformation

### Hybrid Transformation Approach

The products dataset uses a hybrid approach combining SQL prepared views and SSIS Data Flow transformations. The prepared view handles initial cleansing, column name correction, data type conversion, and category translation, while SSIS performs additional identifier conversion, validation, error routing, and loading.

### 1. SQL Prepared View

**View:** [silver].[vw_products_prepared]  
**Source:** [olist_dwh].[bronze].[products]  
**Lookup source:** [olist_dwh].[bronze].[product_category_name_translation]

The prepared view performs the following operations:

- Corrects misspelled column names, changing product_name_lenght to product_name_length and product_description_lenght to product_description_length.
- Converts product attributes to INT and product dimensions to DECIMAL(10,2) using TRY_CONVERT.
- Joins products to the category translation table using product_category_name.
- Replaces missing or empty English category translations with Unknown.
- Preserves dwh_load_ts, dwh_source_file, and dwh_batch_id for data lineage.

### 2. SSIS Data Flow

**Data Flow Task:** 16_load_silver_products

The Data Flow reads from [silver].[vw_products_prepared] and performs the following operations:

| Component | Responsibility |
|---|---|
| ole_src_products_prepared_view | Reads prepared product records from the SQL view in olist_dwh. |
| data_conversion_product_identifiers | Converts product identifier columns to the required data types. |
| conditional_split_product_validity | Separates valid product records from invalid records. |
| ole_dest_silver_products | Loads valid product records into the Silver products table. |
| derived_column_product_error_metadata | Adds error-related metadata to invalid records before logging. |
| ole_dest_etl_error_rows | Routes invalid product records to the shared ETL error destination. |

### 3. How the Hybrid Approach Works

The SQL view handles initial product preparation by correcting misspelled column names, converting numeric product attributes, joining English category translations, and replacing missing or empty translations with Unknown.

SSIS performs additional product identifier conversion, separates valid from invalid records, and manages the loading and error-routing processes.

Valid records proceed to the Silver products table, while invalid records are routed to etl.error_rows instead of being silently discarded.


## 8. Geolocation Transformation

### Hybrid Transformation Approach

The geolocation dataset uses a hybrid approach combining SQL prepared views and SSIS Data Flow transformations. The prepared view handles geographical aggregation and standardization, while SSIS performs additional data type conversion, validation, error routing, and loading.

### 1. SQL Prepared View

**View:** [silver].[vw_geolocation_prepared]  
**Source:** [olist_dwh].[bronze].[geolocation]

The prepared view performs the following operations:

- Groups geographical records by ZIP code prefix, producing one record per prefix.
- Calculates average latitude and longitude and converts them to DECIMAL(12,8).
- Identifies the most frequently occurring city and state for each ZIP prefix.
- Trims unnecessary spaces from city values and converts state values to uppercase.
- Uses alphabetical ordering to resolve ties when cities or states have equal occurrence frequencies.
- Retains the latest dwh_load_ts for data lineage.

### 2. SSIS Data Flow

**Data Flow Task:** 18_load_silver_geolocation

The Data Flow reads from [silver].[vw_geolocation_prepared] and performs the following operations:

| Component | Responsibility |
|---|---|
| ole_src_geolocation_prepared_view | Reads aggregated geographical records from the prepared SQL view in olist_dwh. |
| data_conversion_geolocation_records | Converts geographical data columns to the required data types. |
| conditional_split_geolocation_validity | Separates valid geographical records from invalid records. |
| ole_dest_silver_geolocation | Loads valid geographical records into the Silver geolocation table. |
| derived_column_geolocation_error_metadata | Adds error-related metadata to invalid records before logging. |
| ole_dest_etl_error_rows | Routes invalid geographical records to the shared ETL error destination. |

### 3. How the Hybrid Approach Works

The SQL view handles the main geographical preparation by aggregating latitude and longitude, reducing multiple records to one per ZIP prefix, and identifying the most frequently occurring city and state.

SSIS performs additional data type conversion, separates valid from invalid records, and manages the loading and error-routing processes.

Valid records proceed to the Silver geolocation table, while invalid records are routed to etl.error_rows instead of being silently discarded.


## 9. Product Category Name Translation

### Hybrid Transformation Approach

The product category translation dataset uses a hybrid approach combining SQL prepared views and SSIS Data Flow transformations. The prepared view handles initial cleansing, duplicate removal, and the addition of missing translations, while SSIS performs validation, error routing, and loading.

### 1. SQL Prepared View

**View:** [silver].[vw_product_category_name_translation_prepared]  
**Source:** [olist_dwh].[bronze].[product_category_name_translation]

The prepared view performs the following operations:

- Trims unnecessary spaces from Portuguese and English category names.
- Excludes records with missing or empty category names or translations.
- Groups identical category translation combinations and retains the latest source load timestamp.
- Adds two missing category translations:
  - pc_gamer → PC Gamer
  - portateis_cozinha_e_preparadores_de_alimentos → Kitchen and Food Preparation Appliances
- Uses NOT EXISTS to prevent the manually added translations from duplicating existing categories.
- Preserves dwh_load_ts for data lineage.

### 2. SSIS Data Flow

**Data Flow Task:** 20_load_silver_product_category_name_translation

The Data Flow reads from [silver].[vw_product_category_name_translation_prepared] and performs the following operations:

| Component | Responsibility |
|---|---|
| ole_src_category_translation_prepared_view | Reads prepared category translation records from the SQL view in olist_dwh. |
| conditional_split_category_translation_validity | Separates valid translation records from invalid records. |
| ole_dest_silver_category_translation | Loads valid translation records into the Silver category translation table. |
| derived_column_category_translation_error_metadata | Adds error-related metadata to invalid records before logging. |
| ole_dest_etl_error_rows | Routes invalid translation records to the shared ETL error destination. |

### 3. How the Hybrid Approach Works

The SQL view handles initial category translation preparation by trimming category names, removing incomplete records, grouping identical translations, and adding the two missing category translations.

SSIS performs record validation, separates valid from invalid records, and manages the loading and error-routing processes.

Valid records proceed to the Silver product category translation table, while invalid records are routed to etl.error_rows instead of being silently discarded.