/*
    olist data warehouse - data quality checks

    purpose:
    these checks help me confirm that data is loaded correctly,
    cleaned properly and modelled correctly.

    how to use:
    - run one test at a time.
    - a test that returns no rows has passed.
    - a test that returns rows needs investigation.

    database names:
    - bronze: olist_stg
    - silver and gold: olist_dwh

  
*/


/* ============================================================
   test 1: bronze row count must match the csv row count
   ============================================================

   i want to make sure that every record from each csv file
   was loaded into its bronze table.

   the expected counts below exclude the csv header row.
*/

USE [olist_dwh];
GO

SELECT
    'customers' AS table_name,
    99441 AS expected_rows,
    COUNT(*) AS actual_rows
FROM [olist_stg].[bronze].[customers]
HAVING COUNT(*) <> 99441

UNION ALL

SELECT
    'geolocation',
    1000163,
    COUNT(*)
FROM [olist_stg].[bronze].[geolocation]
HAVING COUNT(*) <> 1000163

UNION ALL

SELECT
    'order_items',
    112650,
    COUNT(*)
FROM [olist_stg].[bronze].[order_items]
HAVING COUNT(*) <> 112650

UNION ALL

SELECT
    'order_payments',
    103886,
    COUNT(*)
FROM [olist_stg].[bronze].[order_payments]
HAVING COUNT(*) <> 103886

UNION ALL

SELECT
    'order_reviews',
    99224,
    COUNT(*)
FROM [olist_stg].[bronze].[order_reviews]
HAVING COUNT(*) <> 99224

UNION ALL

SELECT
    'orders',
    99441,
    COUNT(*)
FROM [olist_stg].[bronze].[orders]
HAVING COUNT(*) <> 99441

UNION ALL

SELECT
    'products',
    32951,
    COUNT(*)
FROM [olist_stg].[bronze].[products]
HAVING COUNT(*) <> 32951

UNION ALL

SELECT
    'sellers',
    3095,
    COUNT(*)
FROM [olist_stg].[bronze].[sellers]
HAVING COUNT(*) <> 3095

UNION ALL

SELECT
    'category_translation',
    71,
    COUNT(*)
FROM [olist_stg].[bronze].[product_category_name_translation]
HAVING COUNT(*) <> 71;
GO


/* ============================================================
   test 2: no duplicate review_id in silver
   ============================================================

   each review should have one record in the silver table.
   duplicates could cause review counts to be overstated.
*/

SELECT
    review_id,
    COUNT(*) AS number_of_records
FROM [silver].[order_reviews]
GROUP BY review_id
HAVING COUNT(*) > 1;
GO


/* ============================================================
   test 3: one row per zip_code_prefix in silver geolocation
   ============================================================

   the source geolocation file has multiple records for some
   zip code prefixes. in silver, i want one prepared record
   for each zip code prefix.
*/

SELECT
    geolocation_zip_code_prefix,
    COUNT(*) AS number_of_records
FROM [silver].[geolocation]
GROUP BY geolocation_zip_code_prefix
HAVING COUNT(*) > 1;
GO


/* ============================================================
   test 4: no null business keys in gold dimensions
   ============================================================

   a business key identifies the real-world record represented
   by a dimension row. it should not be null.
*/

SELECT *
FROM [gold].[dim_customer]
WHERE customer_unique_id IS NULL;

SELECT *
FROM [gold].[dim_product]
WHERE product_id IS NULL;

SELECT *
FROM [gold].[dim_seller]
WHERE seller_id IS NULL;

SELECT *
FROM [gold].[dim_geography]
WHERE geography_zip_code_prefix IS NULL;

SELECT *
FROM [gold].[dim_order_status]
WHERE order_status IS NULL;

SELECT *
FROM [gold].[dim_payment_type]
WHERE payment_type IS NULL;
GO


/* ============================================================
   test 5: every dimension surrogate key must be unique
   ============================================================

   the surrogate key is the key used to connect a fact table
   to its dimension. i do not want duplicate or null keys.
*/

SELECT customer_key, COUNT(*) AS number_of_records
FROM [gold].[dim_customer]
GROUP BY customer_key
HAVING customer_key IS NULL OR COUNT(*) > 1;

SELECT product_key, COUNT(*) AS number_of_records
FROM [gold].[dim_product]
GROUP BY product_key
HAVING product_key IS NULL OR COUNT(*) > 1;

SELECT seller_key, COUNT(*) AS number_of_records
FROM [gold].[dim_seller]
GROUP BY seller_key
HAVING seller_key IS NULL OR COUNT(*) > 1;

SELECT geography_key, COUNT(*) AS number_of_records
FROM [gold].[dim_geography]
GROUP BY geography_key
HAVING geography_key IS NULL OR COUNT(*) > 1;

SELECT order_status_key, COUNT(*) AS number_of_records
FROM [gold].[dim_order_status]
GROUP BY order_status_key
HAVING order_status_key IS NULL OR COUNT(*) > 1;

SELECT payment_type_key, COUNT(*) AS number_of_records
FROM [gold].[dim_payment_type]
GROUP BY payment_type_key
HAVING payment_type_key IS NULL OR COUNT(*) > 1;

SELECT date_key, COUNT(*) AS number_of_records
FROM [gold].[dim_date]
GROUP BY date_key
HAVING date_key IS NULL OR COUNT(*) > 1;
GO


/* ============================================================
   test 6: no orphan foreign keys in gold fact tables
   ============================================================

   i want to make sure that every foreign key in a fact table
   has a matching surrogate key in the correct dimension.

   these checks assume the fact tables use the foreign key
   columns listed below. if my actual column names differ,
   i must update the query to match them.
*/

-- fact_sales: check the product dimension
SELECT f.product_key
FROM [gold].[fact_sales] AS f
LEFT JOIN [gold].[dim_product] AS d
    ON f.product_key = d.product_key
WHERE d.product_key IS NULL;

-- fact_sales: check the seller dimension
SELECT f.seller_key
FROM [gold].[fact_sales] AS f
LEFT JOIN [gold].[dim_seller] AS d
    ON f.seller_key = d.seller_key
WHERE d.seller_key IS NULL;

-- fact_sales: check the customer dimension
SELECT f.customer_key
FROM [gold].[fact_sales] AS f
LEFT JOIN [gold].[dim_customer] AS d
    ON f.customer_key = d.customer_key
WHERE d.customer_key IS NULL;

-- fact_sales: check the date dimension
SELECT
    f.order_date_key
FROM [gold].[fact_sales] AS f
LEFT JOIN [gold].[dim_date] AS d
    ON f.order_date_key = d.date_key
WHERE d.date_key IS NULL;
GO
-- fact_payments: check the payment type dimension
SELECT f.payment_type_key
FROM [gold].[fact_payments] AS f
LEFT JOIN [gold].[dim_payment_type] AS d
    ON f.payment_type_key = d.payment_type_key
WHERE d.payment_type_key IS NULL;

-- fact_reviews: check the customer dimension
SELECT f.customer_key
FROM [gold].[fact_reviews] AS f
LEFT JOIN [gold].[dim_customer] AS d
    ON f.customer_key = d.customer_key
WHERE d.customer_key IS NULL;
GO


/* ============================================================
   test 7: sales price total must match silver order_items
   ============================================================

   fact_sales is loaded from silver.order_items.
   the total price should remain the same after the gold load.
*/

SELECT
    SUM(price) AS total_price
FROM [gold].[fact_sales]
HAVING SUM(price) <> (
    SELECT SUM(price)
    FROM [silver].[order_items]
);
GO


/* ============================================================
   test 8: payment total must match silver order_payments
   ============================================================

   fact_payments is loaded from silver.order_payments.
   the total payment value should remain the same after the
   gold load.
*/

SELECT
    SUM(payment_value) AS total_payment_value
FROM [gold].[fact_payments]
HAVING SUM(payment_value) <> (
    SELECT SUM(payment_value)
    FROM [silver].[order_payments]
);
GO


/* ============================================================
   test 9: only one current customer record per customer_unique_id
   ============================================================

   dim_customer uses scd type 2.
   a customer can have historical records, but only one record
   should be marked as the current record.
*/

SELECT
    customer_unique_id,
    COUNT(*) AS current_records
FROM [gold].[dim_customer]
WHERE is_current = 1
GROUP BY customer_unique_id
HAVING COUNT(*) > 1;
GO


/* ============================================================
   test 10: no negative prices or freight values in silver
   ============================================================

   prices and freight values should not be negative.
   negative values could affect sales and freight reporting.
*/

SELECT *
FROM [silver].[order_items]
WHERE price < 0
   OR freight_value < 0;
GO


