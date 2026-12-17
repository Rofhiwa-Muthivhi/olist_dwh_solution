<div align="center">
  <img src="06_assets/banner.png" alt="Project Banner" width="100%">
</div>

## 1. Project Overview 📌

In this project, I take on the role of a Data Engineer at Olist, a Brazilian e-commerce marketplace. My assignment is to design and build an end-to-end data warehouse that brings the company's e-commerce data together in one centralized environment.

Using SQL Server and SQL Server Integration Services (SSIS), I build an ETL pipeline based on the Medallion Architecture (Bronze → Silver → Gold). The process involves loading raw data into SQL Server, cleaning and transforming it, and preparing it for analysis through a Star Schema.

The overall goal is to develop a reliable data warehouse that brings together information from different areas of the business, improves data quality, and makes it easier to analyze business performance and generate meaningful insights.


---
## 2. Business Context 🏢

Olist is a Brazilian online marketplace that connects small businesses with customers. Sellers list their products on the platform, customers place orders, and sellers fulfill those orders through delivery partners.

This business model is easy to relate to in South Africa. Platforms such as Takealot operate in a similar e-commerce environment where customers place orders, businesses fulfill them, deliveries take place, and customers share feedback about their experiences.

Every transaction within this marketplace generates valuable information about customers, sellers, products, orders, payments, deliveries, and customer satisfaction.

This information is important because it helps the business understand how different areas of its operations are performing. For example, management needs to understand which products generate the most revenue, how sellers are performing, whether orders are being delivered on time, and how customers feel about their shopping experiences.

Bringing these different sources of information together creates an opportunity to gain a better understanding of the business as a whole and support informed decision-making.


---
## 3. Business Problem 🎯

Olist generates a large amount of transactional data through its e-commerce operations between 2016 and 2018. However, turning this information into meaningful business insights presents several challenges.

The information is spread across nine different datasets, with each dataset representing a particular area of the business. Analyzing these datasets independently makes it difficult to get a complete picture of what is happening across the marketplace.

There are also data quality challenges, including inconsistent formats, duplicate records, and differences in how information is stored. These issues make it difficult to bring the data together and use it confidently for reporting and analysis.

As a result, management faces challenges in understanding important areas of business performance, such as:

- Revenue and overall sales performance.
- Customer purchasing behavior and repeat purchases.
- Product and seller performance.
- Payment trends and customer payment preferences.
- Delivery performance and late deliveries.
- Customer satisfaction and product reviews.

The challenge, therefore, is to bring these different datasets together, address the data quality issues, and develop a centralized data warehouse that provides reliable information for business analysis and reporting.


---
## 4. Datasets 📂

This project uses the **Brazilian E-Commerce Public Dataset by Olist**, a real-world, anonymized dataset containing approximately 100,000 orders recorded between 2016 and 2018.

The dataset provides the source information used to build the data warehouse and consists of nine CSV files representing different aspects of Olist's e-commerce operations.

##### Dataset Source

The original datasets were obtained from Kaggle and serve as the source data for the ETL pipeline.

**Dataset:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)  
**Platform:** Kaggle

##### Source Datasets

The following table provides an overview of the nine source datasets, their contents, and their respective grains.

| # | Source Dataset | Description | Source Grain |
|---|---|---|---|
| 1 | olist_customers_dataset.csv | Customer information and geographical details. | One row per customer_id (per order). |
| 2 | olist_orders_dataset.csv | Order information, status, and timestamps. | One row per order. |
| 3 | olist_order_items_dataset.csv | Products purchased within each order, including price and freight information. | One row per order item. |
| 4 | olist_order_payments_dataset.csv | Payment methods, payment values, and installments. | One row per payment. |
| 5 | olist_order_reviews_dataset.csv | Customer review scores and comments. | One row per review. |
| 6 | olist_products_dataset.csv | Product attributes and category information. | One row per product. |
| 7 | olist_sellers_dataset.csv | Seller information and geographical details. | One row per seller. |
| 8 | olist_geolocation_dataset.csv | Geographical coordinates associated with ZIP code prefixes. | Multiple rows per ZIP code prefix. |
| 9 | product_category_name_translation.csv | Translations of product categories from Portuguese to English. | One row per category. |

##### Source Data Considerations

During the initial review of the source datasets, I identified several characteristics that needed to be considered when designing and implementing the data warehouse.

- **Customer identification:** The customer_id identifies a customer record associated with an order, while customer_unique_id identifies the actual customer across multiple orders.
- **Geolocation records:** Multiple geographical records exist for the same ZIP code prefix, requiring aggregation to obtain one representative record per prefix.
- **Order items and payments:** An order can contain multiple items and multiple payment records. These are handled as separate facts in the Gold layer to avoid double-counting.
- **Duplicate reviews:** The source contains duplicate review_id values, requiring deduplication.
- **Product categories:** Some products have missing category information, while two categories are missing from the original English translation file.

These characteristics influence the data preparation, transformation, and modelling decisions implemented throughout the Bronze, Silver, and Gold layers.


---
## 5. Technology Stack 🧰

<div align="center">
  <h3>Technologies & Tools</h3>

  <img src="https://img.shields.io/badge/SQL_Server-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white" alt="SQL Server"/>
  <img src="https://img.shields.io/badge/SSMS-4479A1?style=for-the-badge&logo=microsoftsqlserver&logoColor=white" alt="SSMS"/>
  <img src="https://img.shields.io/badge/Visual_Studio-5C2D91?style=for-the-badge&logo=visualstudio&logoColor=white" alt="Visual Studio"/>
  <img src="https://img.shields.io/badge/SSIS-0078D4?style=for-the-badge&logo=microsoft&logoColor=white" alt="SSIS"/>
  <img src="https://img.shields.io/badge/Git-F05032?style=for-the-badge&logo=git&logoColor=white" alt="Git"/>
  <img src="https://img.shields.io/badge/GitHub-181717?style=for-the-badge&logo=github&logoColor=white" alt="GitHub"/>
  <img src="https://img.shields.io/badge/draw.io-F08705?style=for-the-badge&logo=diagramsdotnet&logoColor=white" alt="draw.io"/>
  <img src="https://img.shields.io/badge/Mermaid-FF3670?style=for-the-badge&logo=mermaid&logoColor=white" alt="Mermaid"/>
</div>

The project was developed using a combination of database management, ETL development, version control, and documentation tools. Each technology played a specific role in building and documenting the data warehouse solution.

| Technology                             | Purpose                                                                                               |
| -------------------------------------- | ----------------------------------------------------------------------------------------------------- |
| Microsoft SQL Server                   | Database engine used to store and manage the Bronze, Silver, Gold, and ETL schemas.                   |
| SQL Server Management Studio (SSMS)    | Used to write and execute T-SQL scripts, manage database objects, and perform data validation.        |
| Visual Studio 2022                     | Development environment used to build and manage the SSIS solution.                                   |
| SQL Server Integration Services (SSIS) | Used to develop ETL packages, implement data flows and transformations, and orchestrate the pipeline. |
| Git                                    | Used for version control and tracking changes throughout the project.                                 |
| GitHub                                 | Used to host the project repository and maintain project documentation.                               |
| draw\.io                               | Used to create architecture, Star Schema, and SSIS workflow diagrams.                                 |
| Mermaid                                | Used to create diagrams directly within the README.                                                   |

## 6. Solution Architecture 🏗️

My solution follows the Medallion Architecture, using three data layers: Bronze, Silver, and Gold. These layers are organized within a single SQL Server database called olist_dwh, with an additional etl schema supporting pipeline auditing and monitoring.

The architecture provides a structured approach to moving data from its original source through successive stages of preparation and transformation until it is ready for business analysis.

##### Data Architecture

The data warehouse consists of three main layers:

- **Bronze:** Stores the nine source datasets in their original form, with additional warehouse metadata.
- **Silver:** Contains cleansed, standardized, and validated data prepared for analytical modelling.
- **Gold:** Contains the business-ready Star Schema, consisting of dimension and fact tables.

A central SSIS Master Package coordinates the execution of the ETL process across these layers, while the etl schema provides centralized auditing and logging.

##### Architecture Diagram

The following diagram illustrates the movement of data through the warehouse, from the original source files to the business-ready analytical layer.

<details>
<summary><strong style="color:#0969DA;">🏗️ View Mermaid Architecture Diagram</strong></summary>

```mermaid
flowchart LR

    A["9 Source CSV Files"]
    B["BRONZE<br/>Raw Data"]
    C["SILVER<br/>Cleansed Data"]
    D["GOLD<br/>Dimensions & Facts"]
    E["Business Analysis<br/>and Reporting"]

    A --> B --> C --> D --> E

    F["00_master.dtsx<br/>ETL Orchestration"]
    G["ETL Auditing & Control<br/>batch_log | load_log | error_rows"]

    F -.-> B
    F -.-> C
    F -.-> D
    F -.-> G

    style B fill:#CD7F32,color:#fff
    style C fill:#C0C0C0,color:#000
    style D fill:#FFD700,color:#000
    style G fill:#6B7280,color:#fff
```

</details>


---
## 7. Repository Structure 📁

The project repository is organized into clearly defined directories to separate the source datasets, technical documentation, SQL development, SSIS implementation, data quality testing, and supporting assets.

This structure provides a clear overview of the project components and makes it easier to navigate and maintain the solution.

##### Project Directory

<details>
<summary><strong style="color:#0969DA;">📂 View Project Repository Structure</strong></summary>

```text
olist_dwh_solution/
│
├── 01_datasets/
│   └── Source datasets and data resources
│
├── 02_documentation/
│   └── Project documentation and technical diagrams
│
├── 03_sql/
│   │
│   ├── 00_master/
│   │   └── Master ETL setup and infrastructure scripts
│   │
│   ├── 01_bronze_load/
│   │   └── Bronze layer SQL scripts
│   │
│   ├── 02_silver_transform/
│   │   └── Silver layer transformation scripts
│   │
│   ├── 03_gold_dimensions/
│   │   └── Dimension table creation and loading scripts
│   │
│   ├── 04_gold_facts/
│   │   └── Fact table creation and loading scripts
│   │
│   ├── 05_analytics_queries/
│   │   └── Business analysis and reporting queries
│   │
│   └── data_profiling/
│       └── Source data exploration and profiling scripts
│
├── 04_ssis_olist_dwh/
│   └── SSIS solution and ETL packages
│
├── 05_tests/
│   └── Data quality and validation scripts
│
├── 06_assets/
│   └── Supporting project assets
│
├── .gitignore
│   └── Git exclusion rules
│
└── README.md
    └── Main project documentation
```

</details>


---
## 8. Data Warehouse Design 🗄️

The Olist Data Warehouse is implemented in a SQL Server database named olist_dwh, organised into four schemas: bronze, silver, gold, and etl.

The Gold Layer follows a Star Schema dimensional modelling approach, separating measurable business events into fact tables and descriptive business attributes into dimension tables. This structure supports analytical queries across sales, customers, products, sellers, payments, and customer reviews.

##### Database Structure

The database is organised into four schemas, each serving a specific purpose:

| Schema | Responsibility |
|---|---|
| bronze | Stores raw source data as received from the original CSV files, together with ingestion metadata. |
| silver | Stores cleansed, standardised, and transformed data prepared for analytical modelling. |
| gold | Contains the dimensional model, including fact and dimension tables used for reporting and analytics. |
| etl | Manages ETL batch execution, load tracking, auditing, and pipeline monitoring. |

**Database Structure Diagram**

<details>
<summary><strong><span style="color:#0969DA;">🧜‍♀️ View SQL Server Database Structure</span></strong></summary>

```mermaid
flowchart TB
    DB[("SQL SERVER DATABASE<br/>olist_dwh")]

    subgraph DWH["OLIST DATA WAREHOUSE"]
        direction LR

        B["🥉 BRONZE<br/><br/>Raw Data<br/>9 Source Tables"]
        S["🥈 SILVER<br/><br/>Cleansed &<br/>Standardised Data"]
        G["🥇 GOLD<br/><br/>Fact Tables<br/>Dimension Tables"]
        E["⚙️ ETL<br/><br/>Batch Logging<br/>Load Auditing"]

        B --> S
        S --> G
    end

    DB --> B
    DB --> S
    DB --> G
    DB --> E

    E -.-> B
    E -.-> S
    E -.-> G

    classDef database fill:#263238,color:#FFFFFF,stroke:#263238,stroke-width:2px
    classDef bronze fill:#B87333,color:#FFFFFF,stroke:#8B572A,stroke-width:2px
    classDef silver fill:#D1D5DB,color:#1F2937,stroke:#9CA3AF,stroke-width:2px
    classDef gold fill:#D4AF37,color:#1F2937,stroke:#A88925,stroke-width:2px
    classDef etl fill:#374151,color:#FFFFFF,stroke:#1F2937,stroke-width:2px

    class DB database
    class B bronze
    class S silver
    class G gold
    class E etl

    style DWH fill:#F8FAFC,stroke:#CBD5E1,stroke-width:2px
```

**Diagram Legend**

- Solid arrows represent data movement between the Medallion Architecture layers.
- Dashed arrows represent ETL orchestration and control.

</details>

##### Gold Layer – Dimensional Modelling

The Gold Layer consists of three fact tables and seven dimension tables.

**Fact Tables**

| Fact Table | Grain | Purpose |
|---|---|---|
| fact_sales | One row per order item | Supports sales, product, seller, and customer analysis. |
| fact_payments | One row per payment line per order | Supports payment method and payment value analysis. |
| fact_reviews | One row per review | Supports customer review and satisfaction analysis. |

**Dimension Tables**

| Dimension Table | Purpose |
|---|---|
| dim_date | Provides calendar attributes for time-based analysis. |
| dim_customer | Stores customer attributes and historical changes. |
| dim_product | Provides product and product category details. |
| dim_seller | Stores seller-related descriptive information. |
| dim_geography | Provides geographical attributes using Brazilian ZIP-code prefixes. |
| dim_order_status | Describes the different order statuses. |
| dim_payment_type | Describes the available payment methods. |

##### Dimensional Modelling Principles

The following dimensional modelling principles were applied:

- **Fact table grain:** Each fact table has a clearly defined grain to ensure that measures are stored at the correct level of detail.
- **Surrogate keys:** Dimension tables use surrogate keys to identify dimension records and support relationships with fact tables.
- **Unknown members:** Each dimension includes an Unknown record with a surrogate key of -1, ensuring that fact records can be loaded without NULL dimension references.
- **Slowly Changing Dimension Type 2:** The customer dimension implements SCD Type 2 to preserve historical changes to selected customer attributes, including city and state.
- **Shared geography dimension:** Customer and seller geographical information is represented through a shared geography dimension based on Brazilian ZIP-code prefixes.

##### Gold Layer – Star Schema

The Gold Layer uses a Star Schema to organise business measurements around descriptive dimensions. This design supports analytical reporting while keeping the fact table grains separate.

<details>
<summary><strong><span style="color:#0969DA;">⭐ View Gold Layer Star Schema</span></strong></summary>

<br>

**Implemented Gold Layer Star Schema – SQL Server Management Studio**

![Gold Layer Star Schema](06_assets/gold_star_schema.png)

</details>


---
## 9. ETL Implementation ⚙️

The ETL process was implemented using SQL Server Integration Services (SSIS). The implementation consists of a central Master Package and four supporting packages responsible for loading and transforming data across the warehouse layers.

##### Master Package – Workflow Orchestration

The 00_master.dtsx package coordinates the execution of the entire ETL workflow. It prepares the database environment, initializes ETL auditing and executes the individual packages in sequence.

<details>
<summary><strong style="color:#0969DA;"> View 00_master – Master Package Execution</strong></summary>

<br>

![00_master Execution](06_assets/00_master_execution.png)

</details>

##### Bronze Layer – Data Ingestion

The 01_bronze_load.dtsx package ingests the nine source CSV datasets into the Bronze layer. The process uses Flat File Sources, Derived Column transformations and OLE DB Destinations, with additional metadata columns for load tracking.

<details>
<summary><strong style="color:#0969DA;"> View 01_bronze_load – Bronze Package Execution</strong></summary>

<br>

![Bronze Execution](06_assets/01_bronze_execution.png)

</details>

##### Silver Layer – Data Transformation

The 02_silver_transform.dtsx package performs data cleansing, standardisation, type conversions and other preparation steps before loading the transformed data into the Silver layer.

<details>
<summary><strong style="color:#0969DA;"> View 02_silver_transform – Silver Package Execution</strong></summary>

<br>

![Silver Execution](06_assets/02_silver_execution.png)

</details>

##### Gold Layer – Dimensional Loading

The Gold implementation is divided into two packages. The 03_gold_dimensions.dtsx package creates and loads the seven dimension tables, while 04_gold_facts.dtsx loads the three fact tables according to their defined grains.

The customer dimension also implements Slowly Changing Dimension Type 2 (SCD Type 2) to preserve historical changes to selected customer attributes.

<details>
<summary><strong style="color:#0969DA;"> View 03_gold_dimensions – Dimension Package Execution</strong></summary>

<br>

![Gold Dimensions Execution](06_assets/03_gold_dimensions_execution.png)

</details>

<details>
<summary><strong style="color:#0969DA;"> View 04_gold_facts – Fact Package Execution</strong></summary>

<br>

![Gold Facts Execution](06_assets/04_gold_facts_execution.png)

</details>


---
## 10. Design Decisions 🧠

Several design decisions were made during the development of the Olist Data Warehouse to improve data integrity, maintainability, historical tracking and analytical accuracy.

##### Medallion Architecture

The Bronze, Silver and Gold architecture separates raw data ingestion, data cleansing and business-ready analytical data. This makes the ETL process easier to manage, troubleshoot and maintain.

##### Fact Table Separation

Sales, payments and reviews are stored in separate fact tables because they represent different business processes and have different grains. This prevents measure duplication and incorrect aggregations during analysis.

##### Customer Identification

The customer_unique_id was selected as the business key for dim_customer rather than customer_id. This allows customer activity to be tracked across multiple orders.

##### Historical Data Tracking

SCD Type 2 was implemented in dim_customer to preserve historical changes to selected customer attributes, including city and state, rather than simply overwriting previous values.

##### Unknown Dimension Members

Each dimension contains an Unknown record with a surrogate key of `-1`. This ensures that fact records can retain valid dimension references when corresponding descriptive information is unavailable.

##### Shared Geography Dimension

A shared dim_geography was implemented to represent geographical information for both customers and sellers. This reduces duplication and promotes consistency in geographical analysis.

## 11. Data Quality & Validation 🧪


---
Data quality tests were implemented to verify data completeness, consistency and integrity across the Bronze, Silver and Gold layers. The validation queries are maintained in 05_tests/data_quality_checks.sql, with execution screenshots stored in 06_assets/.

##### 1 Bronze Layer – Row Count Validation

Verified that all nine Bronze tables matched their expected source CSV record counts.

**Result:** All nine tables matched their expected record counts, with zero discrepancies.

<details>
<summary><strong><span style="color:#0969DA;"> View Test 01 – Bronze Row Count Validation</span></strong></summary>

<br>

![Test 01 - Bronze Row Count Validation](06_assets/test_01_bronze_row_count_validation.png)

</details>

##### 2 Silver Layer – Duplicate Review Validation

Checked for duplicate review_id values in the Silver order reviews table.

<details>
<summary><strong><span style="color:#0969DA;"> View Test 02 – Silver Duplicate Review Validation</span></strong></summary>

<br>

![Test 02 - Silver Duplicate Review Validation](06_assets/test_02_silver_duplicate_review_validation.png)

</details>

##### 3 Silver Layer – Geolocation Validation

Verified that each ZIP code prefix appears only once in the cleansed Silver geolocation table.

<details>
<summary><strong><span style="color:#0969DA;"> View Test 03 – Silver Geolocation ZIP Validation</span></strong></summary>

<br>

![Test 03 - Silver Geolocation ZIP Validation](06_assets/test_03_silver_geolocation_zip_validation.png)

</details>

##### 4 Gold Layer – Business Key Validation

Checked Gold dimension tables for NULL business keys to ensure dimension records are correctly identified.

<details>
<summary><strong><span style="color:#0969DA;"> View Test 04 – Gold Dimension Business Key Validation</span></strong></summary>

<br>

![Test 04 - Gold Dimension Business Key Validation](06_assets/test_04_gold_dimension_business_key_validation.png)

</details>

##### 5 Gold Layer – Surrogate Key Validation

Verified that surrogate keys are unique and contain no NULL values across the seven Gold dimensions.

<details>
<summary><strong><span style="color:#0969DA;"> View Test 05 – Gold Dimension Surrogate Key Validation</span></strong></summary>

<br>

![Test 05 - Gold Dimension Surrogate Key Validation](06_assets/test_05_gold_dimension_surrogate_key_validation.png)

</details>

##### 6 Gold Layer – Foreign Key Validation

Checked fact table foreign key relationships to ensure referenced dimension records exist.

<details>
<summary><strong><span style="color:#0969DA;"> View Test 06 – Gold Fact Foreign Key Validation</span></strong></summary>

<br>

![Test 06 - Gold Fact Foreign Key Validation](06_assets/test_06_gold_fact_foreign_key_validation.png)

</details>

##### 7 Gold Layer – Sales Reconciliation

Compared the total sales price in gold.fact_sales against silver.order_items.

<details>
<summary><strong><span style="color:#0969DA;"> View Test 07 – Gold Sales Total Reconciliation</span></strong></summary>

<br>

![Test 07 - Gold Sales Total Reconciliation](06_assets/test_07_gold_sales_total_reconciliation.png)

</details>

##### 8 Gold Layer – Payment Reconciliation

Compared the total payment value in gold.fact_payments against silver.order_payments.

<details>
<summary><strong><span style="color:#0969DA;"> View Test 08 – Gold Payment Total Reconciliation</span></strong></summary>

<br>

![Test 08 - Gold Payment Total Reconciliation](06_assets/test_08_payment_total_reconciliation.png)

</details>

##### 9 Gold Layer – SCD Type 2 Validation

Verified that each customer_unique_id has no more than one current record in gold.dim_customer.

<details>
<summary><strong><span style="color:#0969DA;"> View Test 09 – Gold Customer SCD Type 2 Validation</span></strong></summary>

<br>

![Test 09 - Gold Customer SCD Type 2 Validation](06_assets/test_09_gold_customer_scd_type_2_validation.png)

</details>

##### 10 Silver Layer – Negative Value Validation

Checked for negative prices and freight values in Silver order items.

<details>
<summary><strong><span style="color:#0969DA;"> View Test 10 – Silver Negative Price & Freight Validation</span></strong></summary>

<br>

![Test 10 - Silver Negative Price & Freight Validation](06_assets/test_10_silver_negative_price_freight_validation.png)

</details>

## 12. Analytics & Business Insights 📊


---
SQL analytical queries were developed using the Gold layer to answer eight business questions covering sales performance, product categories, seller performance, customer behaviour, payments and delivery operations.

The analytical SQL scripts are maintained in `03_sql/05_analytics_queries/`, with execution evidence stored in `06_assets/`.

##### 1 Monthly Revenue and Order Count Trend

Analysed monthly revenue and order volumes between 2017 and 2018 to understand sales performance over time.

<details>
<summary><strong><span style="color:#0969DA;"> View Q1 – Monthly Revenue and Order Count</span></strong></summary>

<br>

![Q1 - Monthly Revenue and Order Count](06_assets/analytics_q01_monthly_revenue_order_count.png)

</details>

##### 2 Top 10 Product Categories by Revenue

Identified the ten highest-revenue English product categories using sales data and the product dimension.

**Key finding:** Health & Beauty generated the highest revenue among the categories analysed.

<details>
<summary><strong><span style="color:#0969DA;"> View Q2 – Top 10 Product Categories</span></strong></summary>

<br>

![Q2 - Top 10 Product Categories](06_assets/analytics_q02_top_10_product_categories.png)

</details>

##### 3 Seller Revenue and Review Performance

Ranked the top ten sellers by revenue and compared their performance using average customer review scores. Distinct order-seller pairs were used to prevent review duplication.

<details>
<summary><strong><span style="color:#0969DA;"> View Q3 – Top 10 Sellers by Revenue and Reviews</span></strong></summary>

<br>

![Q3 - Top 10 Sellers](06_assets/analytics_q03_top_10_sellers_revenue_reviews.png)

</details>

##### 4 Late Deliveries by Customer State

Calculated the percentage of late deliveries across customer states to identify geographical differences in delivery performance.

**Key finding:** AL recorded the highest late delivery percentage at 23.93%.

<details>
<summary><strong><span style="color:#0969DA;"> View Q4 – Late Deliveries by Customer State</span></strong></summary>

<br>

![Q4 - Late Deliveries by Customer State](06_assets/analytics_q04_late_deliveries_by_customer_state.png)

</details>

##### 5 Average Delivery Days by State Route

Examined the top ten seller-to-customer state routes by order volume and calculated their average delivery times.

**Key finding:** The SP-to-SP route recorded 30,829 orders, with an average delivery time of approximately 7.86 days.

<details>
<summary><strong><span style="color:#0969DA;"> View Q5 – Average Delivery Days by State Route</span></strong></summary>

<br>

![Q5 - Average Delivery Days by State Route](06_assets/analytics_q05_average_delivery_days_by_state_route.png)

</details>

##### 6 Payment Type Analysis

Analysed payment value distribution, revenue contribution and average installments across payment types.

**Key finding:** Credit cards contributed approximately 78.34% of total payment value.

<details>
<summary><strong><span style="color:#0969DA;"> View Q6 – Payment Type Revenue and Installments</span></strong></summary>

<br>

![Q6 - Payment Type Analysis](06_assets/analytics_q06_payment_type_revenue_installments.png)

</details>

##### 7 Repeat Customer Rate

Calculated the percentage of customers who placed more than one order using customer_unique_id to identify repeat purchasing behaviour.

**Key finding:** 2,913 out of 95,420 customers were repeat customers, representing 3.05%.

<details>
<summary><strong><span style="color:#0969DA;"> View Q7 – Repeat Customer Rate</span></strong></summary>

<br>

![Q7 - Repeat Customer Rate](06_assets/analytics_q07_repeat_customer_rate.png)

</details>

##### 8 Late Delivery Impact on Review Scores

Compared average customer review scores between late deliveries and on-time or early deliveries using order-level review records.

**Key finding:** Late deliveries received an average review score of 2.57, compared with 4.30 for on-time or early deliveries.

<details>
<summary><strong><span style="color:#0969DA;"> View Q8 – Late Delivery and Review Scores</span></strong></summary>

<br>

![Q8 - Late Delivery and Review Scores](06_assets/analytics_q08_late_delivery_review_scores.png)

</details>

---

## 13. What I Learned 📚

Building this project has given me a much better understanding of what goes into developing a data warehouse beyond simply writing SQL queries. I had to think about how data moves through each layer, how to handle data quality issues, and how to design fact and dimension tables around clearly defined business processes.

One of the biggest lessons for me was understanding why grain matters. Keeping sales, payments and reviews in separate fact tables helped me avoid double-counting and made the analytical results more reliable. Implementing customer history with SCD Type 2 also helped me understand how a data warehouse can preserve changes over time instead of only keeping the latest version.

Working with SSIS taught me the importance of orchestration, logging and being able to monitor each stage of an ETL process. I also learned that testing and documentation are not tasks to leave until the end. They are part of building a solution that can be understood, checked and maintained.

There were challenges along the way, but working through them helped me become more confident in breaking a larger engineering problem into smaller steps, validating the results, and improving the solution as I went.

---

## 14. Closing

This project brought together the concepts I have been learning in SQL Server, SSIS, data warehousing and analytical modelling. It has been a valuable step in my journey towards becoming a Data Engineer, and a practical example of how raw business data can be transformed into a structured foundation for analysis.

Thank you for taking the time to explore my work.

