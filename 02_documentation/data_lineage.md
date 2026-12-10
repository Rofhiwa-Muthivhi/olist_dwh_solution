## Bronze Data Lineage

### 1. Purpose

This document describes how the nine Olist source CSV files are ingested into the Bronze layer of my data warehouse.

The source files are loaded into corresponding tables under the bronze schema in the olist_dwh database. The Bronze layer retains the original source columns and adds metadata to support data traceability.

### 2. Source-to-Bronze Mapping

| Source file | Destination table |
|---|---|
| olist_customers_dataset.csv | olist_dwh.bronze.customers |
| olist_geolocation_dataset.csv | olist_dwh.bronze.geolocation |
| olist_order_items_dataset.csv | olist_dwh.bronze.order_items |
| olist_order_payments_dataset.csv | olist_dwh.bronze.order_payments |
| olist_order_reviews_dataset.csv | olist_dwh.bronze.order_reviews |
| olist_orders_dataset.csv | olist_dwh.bronze.orders |
| olist_products_dataset.csv | olist_dwh.bronze.products |
| olist_sellers_dataset.csv | olist_dwh.bronze.sellers |
| product_category_name_translation.csv | olist_dwh.bronze.product_category_name_translation |

### 3. Data Ingestion and Flow

The Master SSIS Package (00_master.dtsx) orchestrates the execution of the Bronze Package (01_bronze_load.dtsx).

Each source CSV file has its own Data Flow Task, following this sequence:

**Flat File Source → Derived Column → Row Count → OLE DB Destination**

- **Flat File Source:** Reads the source CSV file.
- **Derived Column:** Adds the three ingestion metadata columns.
- **Row Count:** Captures the number of incoming records.
- **OLE DB Destination:** Loads the records into the corresponding Bronze table.

Each Data Flow Task is followed by an Execute SQL Task that records its loading information in the central olist_dwh.etl.load_log table.

### 4. Ingestion Metadata

The Derived Column transformation adds the following metadata to every Bronze record:

| Column | Purpose | Source |
|---|---|---|
| dwh_load_ts | Records when the data was loaded. | GETDATE() |
| dwh_source_file | Identifies the original CSV file. | Fixed source filename |
| dwh_batch_id | Identifies the ingestion batch. | User::BatchId |

The Master Package generates a unique Batch ID using the SQL Server sequence etl.batch_id_seq. It passes this value to the Bronze Package through the p_batch_id parameter.

The Bronze Package uses this value across all nine datasets, allowing records from the same execution to be identified and traced.

### 5. ETL Logging and Loading Strategy

The Bronze Package uses the central etl.load_log table to record the loading results for each dataset.

The logging structure captures:

| Column | Purpose |
|---|---|
| load_log_id | Identifies each log record. |
| batch_id | Identifies the ETL batch. |
| package | Records the SSIS package name. |
| table_name | Identifies the destination table. |
| rows_read | Records the number of records read. |
| rows_written | Records the number of records written. |
| rows_error | Records the number of errors. |
| ts | Records when the log entry was created. |

The Bronze layer uses a **full-refresh loading approach**. Existing records are removed using TRUNCATE TABLE before the nine CSV files are reloaded.

I chose this approach for the initial implementation because it keeps the ingestion process straightforward and easier to manage.

### 6. Data Validation

I created SQL validation scripts to verify the Bronze ingestion process. The checks cover:

- **Row counts:** Comparing source record counts with the corresponding Bronze table counts.
- **Metadata:** Checking that the load timestamp, source filename, and Batch ID are populated.
- **ETL logging:** Confirming that the nine dataset loads have corresponding log entries under the same Batch ID.

These checks help establish that the source data has been loaded into the correct destination tables and can be traced through the ingestion process.