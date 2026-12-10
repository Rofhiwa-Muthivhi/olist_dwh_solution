# Olist Data Warehouse – Data Dictionary

## 1. Purpose and Scope

The data dictionary provides a central reference for understanding the data stored in the Olist Data Warehouse.

It defines the meaning and purpose of each column originating from the nine source datasets. It also documents additional columns introduced during the data warehouse development process.


Column definitions are maintained centrally to avoid repeating the same explanations across different layers. Where a column's technical representation changes, such as its data type, the relevant technical differences will be documented separately.

## 2. Central Source Column Definitions

The following sections define the columns from the nine original Olist source datasets.

### 2.1 Customers

**Source:** olist_customers_dataset.csv

| Column | Description |
|---|---|
| customer_id | Identifier assigned to an individual customer record in the source dataset. |
| customer_unique_id | Unique identifier representing a customer's identity across multiple customer records. |
| customer_zip_code_prefix | First five digits of the customer's postal code, used to identify their geographical area. |
| customer_city | City associated with the customer's registered location. |
| customer_state | State associated with the customer's registered location. |

### 2.2 Geolocation

**Source:** olist_geolocation_dataset.csv

| Column | Description |
|---|---|
| geolocation_zip_code_prefix | Postal code prefix associated with a geographical location. |
| geolocation_lat | Latitude coordinate representing the geographical location. |
| geolocation_lng | Longitude coordinate representing the geographical location. |
| geolocation_city | City associated with the postal code prefix. |
| geolocation_state | State associated with the postal code prefix. |

### 2.3 Order Items

**Source:** olist_order_items_dataset.csv

| Column | Description |
|---|---|
| order_id | Identifier linking an item record to its corresponding order. |
| order_item_id | Sequential number identifying an individual item within an order. |
| product_id | Identifier of the product purchased. |
| seller_id | Identifier of the seller responsible for supplying the product. |
| shipping_limit_date | Deadline by which the seller must hand the item over for shipping. |
| price | Price charged for the individual product item, excluding freight. |
| freight_value | Shipping cost associated with the individual item. |

### 2.4 Order Payments

**Source:** olist_order_payments_dataset.csv

| Column | Description |
|---|---|
| order_id | Identifier linking a payment record to its corresponding order. |
| payment_sequential | Sequential number identifying a payment associated with an order. |
| payment_type | Payment method selected by the customer, such as credit card, boleto, or voucher. |
| payment_installments | Number of installments used to complete the payment. |
| payment_value | Monetary amount recorded for the individual payment. |

### 2.5 Order Reviews

**Source:** olist_order_reviews_dataset.csv

| Column | Description |
|---|---|
| review_id | Identifier assigned to a customer review. |
| order_id | Identifier linking the review to its corresponding order. |
| review_score | Rating assigned by the customer to the order experience, ranging from 1 to 5. |
| review_comment_title | Short title or heading provided by the customer as part of the review. |
| review_comment_message | Written feedback or comments submitted by the customer about the order experience. |
| review_creation_date | Date and time when the review was created. |
| review_answer_timestamp | Date and time when the review received a response. |

### 2.6 Orders

**Source:** olist_orders_dataset.csv

| Column | Description |
|---|---|
| order_id | Unique identifier assigned to an order. |
| customer_id | Identifier linking the order to the customer record that placed it. |
| order_status | Status of the order within the order fulfilment process, such as delivered, shipped, or canceled. |
| order_purchase_timestamp | Date and time when the customer placed the order. |
| order_approved_at | Date and time when the order payment was approved. |
| order_delivered_carrier_date | Date and time when the order was handed over to the shipping carrier. |
| order_delivered_customer_date | Date and time when the order was delivered to the customer. |
| order_estimated_delivery_date | Estimated date when the order was expected to be delivered to the customer. |

### 2.7 Products

**Source:** olist_products_dataset.csv

| Column | Description |
|---|---|
| product_id | Unique identifier assigned to a product. |
| product_category_name | Original Portuguese category assigned to the product. |
| product_name_lenght | Length of the product name, as recorded in the source dataset. |
| product_description_lenght | Length of the product description, as recorded in the source dataset. |
| product_photos_qty | Number of photographs associated with the product. |
| product_weight_g | Weight of the product measured in grams. |
| product_length_cm | Length of the product measured in centimeters. |
| product_height_cm | Height of the product measured in centimeters. |
| product_width_cm | Width of the product measured in centimeters. |

### 2.8 Sellers

**Source:** olist_sellers_dataset.csv

| Column | Description |
|---|---|
| seller_id | Unique identifier assigned to a seller. |
| seller_zip_code_prefix | First five digits of the seller's postal code, identifying their geographical area. |
| seller_city | City associated with the seller's registered location. |
| seller_state | State associated with the seller's registered location. |

### 2.9 Product Category Name Translation

**Source:** product_category_name_translation.csv

| Column | Description |
|---|---|
| product_category_name | Original Portuguese product category name. |
| product_category_name_english | English translation of the corresponding Portuguese product category name. |

## 3. Data Warehouse Metadata Columns

The following metadata columns are introduced during the Bronze ingestion process to support data traceability and ETL monitoring.

| Column | Description |
|---|---|
| dwh_load_ts | Records the timestamp associated with the data loading process. |
| dwh_source_file | Identifies the original source file from which the record was ingested. |
| dwh_batch_id | Identifies the ETL batch responsible for loading the record into the data warehouse. |

These columns provide information about when the data was loaded, where it originated, and which ETL execution processed it.

