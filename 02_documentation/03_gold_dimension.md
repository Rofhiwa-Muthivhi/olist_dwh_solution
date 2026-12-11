# 03 Gold Layer Dimensions

## 1. Date Dimension (dim_date)

### Independent SQL Generation Approach

The date dimension uses an independent SQL generation approach rather than extracting dates from the Silver layer. A complete calendar is generated to provide consistent date references for analysing sales, payments, reviews, and delivery performance.

### 1. SQL Table Creation

**Script:** 01_create_dim_date.sql  
**Target:** [olist_dwh].[gold].[dim_date]

The creation script performs the following operations:

- Creates the gold.dim_date table if it does not already exist.
- Defines calendar attributes including date, day, week, month, quarter, and year.
- Uses date_key as the primary key.
- Applies a unique constraint to full_date to prevent duplicate calendar dates.
- Allows NULL values for the date attributes to accommodate the Unknown member.

### 2. SQL Calendar Generation and Loading

**Script:** 01_load_dim_date.sql  
**Target:** [olist_dwh].[gold].[dim_date]

The loading script performs the following operations:

- Generates calendar dates from 1 January 2016 to 31 December 2019 using a recursive CTE.
- Uses DATEADD() to generate consecutive calendar dates.
- Generates the date_key in YYYYMMDD integer format.
- Derives calendar attributes using SQL Server date functions, including day name, month name, week number, quarter, and year.
- Uses SET DATEFIRST 1 to establish Monday as the first day of the week.
- Identifies Saturdays and Sundays using the is_weekend attribute.
- Uses NOT EXISTS to prevent inserting dates that already exist.
- Inserts an Unknown date record with date_key = -1 to accommodate missing or unmatched date references during fact loading.
- Uses an additional existence check to prevent duplicate Unknown records.

### 3. SSIS Implementation

**Package:** 03_gold_dimensions.dtsx

The date dimension is implemented using two Execute SQL Tasks. Both tasks execute the SQL scripts responsible for creating and populating the dimension.

| Component | Responsibility |
|---|---|
| 01_create_dim_date | Executes the SQL script that creates the Gold date dimension table. |
| 02_load_dim_date | Executes the SQL script that generates calendar dates, derives calendar attributes, and inserts the Unknown record. |

### 4. How the Approach Works

The SQL scripts independently generate a complete calendar covering the project's analytical period and populate the gold.dim_date table with the required calendar attributes.

SSIS controls the execution sequence through precedence constraints, ensuring that the table creation task completes successfully before the loading task executes.

Since the calendar generation and loading operations are handled directly in SQL Server, no SSIS Data Flow Task is required for this dimension.

The resulting date dimension provides a common calendar reference for the Gold fact tables and supports consistent time-based business analysis.



## 2. Geography Dimension (dim_geography)

### 1. SQL Implementation

**Table:** [gold].[dim_geography]  
**Database:** [olist_dwh]  
**Source:** Silver geography data (exact source object to be confirmed).

The geography dimension stores geographical information used to identify customer and seller locations.

The table uses geography_key as an automatically generated surrogate primary key and geography_zip_code_prefix as its business key.

The implementation includes:

- A unique nonclustered index on geography_zip_code_prefix to prevent duplicate geographical prefixes.
- Latitude and longitude coordinates to provide geographical location details.
- City and state attributes for geographical analysis.
- An Unknown record with geography_key = -1 for unmatched customer and seller locations.
- An IF NOT EXISTS check to prevent duplicate insertion of the Unknown record.

### 2. SSIS Implementation

**Package:** 03_gold_dimensions.dtsx  
**Data Flow Task:** 04_load_dim_geography

The geography dimension is populated using an SSIS Data Flow Task containing an OLE DB Source and an OLE DB Destination.

| Component | Responsibility |
|---|---|
| ole_src_silver_geography | Reads geography records from the configured Silver source. |
| ole_dest_gold_dim_geography | Inserts the geography records into [gold].[dim_geography]. |

### 3. How the Approach Works

The SQL creation script establishes the geography dimension structure, including its surrogate key, business key constraint, and Unknown record.

SSIS then reads the geography records through the OLE DB Source and transfers them to the Gold dimension through the OLE DB Destination.

The unique index ensures that each ZIP code prefix is represented only once in the dimension, while the Unknown record provides a reference for locations that cannot be matched during fact table loading.



## 3. Customer Dimension (dim_customer)

### Slowly Changing Dimension Type 2 (SCD Type 2)

The customer dimension uses SCD Type 2 to preserve customer location history. Instead of overwriting existing customer information, new records are created when a customer's tracked location attributes change.

The business key is customer_unique_id, while customer_key is the surrogate key used to identify each customer version.

### 1. SQL Table Creation

**Script:** 01_create_dim_customer.sql  
**Target:** [olist_dwh].[gold].[dim_customer]

- Creates the customer dimension table if it does not exist.
- Defines customer_key as an identity-based primary key.
- Uses customer_unique_id as the business key.
- Includes geography_key as a foreign key to dim_geography.
- Stores customer city and state.
- Includes valid_from, valid_to, and is_current to manage historical versions.
- Creates a filtered unique index to ensure only one current record per customer.
- Inserts an Unknown customer record with customer_key = -1.

### 2. Customer Data Profiling

**Purpose:** Examine customer records before implementing SCD Type 2.

The profiling queries use:

- [olist_dwh].[silver].[customers]
- [olist_dwh].[silver].[orders]

The analysis investigates repeated customer_unique_id values, changes in customer location attributes, and order purchase timestamps.

The order timestamps provide chronological context for identifying when customer location observations first appear.

### 3. SQL SCD Type 2 Loading

**Purpose:** Generate customer history records.

The loading script uses several SQL operations:

- **Customer observations:** Groups customer records and identifies the earliest associated order timestamp.
- **LAG():** Compares each observation with the previous customer location.
- **Customer versions:** Retains the first observation and subsequent records where tracked location attributes change.
- **LEAD():** Determines the end date of each historical version.
- **Current record:** Sets is_current = 1 where valid_to is NULL.
- **Transaction handling:** Uses TRY/CATCH, transactions, and rollback handling to protect the load.

### 4. SSIS Implementation

**Package:** 03_gold_dimensions.dtsx

The customer dimension is orchestrated using two Execute SQL Tasks connected through precedence constraints.

| SSIS component | Responsibility |
|---|---|
| 01_create_dim_customer | Executes the customer dimension creation script. |
| 02_load_dim_customer | Executes the customer SCD Type 2 loading script. |

No Data Flow Task is required for this implementation because the creation and transformation logic are handled directly in SQL.

### 5. How the Approach Works

The first task creates the customer dimension structure and its supporting constraints and indexes. The second task executes the SQL logic to identify customer location changes and generate historical versions.

This approach keeps the transformation logic in SQL Server while SSIS manages execution order and orchestration.



## 4. Seller Dimension (dim_seller)

### Insert-Only Dimension Loading Approach

The seller dimension uses an insert-only loading approach. Each seller is identified by the source system's seller_id, while seller_key provides the warehouse surrogate key.

The dimension also connects sellers to the shared geography dimension through geography_key.

### 1. SQL Table Creation

**Script:** 01_create_dim_seller.sql  
**Target:** [olist_dwh].[gold].[dim_seller]

- Creates the seller dimension table if it does not exist.
- Defines seller_key as an identity-based primary key.
- Uses seller_id as the business key.
- Includes geography_key as a foreign key to dim_geography.
- Stores seller city and state.
- Creates a unique index on seller_id.
- Inserts an Unknown seller record with seller_key = -1.

### 2. SSIS Implementation

**Package:** 03_gold_dimensions.dtsx  
**Data Flow Task:** 08_load_dim_sellers

The seller loading process uses the following components:

| SSIS component | Responsibility |
|---|---|
| ole_src_silver_sellers | Provides the incoming seller records. |
| lkp_geography_key | Matches seller ZIP code prefixes against dim_geography and retrieves geography_key. |
| drv_unknown_geography_key | Processes records that do not match the geography Lookup. |
| union_seller_records | Combines the geography Lookup match output and the Derived Column output. |
| lkp_existing_seller | Checks whether each seller already exists in dim_seller. |
| ole_dest_gold_dim_seller | Receives seller records from the second Lookup's no-match output for insertion. |

Both Lookup transformations use Full Cache and redirect unmatched records to their respective no-match outputs.

### 3. How the Approach Works

The incoming seller records are first matched against the geography dimension to resolve their geographical surrogate keys.

The two geography output paths are combined through Union All. The resulting records are checked against the existing seller dimension.

Only records that do not match an existing seller_id are sent to the destination. This prevents existing sellers from being inserted again.

The process is orchestrated through SSIS, while the Lookup transformations handle geography resolution and duplicate seller detection.



## 5. Product Dimension (dim_product)

### Insert and Update Loading Approach

The product dimension uses an insert-and-update approach to maintain product information. Each product is identified by the source system's product_id, while product_key provides the warehouse surrogate key.

The dimension stores product attributes, including category information in both the original Portuguese and English translations.

### 1. SQL Table Creation

**Script:** 01_create_dim_product.sql  
**Target:** [olist_dwh].[gold].[dim_product]

- Creates the product dimension if it does not exist.
- Defines product_key as an identity-based primary key.
- Uses product_id as the business key.
- Stores original and English product category names.
- Includes descriptive product attributes such as dimensions, weight, name length, description length, and photo quantity.
- Creates a unique index on product_id.
- Inserts an Unknown product record with product_key = -1.
- Includes an existence check to add the English category column to an existing dimension if necessary.

### 2. SSIS Implementation

**Package:** 03_gold_dimensions.dtsx  
**Data Flow Task:** 10_load_dim_products

The product loading process uses the following components:

| SSIS component | Responsibility |
|---|---|
| ole_src_silver_products | Retrieves product attributes and English category translations from the Silver layer using a SQL query. |
| drv_standardize_product_category | Replaces NULL, empty, or whitespace-only original category values with Unknown. |
| lkp_existing_product | Checks whether each incoming product already exists in gold.dim_product using product_id. |
| ole_cmd_update_product_category | Updates the English category name for existing products. |
| ole_dest_gold_dim_product | Inserts new products into the Gold product dimension. |

### 3. Product Loading Logic

The product loading process follows two paths:

**Existing products – Lookup Match Output**

- Existing products are sent to the OLE DB Command.
- The English product category is updated using product_id to identify the record.
- Other existing product attributes are not updated by this command.

**New products – Lookup No Match Output**

- Products not found in the dimension are sent to the OLE DB Destination.
- Product attributes are mapped to the corresponding Gold columns.
- product_key is excluded from the incoming mappings because SQL Server generates the surrogate key automatically.

### 4. How the Approach Works

The source query retrieves product information together with English category translations. The Derived Column transformation standardizes missing original category values before the records reach the Lookup.

The Lookup separates existing products from new products. Existing products follow the update path, while new products follow the insert path.

This approach maintains one record per product business key while allowing English category translations to be updated.



## 6. Order Status Dimension (dim_order_status)

### Insert-Only Loading Approach

The order status dimension stores distinct order statuses from the Silver layer. Each status is identified by its business value, while order_status_key provides the warehouse surrogate key.

### 1. SQL Table Creation

**Script:** 04_create_dim_order_status.sql  
**Target:** [olist_dwh].[gold].[dim_order_status]

- Creates the order status dimension if it does not exist.
- Defines order_status_key as an identity-based primary key.
- Uses order_status as the business key.
- Creates a unique index to prevent duplicate status records.
- Inserts an Unknown status record with order_status_key = -1.

### 2. SSIS Implementation

**Package:** 03_gold_dimensions.dtsx  
**Data Flow Task:** 12_load_dim_order_status

| SSIS component | Responsibility |
|---|---|
| ole_src_silver_order_status | Retrieves distinct order statuses from silver.orders. |
| lkp_existing_order_status | Checks whether each incoming status already exists in gold.dim_order_status. |
| ole_dest_gold_dim_order_status | Inserts new statuses received through the Lookup No Match Output. |

### 3. Order Status Extraction and Transformation

The OLE DB Source uses a SQL query to:

- Retrieve distinct order statuses.
- Remove leading and trailing spaces using LTRIM() and RTRIM().
- Convert values to VARCHAR(50).
- Exclude NULL and empty status values.

### 4. How the Approach Works

The source retrieves standardized, distinct order statuses from the Silver orders table.

The Lookup compares incoming statuses against the existing Gold dimension. Existing statuses are not inserted again, while unmatched statuses are sent to the OLE DB Destination.

SQL Server automatically generates the surrogate key for each newly inserted status.



## 7. Payment Type Dimension (dim_payment_type)

### Insert-Only Loading Approach

The payment type dimension stores distinct payment methods used in customer transactions. Each payment method is identified by its business value, while payment_type_key provides the warehouse surrogate key.

### 1. SQL Table Creation

**Script:** 05_create_dim_payment_type.sql  
**Target:** [olist_dwh].[gold].[dim_payment_type]

- Creates the payment type dimension if it does not exist.
- Defines payment_type_key as an identity-based primary key.
- Uses payment_type as the business key.
- Creates a unique index to prevent duplicate payment types.
- Inserts an Unknown payment type record with payment_type_key = -1.

### 2. SSIS Implementation

**Package:** 03_gold_dimensions.dtsx  
**Data Flow Task:** 14_load_dim_payment_type

| SSIS component | Responsibility |
|---|---|
| ole_src_silver_payment_type | Retrieves distinct payment types from silver.order_payments. |
| lkp_existing_payment_type | Checks whether each incoming payment type already exists in gold.dim_payment_type. |
| ole_dest_gold_dim_payment_type | Inserts new payment types received through the Lookup No Match Output. |

### 3. Payment Type Extraction and Transformation

The OLE DB Source uses a SQL query to:

- Retrieve distinct payment types.
- Remove leading and trailing spaces using LTRIM() and RTRIM().
- Convert values to VARCHAR(50) to match the Gold column data type.

### 4. How the Approach Works

The source retrieves distinct payment types from the Silver payment records.

The Lookup compares incoming payment types against the existing Gold dimension. Existing payment types are not inserted again, while unmatched payment types are sent to the OLE DB Destination.

SQL Server automatically generates the surrogate key for each newly inserted payment type.