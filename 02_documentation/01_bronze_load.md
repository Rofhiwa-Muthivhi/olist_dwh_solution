## Bronze Layer – Data Loading and Execution

The Bronze layer is the first stage of my data warehouse pipeline. Its purpose is to ingest the nine Olist CSV datasets into SQL Server while preserving the original source data without applying business transformations.

I implemented the Bronze loading process using SSIS, with each dataset having its own Data Flow Task followed by an Execute SQL Task for logging.

### 1 Bronze Package Execution

The 01_bronze_load.dtsx package follows this execution sequence:

1. Creates the nine Bronze tables if they do not already exist.
2. Truncates the existing Bronze tables before a new load.
3. Loads each CSV dataset individually.
4. Executes a corresponding logging task after each successful data load.

This approach ensures that the Bronze layer is refreshed consistently whenever the package runs.

### 2 Data Flow Task Components

All nine Data Flow Tasks follow the same four-component structure:

| Component | Responsibility |
|---|---|
| Flat File Source | Reads records from the respective Olist CSV file. |
| Derived Column | Adds ETL metadata columns: dwh_load_ts, dwh_source_file, and dwh_batch_id. |
| Row Count | Counts the records passing through the Data Flow Task and stores the result in an SSIS variable. |
| OLE DB Destination | Inserts the incoming records into the corresponding Bronze table in olist_dwh. |

I used this consistent approach across all nine datasets to make the loading process easier to maintain, understand, and troubleshoot.

### 3 Execute SQL Tasks – Logging

After each Data Flow Task completes successfully, its corresponding Execute SQL Task records the loading activity in the ETL logging structure.

The logging process uses an INSERT statement with parameter mapping to capture information such as:

- Batch ID.
- SSIS package name.
- Destination table name.
- Rows read.
- Rows written.
- Rows with errors.
- Execution timestamp.

This provides visibility into individual table loads and allows me to track the processing activity associated with each ETL batch.

### 4 Execution and Monitoring

I configured the package to execute the nine datasets sequentially, with each logging task following its corresponding Data Flow Task.

During testing, I encountered a memory-related execution failure while loading the customer dataset. After closing unnecessary applications and reducing the system's resource usage, I successfully executed the complete Bronze package.

All 20 Control Flow tasks completed successfully, confirming that the package executed from the initial table preparation through to the final logging task.