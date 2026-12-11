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