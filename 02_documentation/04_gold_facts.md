# Gold Facts

## 1. Fact Sales (fact_sales)

### Implementation Approach

I implemented the Sales Fact table using a transaction-level approach, with a declared grain of **one row per order item**.

The fact table brings together order, customer, product, seller and delivery information from the Silver layer. I use dimension lookups to retrieve the corresponding surrogate keys from the Gold layer before loading the records into the fact table.

The implementation also includes delivery performance calculations and error handling for unmatched dimension lookups.

### 1. SQL Table Creation

**Script:** 01_create_fact_sales.sql
**Target:** [olist_dwh].[gold].[fact_sales]

- Creates the fact table if it does not already exist.
- Uses sales_key as the identity-based primary key.
- Stores one record per order_id and order_item_id.
- Includes foreign keys referencing the customer, product, seller, date and order status dimensions.
- Stores price, freight value and total item value.
- Includes delivery performance measures:
  - days_to_deliver
  - delivery_delay_days
  - is_late
- Enforces uniqueness on order_id and order_item_id.

Payment values are excluded from this fact table because payment transactions are handled separately in fact_payments. This prevents payment records from multiplying sales values when the tables are joined.

### 2. Source Extraction and Transformation

**Source:** Silver layer  
**Tables:** silver.order_items, silver.orders, silver.customers

The source query performs the following operations:

- Joins order items to orders using order_id.
- Joins orders to customers using customer_id.
- Resolves the customer surrogate key using the customer's business key and SCD Type 2 validity dates.
- Retrieves order and delivery information.
- Converts the order purchase timestamp into a date for the date dimension lookup.
- Normalizes placeholder delivery dates (1900-01-01) to NULL.
- Calculates delivery duration and delivery delay.
- Determines whether an order was delivered late.

The delivery calculations are based on the actual and estimated delivery dates. Where the required dates are unavailable, the corresponding measures remain NULL.

### 3. SSIS Implementation

**Package:** 04_gold_facts.dtsx
**Data Flow Task:** 05_load_fact_sales

The Data Flow uses an OLE DB Source, four Lookup transformations, Derived Column transformations for error metadata, a Union All transformation and two OLE DB Destinations.

| Component | Responsibility |
|---|---|
| ole_src_silver_orders | Retrieves the prepared sales records from the Silver layer using the source SQL query. |
| lookup_dim_product | Matches product IDs to gold.dim_product and retrieves product_key. |
| lookup_dim_seller | Matches seller IDs to gold.dim_seller and retrieves seller_key. |
| lookup_order_purchase_date | Matches the order purchase date to gold.dim_date and retrieves date_key. |
| lookup_order_status | Matches order status values to gold.dim_order_status and retrieves order_status_key. |
| derived_error_product | Prepares error metadata for unmatched product records. |
| derived_error_seller | Prepares error metadata for unmatched seller records. |
| derived_error_order_purchase_date | Prepares error metadata for unmatched purchase dates. |
| derived_error_order_status | Prepares error metadata for unmatched order statuses. |
| union_all_error_rows | Combines the error records from the four lookup paths. |
| ole_dest_gold_fact_sales | Loads the successfully matched sales records into the Gold fact table. |
| ole_dest_etl_error_rows | Stores unmatched lookup records in the shared ETL error table. |

### 4. How the Approach Works

The source extracts sales records from the Silver layer and passes them through the four dimension lookups.

The Lookup Match Outputs continue through the main Data Flow towards the fact table. The Lookup No Match Outputs are redirected to their respective Derived Column transformations, where error metadata is prepared.

The four error paths are combined through the Union All transformation before being written to etl.error_rows.

The final sales records are inserted into gold.fact_sales, while unmatched lookup records are directed to the ETL error destination.

### 5. Execution and Validation

**Execution result:** Successful  
**Records loaded into gold.fact_sales:** 112,650  
**Records written to etl.error_rows:** 0

The SSIS execution log confirmed that all four dimension lookups successfully loaded their reference data into cache.

| Lookup | Cached records |
|---|---:|
| Product | 32,952 |
| Seller | 3,096 |
| Purchase date | 1,462 |
| Order status | 9 |

The final execution reported 112,650 records written to gold.fact_sales, with zero records written to etl.error_rows.

This confirmed that the sales fact load completed successfully for the execution batch.



## 2. Fact Reviews (fact_reviews)

### Implementation Approach

I implemented the Reviews Fact table with a declared grain of **one row per review**.

The purpose of this fact table is to bring together customer review information, including review scores, comments and timestamps. I use the Silver layer as the source and retrieve the relevant customer and date surrogate keys from the Gold dimensions.

### 1. SQL Table Creation

**Script:** 02_create_fact_reviews.sql  
**Target:** [olist_dwh].[gold].[fact_reviews]

- Creates the fact table structure.
- Uses review_key as the identity-based primary key.
- Stores the source review_id and associated order_id`.
- Includes foreign keys to dim_customer and dim_date.
- Stores the review score, title and comment.
- Retains review creation and answer timestamps.

### 2. Source Extraction and Transformation

**Source:** Silver layer  
**Tables:** silver.order_reviews, silver.orders, silver.customers

The source query performs the following operations:

- Joins reviews to orders using order_id.
- Joins orders to customers using customer_id.
- Retrieves the customer's business identifier, customer_unique_id.
- Extracts the order purchase date from order_purchase_timestamp.
- Resolves the customer surrogate key using the SCD Type 2 validity dates.
- Uses COALESCE to assign the Unknown customer key (-1) when no matching customer version is found.
- Retrieves the review score, comments and review timestamps.

### 3. SSIS Implementation

**Package:** 04_gold_facts.dtsx  
**Data Flow Task:** 06_load_fact_reviews

| Component | Responsibility |
|---|---|
| ole_src_silver_reviews | Extracts review records and customer information using the source SQL query. |
| lookup_dim_date | Matches the incoming date against gold.dim_date and retrieves date_key. |
| row_count_reviews_matched | Counts records passing through the Lookup Match Output. |
| ole_dest_gold_fact_reviews | Loads the review records into the Gold fact table. |

### 4. How the Approach Works

The OLE DB Source retrieves review information from the Silver layer and resolves the customer surrogate key using the customer's SCD Type 2 history.

The records then pass through the date dimension Lookup, which retrieves the corresponding date_key.

The matched records pass through the Row Count transformation before being inserted into gold.fact_reviews. The review_key is generated automatically by SQL Server through its identity property.



## 3. Fact Payments (fact_payments)

### Payment-Level Fact Loading Approach

The payment fact table is designed to capture payment transactions from the Silver layer at payment-line level. Each record represents one payment line associated with an order.

The implementation uses SQL Server and SSIS to create, transform, resolve dimension keys, handle unmatched lookup records, and load payment data into the Gold layer.

### 1. SQL Table Creation

**Target:** [olist_dwh].[gold].[fact_payments]

The table is created through the Gold fact creation process.

The fact table stores payment transaction information and foreign keys linking payment records to the relevant dimensions.

### 2. SSIS Data Flow Implementation

**Package:** 04_gold_facts.dtsx  
**Data Flow Task:** 07_load_fact_payments

The Data Flow uses the following components:

| Component | Responsibility |
|---|---|
| ole_src_silver_order_payments | Extracts payment records from the Silver layer. |
| lookup_dim_date | Resolves the payment date against gold.dim_date. |
| multicast_date_lookup | Duplicates the data stream for date processing and error identification. |
| conditional_split_date_lookup | Identifies records with unmatched date keys. |
| derived_error_order_purchase_date | Creates error metadata for unmatched dates. |
| ole_dest_etl_error_rows_date | Writes date lookup errors to etl.error_rows. |
| derived_set_unknown_date_key | Assigns the Unknown date key (-1) where the lookup returns NULL. |
| lookup_dim_payment_type | Resolves payment types against gold.dim_payment_type. |
| multicast_payment_type_lookup | Duplicates the stream for payment-type processing and error identification. |
| conditional_split_payment_type_lookup | Identifies unmatched payment types. |
| derived_error_payment_type | Creates error metadata for unmatched payment types. |
| ole_dest_etl_error_rows_payment_type | Writes payment-type errors to etl.error_rows. |
| derived_set_unknown_payment_type_key | Assigns the Unknown payment-type key (-1) where necessary. |
| ole_dest_gold_fact_payments | Loads the transformed payment records into the Gold fact table. |

### 3. Error Handling and Unknown-Key Management

The implementation uses Multicast components to create separate processing branches.

Conditional Split components identify unmatched dimension lookups. These records are sent to the ETL error logging destination with relevant error metadata.

The main processing branches assign the Unknown surrogate key (-1) when a date or payment type cannot be matched. This allows the payment record to continue through the loading process rather than being excluded solely because of an unmatched dimension lookup.

### 4. Execution and Validation

The 07_load_fact_payments Data Flow Task executed successfully.

The successful execution confirms that the package completed its configured payment-loading workflow.

Further validation records will capture:
- Source rows read.
- Rows matched and unmatched by each lookup.
- Rows written to the Gold fact table.
- Records written to etl.error_rows.
- Final fact table row count.

### 5. How the Approach Works

The process extracts payment records from Silver, resolves their date and payment-type surrogate keys, handles unmatched lookups through error logging and Unknown-key assignment, and loads the resulting records into gold.fact_payments.

This provides a structured payment-level fact table for analysing payment methods, transaction values, and payment activity.