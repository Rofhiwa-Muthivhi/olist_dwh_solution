<div align="center">
  <img src="06_assets/banner.png" alt="Project Banner" width="100%">
</div>

## 📌 1. Project Overview

In this project, I take on the role of a Data Engineer at Olist, a Brazilian e-commerce marketplace. My assignment is to design and build an end-to-end data warehouse that brings the company's e-commerce data together in one centralized environment.

Using SQL Server and SQL Server Integration Services (SSIS), I build an ETL pipeline based on the Medallion Architecture (Bronze → Silver → Gold). The process involves loading raw data into SQL Server, cleaning and transforming it, and preparing it for analysis through a Star Schema.

The overall goal is to develop a reliable data warehouse that brings together information from different areas of the business, improves data quality, and makes it easier to analyze business performance and generate meaningful insights.

## 🏢 2. Business Context

Olist is a Brazilian online marketplace that connects small businesses with customers. Sellers list their products on the platform, customers place orders, and sellers fulfill those orders through delivery partners.

This business model is easy to relate to in South Africa. Platforms such as Takealot operate in a similar e-commerce environment where customers place orders, businesses fulfill them, deliveries take place, and customers share feedback about their experiences.

Every transaction within this marketplace generates valuable information about customers, sellers, products, orders, payments, deliveries, and customer satisfaction.

This information is important because it helps the business understand how different areas of its operations are performing. For example, management needs to understand which products generate the most revenue, how sellers are performing, whether orders are being delivered on time, and how customers feel about their shopping experiences.

Bringing these different sources of information together creates an opportunity to gain a better understanding of the business as a whole and support informed decision-making.

## ⚠️ 3. Business Problem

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


## 📂 4. Dataset

This project uses the **Brazilian E-Commerce Public Dataset by Olist**, a real-world, anonymized dataset containing approximately 100,000 orders recorded between 2016 and 2018.

The dataset provides the source information used to build the data warehouse and consists of nine CSV files representing different aspects of Olist's e-commerce operations.

### 4.1 Dataset Source

The original datasets were obtained from Kaggle and serve as the source data for the ETL pipeline.

**Dataset:** Brazilian E-Commerce Public Dataset by Olist  
**Platform:** Kaggle

### 4.2 Source Datasets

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

### 4.3 Source Data Considerations

During the initial review of the source datasets, I identified several characteristics that needed to be considered when designing and implementing the data warehouse.

- **Customer identification:** The customer_id identifies a customer record associated with an order, while customer_unique_id identifies the actual customer across multiple orders.
- **Geolocation records:** Multiple geographical records exist for the same ZIP code prefix, requiring aggregation to obtain one representative record per prefix.
- **Order items and payments:** An order can contain multiple items and multiple payment records. These are handled as separate facts in the Gold layer to avoid double-counting.
- **Duplicate reviews:** The source contains duplicate review_id values, requiring deduplication.
- **Product categories:** Some products have missing category information, while two categories are missing from the original English translation file.

These characteristics influence the data preparation, transformation, and modelling decisions implemented throughout the Bronze, Silver, and Gold layers.



## 🧰 5. Technology Stack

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



## 🏗️ 6. Solution Architecture

My solution follows the Medallion Architecture, using three data layers: Bronze, Silver, and Gold. These layers are organized within a single SQL Server database called olist_dwh, with an additional etl schema supporting pipeline auditing and monitoring.

The architecture provides a structured approach to moving data from its original source through successive stages of preparation and transformation until it is ready for business analysis.

### 6.1 Data Architecture

The data warehouse consists of three main layers:

- **Bronze:** Stores the nine source datasets in their original form, with additional warehouse metadata.
- **Silver:** Contains cleansed, standardized, and validated data prepared for analytical modelling.
- **Gold:** Contains the business-ready Star Schema, consisting of dimension and fact tables.

A central SSIS Master Package coordinates the execution of the ETL process across these layers, while the etl schema provides centralized auditing and logging.

### 6.2 Architecture Diagram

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


## 📁 7. Repository Structure

The project repository is organized into clearly defined directories to separate the source datasets, technical documentation, SQL development, SSIS implementation, data quality testing, and supporting assets.

This structure provides a clear overview of the project components and makes it easier to navigate and maintain the solution.

### 7.1 Project Directory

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


### 7.2 Repository Organization

The repository separates SQL development from SSIS implementation while maintaining dedicated locations for documentation, testing, datasets, and supporting resources.

This organization supports modular development, simplifies project navigation, and makes it easier to manage changes through Git and GitHub.