# Bronze Data Lineage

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

### 7. Bronze Data Lineage Diagram

```mermaid
flowchart TB

    subgraph SOURCE["SOURCE FILES | OLIST CSV DATASETS"]
        F1["olist_customers_dataset.csv"]
        F2["olist_geolocation_dataset.csv"]
        F3["olist_order_items_dataset.csv"]
        F4["olist_order_payments_dataset.csv"]
        F5["olist_order_reviews_dataset.csv"]
        F6["olist_orders_dataset.csv"]
        F7["olist_products_dataset.csv"]
        F8["olist_sellers_dataset.csv"]
        F9["product_category_name_translation.csv"]
    end

    subgraph ORCHESTRATION["SSIS ORCHESTRATION"]
        M["00_master.dtsx<br/>Master Package"]
        P["01_bronze_load.dtsx<br/>Bronze Package"]
        T["TRUNCATE TABLE<br/>Bronze Tables"]
    end

    subgraph PROCESS["BRONZE INGESTION | SSIS DATA FLOW TASKS"]
        D["Flat File Source"]
        DC["Derived Column<br/>dwh_load_ts<br/>dwh_source_file<br/>dwh_batch_id"]
        RC["Row Count"]
        OD["OLE DB Destination"]

        D --> DC --> RC --> OD
    end

    subgraph BRONZE["BRONZE LAYER | olist_dwh"]
        B1["bronze.customers"]
        B2["bronze.geolocation"]
        B3["bronze.order_items"]
        B4["bronze.order_payments"]
        B5["bronze.order_reviews"]
        B6["bronze.orders"]
        B7["bronze.products"]
        B8["bronze.sellers"]
        B9["bronze.product_category_name_translation"]
    end

    subgraph AUDIT["ETL AUDITING | olist_dwh"]
        L["Execute SQL Tasks<br/>Record Dataset Load Results"]
        E["etl.load_log"]
    end

    M --> P
    P --> T
    T --> D

    F1 --> D
    F2 --> D
    F3 --> D
    F4 --> D
    F5 --> D
    F6 --> D
    F7 --> D
    F8 --> D
    F9 --> D

    OD --> B1
    OD --> B2
    OD --> B3
    OD --> B4
    OD --> B5
    OD --> B6
    OD --> B7
    OD --> B8
    OD --> B9

    OD --> L
    L --> E

    classDef source fill:#2563EB,stroke:#1D4ED8,color:#FFFFFF,stroke-width:2px;
    classDef orchestration fill:#6B7280,stroke:#4B5563,color:#FFFFFF,stroke-width:2px;
    classDef process fill:#858D95,stroke:#59656E,color:#FFFFFF,stroke-width:2px;
    classDef bronze fill:#B18459,stroke:#805B38,color:#FFFFFF,stroke-width:2px;
    classDef audit fill:#6B7280,stroke:#4B5563,color:#FFFFFF,stroke-width:2px;

    class F1,F2,F3,F4,F5,F6,F7,F8,F9 source;
    class M,P,T orchestration;
    class D,DC,RC,OD process;
    class B1,B2,B3,B4,B5,B6,B7,B8,B9 bronze;
    class L,E audit;
```



# Silver Data Lineage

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



# Gold Dimensions Data Lineage

## 1. Purpose

I created this document to show how data moves from the Silver layer into the Gold dimensions of the Olist Data Warehouse.

The Gold layer receives data from the Silver tables and processes it through SQL scripts and SSIS Data Flow Tasks. The resulting records are loaded into dimension tables within the Gold schema.

The process also includes surrogate key generation, business key matching, Unknown records, and Lookup transformations to prevent duplicate dimension records.

This document focuses on the movement of data and its destinations within the warehouse.

## 2. Source-to-Destination Mapping

The Gold layer contains seven dimensions. Each dimension has its own loading approach depending on the type of information being processed.

| Source / Input | Processing Approach | Gold Destination |
|---|---|---|
| Independent SQL calendar generation | Recursive CTE and SQL date calculations | olist_dwh.gold.dim_date |
| Silver customer records and orders | SQL profiling, chronological observations, and SCD Type 2 processing | olist_dwh.gold.dim_customer |
| Silver seller records | Geography Lookup and existing seller Lookup | olist_dwh.gold.dim_seller |
| Silver product and category translation data | SQL source query, category standardization, existing product Lookup, and insert/update processing | olist_dwh.gold.dim_product |
| olist_dwh.silver.orders | DISTINCT, trimming, data type conversion, and existing status Lookup | olist_dwh.gold.dim_order_status |
| olist_dwh.silver.order_payments | DISTINCT, trimming, data type conversion, and existing payment type Lookup | olist_dwh.gold.dim_payment_type |
| Geography source records | Geography loading and dimension processing | olist_dwh.gold.dim_geography |

The dim_date dimension is generated independently through SQL rather than extracted from the Silver layer.

The customer dimension uses customer observations and order purchase timestamps to establish historical versions.

The seller, product, order status, and payment type dimensions use Lookup transformations to identify existing records and manage new insertions or updates.

## 3. Data Movement and Processing Flow

The Gold dimension loading process is managed through the 03_gold_dimensions.dtsx SSIS package, which is executed by the Master Package.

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



# Gold Facts Data Lineage

## 1. Purpose

I created this document to show how data moves from the Silver layer into the Gold fact tables of the Olist Data Warehouse.

The Gold fact layer receives transactional data from the Silver tables and processes it through SQL scripts and SSIS Data Flow Tasks. The resulting records are loaded into fact tables within the Gold schema.

The process includes dimension Lookup transformations, surrogate key resolution, Unknown key assignment, calculated business measures, and error handling.

This document focuses on the movement of data from its sources, through the Gold processing stage, and into its final fact table destinations.

## 2. Source-to-Destination Mapping

The Gold layer contains three fact tables. Each fact table represents a different business process and has its own defined grain.

| Source / Input | Processing Approach | Gold Destination |
|---|---|---|
| olist_dwh.silver.order_items, silver.orders, and silver.customers | SQL source query, customer SCD Type 2 matching, product, seller, date and order status Lookups, and delivery measure calculations | olist_dwh.gold.fact_sales |
| olist_dwh.silver.order_payments | Date and payment type Lookups, Unknown key assignment, and unmatched lookup error handling | olist_dwh.gold.fact_payments |
| olist_dwh.silver.order_reviews | Review-level processing and dimension key resolution | olist_dwh.gold.fact_reviews |

The sales fact table stores one record per order item.

The payments fact table stores one record per payment line per order.

The reviews fact table stores one record per review.

The three fact tables are maintained separately to preserve their individual grains and prevent duplication when analysing different transactional processes.

## 3. Data Movement and Processing Flow

The Gold fact loading process is managed through the 04_gold_facts.dtsx SSIS package, which is executed by the Master Package.

The process follows these steps:

1. SQL scripts create the Gold fact tables and their supporting primary keys, foreign keys, and constraints.
2. The fact tables are cleared before the loading process begins.
3. OLE DB Sources retrieve transactional records from the relevant Silver tables.
4. Lookup transformations resolve incoming business keys against the existing Gold dimensions.
5. The sales fact process resolves customer, product, seller, date, and order status keys.
6. The payments fact process resolves date and payment type keys.
7. Unknown surrogate keys are assigned where applicable when dimension lookups return no matching record.
8. Conditional Split and Derived Column transformations prepare unmatched lookup records for ETL error logging.
9. OLE DB Destinations load the transformed records into their respective Gold fact tables.
10. Error records are written to etl.error_rows for auditing and investigation.

Each fact table has its own loading process, allowing sales, payments, and reviews to maintain their separate transactional grains.

### 4. Gold Facts Data Lineage Diagram

```mermaid
flowchart TB

    subgraph SILVER["SILVER LAYER | olist_dwh"]
        S1["silver.order_items"]
        S2["silver.orders"]
        S3["silver.customers"]
        S4["silver.order_payments"]
        S5["silver.order_reviews"]
    end

    subgraph DIMENSIONS["GOLD DIMENSIONS | Lookup Sources"]
        D1["gold.dim_customer"]
        D2["gold.dim_product"]
        D3["gold.dim_seller"]
        D4["gold.dim_date"]
        D5["gold.dim_order_status"]
        D6["gold.dim_payment_type"]
    end

    subgraph PROCESS["GOLD FACT PROCESSING | 04_gold_facts.dtsx"]
        M["SQL Fact Table Creation"]
        CL["Clear Fact Tables"]

        FS["Sales Extraction<br/>Customer SCD Type 2 Matching<br/>Product, Seller, Date and Status Lookups<br/>Delivery Measure Calculations"]

        FP["Payment Extraction<br/>Date and Payment Type Lookups<br/>Unknown Key Assignment"]

        FR["Review-Level Processing<br/>Dimension Key Resolution"]

        ER["Unmatched Lookup Handling<br/>Conditional Split and Derived Column"]
    end

    subgraph GOLD["GOLD FACT TABLES | olist_dwh"]
        F1["gold.fact_sales"]
        F2["gold.fact_payments"]
        F3["gold.fact_reviews"]
        E["etl.error_rows"]
    end

    S1 --> FS
    S2 --> FS
    S3 --> FS

    D1 --> FS
    D2 --> FS
    D3 --> FS
    D4 --> FS
    D5 --> FS

    S4 --> FP
    D4 --> FP
    D6 --> FP

    S5 --> FR

    FS --> F1
    FP --> F2
    FR --> F3

    FS -.-> ER
    FP -.-> ER
    FR -.-> ER
    ER --> E

    M --> CL
    CL --> FS
    CL --> FP
    CL --> FR

    classDef silver fill:#7D8993,stroke:#59656E,color:#FFFFFF,stroke-width:2px;
    classDef dimensions fill:#D4AF37,stroke:#997C20,color:#000000,stroke-width:2px;
    classDef process fill:#858D95,stroke:#59656E,color:#FFFFFF,stroke-width:2px;
    classDef gold fill:#D4AF37,stroke:#997C20,color:#000000,stroke-width:2px;
    classDef audit fill:#6B7280,stroke:#374151,color:#FFFFFF,stroke-width:2px;

    class S1,S2,S3,S4,S5 silver;
    class D1,D2,D3,D4,D5,D6 dimensions;
    class M,CL,FS,FP,FR,ER process;
    class F1,F2,F3 gold;
    class E audit;
```