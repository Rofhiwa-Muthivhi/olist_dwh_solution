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



## Silver Data Lineage

## 1. Purpose

I created this document to show how data moves from the Bronze layer into the Silver layer of the Olist Data Warehouse.

The Silver layer receives data from the Bronze tables, processes it through SQL preparation views and SSIS Data Flow Tasks, and loads the resulting records into the corresponding Silver tables.

This document focuses on the movement of data and its destinations within the warehouse.

## 2. Source-to-Destination Mapping

Each Bronze table has a corresponding SQL preparation view and Silver destination table.

| Bronze Source | SQL Preparation View | Silver Destination |
|---|---|---|
| olist_dwh.bronze.customers | silver.vw_customers_prepared | olist_dwh.silver.customers |
| olist_dwh.bronze.sellers | silver.vw_sellers_prepared | olist_dwh.silver.sellers |
| olist_dwh.bronze.orders | silver.vw_orders_prepared | olist_dwh.silver.orders |
| olist_dwh.bronze.order_items | silver.vw_order_items_prepared | olist_dwh.silver.order_items |
| olist_dwh.bronze.order_payments | silver.vw_order_payments_prepared | olist_dwh.silver.order_payments |
| olist_dwh.bronze.order_reviews | silver.vw_order_reviews_prepared | olist_dwh.silver.order_reviews |
| olist_dwh.bronze.products | silver.vw_products_prepared | olist_dwh.silver.products |
| olist_dwh.bronze.geolocation | silver.vw_geolocation_prepared | olist_dwh.silver.geolocation |
| olist_dwh.bronze.product_category_name_translation | `silver.vw_product_category_name_translation_prepared | olist_dwh.silver.product_category_name_translation |

## 3. Data Movement and Processing Flow

The Silver data movement is managed through the 02_silver_transform.dtsx SSIS package, which is executed by the Master Package.

The process follows this sequence:

1. The Silver package prepares the SQL views using Execute SQL Tasks.
2. OLE DB Sources retrieve records from the prepared views.
3. The records pass through their respective SSIS Data Flow Tasks.
4. Valid records are directed to their corresponding Silver destination tables.
5. Invalid records are directed to the shared etl.error_rows destination.

Each dataset has its own preparation and loading tasks, allowing the individual data flows to be managed and maintained independently.

### 4. Silver Data Lineage Diagram

```mermaid
flowchart TB

    subgraph BRONZE["BRONZE LAYER | olist_dwh"]
        B1["bronze.customers"]
        B2["bronze.sellers"]
        B3["bronze.orders"]
        B4["bronze.order_items"]
        B5["bronze.order_payments"]
        B6["bronze.order_reviews"]
        B7["bronze.products"]
        B8["bronze.geolocation"]
        B9["bronze.product_category_name_translation"]
    end

    subgraph PROCESS["SILVER PROCESSING | 02_silver_transform.dtsx"]
        V["SQL Preparation Views"]
        D["SSIS Data Flow Tasks"]
    end

    subgraph SILVER["SILVER LAYER | olist_dwh"]
        S1["silver.customers"]
        S2["silver.sellers"]
        S3["silver.orders"]
        S4["silver.order_items"]
        S5["silver.order_payments"]
        S6["silver.order_reviews"]
        S7["silver.products"]
        S8["silver.geolocation"]
        S9["silver.product_category_name_translation"]
    end

    E["etl.error_rows<br/>Invalid Records"]

    B1 --> V
    B2 --> V
    B3 --> V
    B4 --> V
    B5 --> V
    B6 --> V
    B7 --> V
    B8 --> V
    B9 --> V

    V --> D

    D --> S1
    D --> S2
    D --> S3
    D --> S4
    D --> S5
    D --> S6
    D --> S7
    D --> S8
    D --> S9

    D --> E

    classDef bronze fill:#B18459,stroke:#805B38,color:#FFFFFF,stroke-width:2px;
    classDef process fill:#858D95,stroke:#59656E,color:#FFFFFF,stroke-width:2px;
    classDef silver fill:#7D8993,stroke:#59656E,color:#FFFFFF,stroke-width:2px;
    classDef error fill:#8B4545,stroke:#663333,color:#FFFFFF,stroke-width:2px;

    class B1,B2,B3,B4,B5,B6,B7,B8,B9 bronze;
    class V,D process;
    class S1,S2,S3,S4,S5,S6,S7,S8,S9 silver;
    class E error;
```



## Gold Dimensions Data Lineage

## 1. Purpose

I created this document to show how data moves from the Silver layer into the Gold dimensions of the Olist Data Warehouse.

The Gold layer receives data from the Silver tables and processes it through SQL scripts and SSIS Data Flow Tasks. The resulting records are loaded into dimension tables within the Gold schema.

The process also includes surrogate key generation, business key matching, Unknown records, and Lookup transformations to prevent duplicate dimension records.

This document focuses on the movement of data and its destinations within the warehouse.

## 2. Source-to-Destination Mapping

The Gold layer contains seven dimensions. Each dimension has its own loading approach depending on the type of information being processed.

| Source / Input | Processing Approach | Gold Destination |
|---|---|---|
| Independent SQL calendar generation | Recursive CTE and SQL date calculations | `olist_dwh.gold.dim_date` |
| Silver customer records and orders | SQL profiling, chronological observations, and SCD Type 2 processing | `olist_dwh.gold.dim_customer` |
| Silver seller records | Geography Lookup and existing seller Lookup | `olist_dwh.gold.dim_seller` |
| Silver product and category translation data | SQL source query, category standardization, existing product Lookup, and insert/update processing | `olist_dwh.gold.dim_product` |
| `olist_dwh.silver.orders` | DISTINCT, trimming, data type conversion, and existing status Lookup | `olist_dwh.gold.dim_order_status` |
| `olist_dwh.silver.order_payments` | DISTINCT, trimming, data type conversion, and existing payment type Lookup | `olist_dwh.gold.dim_payment_type` |
| Geography source records | Geography loading and dimension processing | `olist_dwh.gold.dim_geography` |

The `dim_date` dimension is generated independently through SQL rather than extracted from the Silver layer.

The customer dimension uses customer observations and order purchase timestamps to establish historical versions.

The seller, product, order status, and payment type dimensions use Lookup transformations to identify existing records and manage new insertions or updates.

## 3. Data Movement and Processing Flow

The Gold dimension loading process is managed through the `03_gold_dimensions.dtsx` SSIS package, which is executed by the Master Package.

The process follows these steps:

1. SQL scripts create the Gold dimension tables and their supporting constraints, indexes, and Unknown records.
2. The date dimension is generated directly through SQL.
3. The customer dimension uses SQL transformations to identify customer location changes and generate SCD Type 2 historical records.
4. OLE DB Sources retrieve incoming records for the dimensions that use SSIS Data Flow Tasks.
5. Lookup transformations compare incoming business keys against existing Gold dimension records.
6. New records are directed to their corresponding OLE DB Destinations.
7. Existing product records follow the OLE DB Command update path for English category translations.
8. Surrogate keys are generated automatically by SQL Server for newly inserted dimension records.

Each dimension has its own loading process, allowing the individual dimensions to be managed and maintained independently.

### 4. Gold Dimensions Data Lineage Diagram

```mermaid
flowchart TB

    subgraph SILVER["SILVER LAYER | olist_dwh"]
        S1["silver.customers"]
        S2["silver.orders"]
        S3["silver.sellers"]
        S4["silver.products"]
        S5["silver.product_category_name_translation"]
        S6["silver.order_payments"]
        S7["Silver Geography Source"]
    end

    subgraph PROCESS["GOLD PROCESSING | 03_gold_dimensions.dtsx"]
        M["SQL Table Creation Scripts"]

        D["SQL Calendar Generation"]
        C["Customer SCD Type 2 Processing"]

        G["Geography Lookup and Loading"]
        SL["Seller Geography Lookup<br/>Existing Seller Lookup"]
        P["Product Category Standardization<br/>Existing Product Lookup"]
        OS["Order Status Extraction<br/>Existing Status Lookup"]
        PT["Payment Type Extraction<br/>Existing Payment Type Lookup"]
    end

    subgraph GOLD["GOLD DIMENSIONS | olist_dwh"]
        GD["gold.dim_date"]
        GC["gold.dim_customer"]
        GG["gold.dim_geography"]
        GS["gold.dim_seller"]
        GP["gold.dim_product"]
        GOS["gold.dim_order_status"]
        GPT["gold.dim_payment_type"]
    end

    S1 --> C
    S2 --> C
    C --> GC

    S3 --> SL
    GG --> SL
    SL --> GS

    S4 --> P
    S5 --> P
    P --> GP

    S2 --> OS
    OS --> GOS

    S6 --> PT
    PT --> GPT

    S7 --> G
    G --> GG

    D --> GD

    M -.-> GD
    M -.-> GC
    M -.-> GG
    M -.-> GS
    M -.-> GP
    M -.-> GOS
    M -.-> GPT

    classDef silver fill:#7D8993,stroke:#59656E,color:#FFFFFF,stroke-width:2px;
    classDef process fill:#858D95,stroke:#59656E,color:#FFFFFF,stroke-width:2px;
    classDef gold fill:#D4AF37,stroke:#997C20,color:#000000,stroke-width:2px;

    class S1,S2,S3,S4,S5,S6,S7 silver;
    class M,D,C,G,SL,P,OS,PT process;
    class GD,GC,GG,GS,GP,GOS,GPT gold;
```