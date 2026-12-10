
/*
    olist data warehouse solution
    layer: bronze
    objective: validate bronze layer implementation
*/

USE [olist_dwh];

SET NOCOUNT ON;


/* =========================================================
    bronze table validation
   ========================================================= */

SELECT
    table_name,
    CASE
        WHEN OBJECT_ID('bronze.' + table_name, 'U') IS NOT NULL
        THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM
(
    VALUES
        ('customers'),
        ('geolocation'),
        ('order_items'),
        ('order_payments'),
        ('order_reviews'),
        ('orders'),
        ('products'),
        ('sellers'),
        ('product_category_name_translation')
) AS expected(table_name);


/* =========================================================
    bronze metadata validation
   ========================================================= */

SELECT
    t.name AS table_name,
    COUNT(c.column_id) AS metadata_columns_found,
    CASE
        WHEN COUNT(c.column_id) = 3 THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM sys.tables t
LEFT JOIN sys.columns c
    ON c.object_id = t.object_id
    AND c.name IN
    (
        'dwh_load_ts',
        'dwh_source_file',
        'dwh_batch_id'
    )
WHERE t.schema_id = SCHEMA_ID('bronze')
GROUP BY t.name
ORDER BY t.name;


/* =========================================================
    bronze load log validation
   ========================================================= */

SELECT
    'etl.bronze_load_log' AS table_name,
    CASE
        WHEN OBJECT_ID('etl.bronze_load_log', 'U') IS NOT NULL
        THEN 'PASS'
        ELSE 'FAIL'
    END AS status;


/* inspect bronze load log records */

IF OBJECT_ID('etl.bronze_load_log', 'U') IS NOT NULL
BEGIN

    SELECT
        load_log_id,
        batch_id,
        source_file,
        rows_loaded,
        load_status,
        load_timestamp
    FROM etl.bronze_load_log
    ORDER BY load_log_id DESC;

END;



/* =========================================================
    bronze metadata population validation
   ========================================================= */

SELECT
    table_name,
    total_rows,
    rows_missing_load_ts,
    rows_missing_source_file,
    rows_missing_batch_id,
    CASE
        WHEN rows_missing_load_ts = 0
         AND rows_missing_source_file = 0
         AND rows_missing_batch_id = 0
        THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM
(
    SELECT
        'customers' AS table_name,
        COUNT(*) AS total_rows,
        SUM(CASE WHEN dwh_load_ts IS NULL THEN 1 ELSE 0 END) AS rows_missing_load_ts,
        SUM(CASE WHEN dwh_source_file IS NULL OR LTRIM(RTRIM(dwh_source_file)) = '' THEN 1 ELSE 0 END) AS rows_missing_source_file,
        SUM(CASE WHEN dwh_batch_id IS NULL THEN 1 ELSE 0 END) AS rows_missing_batch_id
    FROM bronze.customers

    UNION ALL

    SELECT
        'geolocation',
        COUNT(*),
        SUM(CASE WHEN dwh_load_ts IS NULL THEN 1 ELSE 0 END),
        SUM(CASE WHEN dwh_source_file IS NULL OR LTRIM(RTRIM(dwh_source_file)) = '' THEN 1 ELSE 0 END),
        SUM(CASE WHEN dwh_batch_id IS NULL THEN 1 ELSE 0 END)
    FROM bronze.geolocation

    UNION ALL

    SELECT
        'order_items',
        COUNT(*),
        SUM(CASE WHEN dwh_load_ts IS NULL THEN 1 ELSE 0 END),
        SUM(CASE WHEN dwh_source_file IS NULL OR LTRIM(RTRIM(dwh_source_file)) = '' THEN 1 ELSE 0 END),
        SUM(CASE WHEN dwh_batch_id IS NULL THEN 1 ELSE 0 END)
    FROM bronze.order_items

    UNION ALL

    SELECT
        'order_payments',
        COUNT(*),
        SUM(CASE WHEN dwh_load_ts IS NULL THEN 1 ELSE 0 END),
        SUM(CASE WHEN dwh_source_file IS NULL OR LTRIM(RTRIM(dwh_source_file)) = '' THEN 1 ELSE 0 END),
        SUM(CASE WHEN dwh_batch_id IS NULL THEN 1 ELSE 0 END)
    FROM bronze.order_payments

    UNION ALL

    SELECT
        'order_reviews',
        COUNT(*),
        SUM(CASE WHEN dwh_load_ts IS NULL THEN 1 ELSE 0 END),
        SUM(CASE WHEN dwh_source_file IS NULL OR LTRIM(RTRIM(dwh_source_file)) = '' THEN 1 ELSE 0 END),
        SUM(CASE WHEN dwh_batch_id IS NULL THEN 1 ELSE 0 END)
    FROM bronze.order_reviews

    UNION ALL

    SELECT
        'orders',
        COUNT(*),
        SUM(CASE WHEN dwh_load_ts IS NULL THEN 1 ELSE 0 END),
        SUM(CASE WHEN dwh_source_file IS NULL OR LTRIM(RTRIM(dwh_source_file)) = '' THEN 1 ELSE 0 END),
        SUM(CASE WHEN dwh_batch_id IS NULL THEN 1 ELSE 0 END)
    FROM bronze.orders

    UNION ALL

    SELECT
        'products',
        COUNT(*),
        SUM(CASE WHEN dwh_load_ts IS NULL THEN 1 ELSE 0 END),
        SUM(CASE WHEN dwh_source_file IS NULL OR LTRIM(RTRIM(dwh_source_file)) = '' THEN 1 ELSE 0 END),
        SUM(CASE WHEN dwh_batch_id IS NULL THEN 1 ELSE 0 END)
    FROM bronze.products

    UNION ALL

    SELECT
        'sellers',
        COUNT(*),
        SUM(CASE WHEN dwh_load_ts IS NULL THEN 1 ELSE 0 END),
        SUM(CASE WHEN dwh_source_file IS NULL OR LTRIM(RTRIM(dwh_source_file)) = '' THEN 1 ELSE 0 END),
        SUM(CASE WHEN dwh_batch_id IS NULL THEN 1 ELSE 0 END)
    FROM bronze.sellers

    UNION ALL

    SELECT
        'product_category_name_translation',
        COUNT(*),
        SUM(CASE WHEN dwh_load_ts IS NULL THEN 1 ELSE 0 END),
        SUM(CASE WHEN dwh_source_file IS NULL OR LTRIM(RTRIM(dwh_source_file)) = '' THEN 1 ELSE 0 END),
        SUM(CASE WHEN dwh_batch_id IS NULL THEN 1 ELSE 0 END)
    FROM bronze.product_category_name_translation

) AS metadata_checks;



/* =========================================================
    bronze row count validation
   ========================================================= */

DECLARE @batch_id INT;

SELECT @batch_id = MAX(batch_id)
FROM etl.batch_log;

WITH bronze_counts AS
(
    SELECT 'bronze.customers' AS table_name, COUNT(*) AS actual_rows FROM bronze.customers
    UNION ALL
    SELECT 'bronze.geolocation', COUNT(*) FROM bronze.geolocation
    UNION ALL
    SELECT 'bronze.order_items', COUNT(*) FROM bronze.order_items
    UNION ALL
    SELECT 'bronze.order_payments', COUNT(*) FROM bronze.order_payments
    UNION ALL
    SELECT 'bronze.order_reviews', COUNT(*) FROM bronze.order_reviews
    UNION ALL
    SELECT 'bronze.orders', COUNT(*) FROM bronze.orders
    UNION ALL
    SELECT 'bronze.products', COUNT(*) FROM bronze.products
    UNION ALL
    SELECT 'bronze.sellers', COUNT(*) FROM bronze.sellers
    UNION ALL
    SELECT 'bronze.product_category_name_translation', COUNT(*)
    FROM bronze.product_category_name_translation
)
SELECT
    b.table_name,
    l.batch_id,
    l.rows_read,
    b.actual_rows,
    CASE
        WHEN l.table_name IS NULL THEN 'FAIL - MISSING LOG'
        WHEN l.rows_read = b.actual_rows THEN 'PASS'
        ELSE 'FAIL - COUNT MISMATCH'
    END AS status
FROM bronze_counts b
LEFT JOIN etl.load_log l
    ON l.table_name = b.table_name
    AND l.batch_id = @batch_id
    AND l.package = '01_bronze_load'
ORDER BY b.table_name;



/* =========================================================
    bronze etl logging validation
   ========================================================= */

DECLARE @batch_id INT;

SELECT @batch_id = MAX(batch_id)
FROM etl.batch_log;

WITH expected_tables AS
(
    SELECT table_name
    FROM
    (
        VALUES
            ('bronze.customers'),
            ('bronze.geolocation'),
            ('bronze.order_items'),
            ('bronze.order_payments'),
            ('bronze.order_reviews'),
            ('bronze.orders'),
            ('bronze.products'),
            ('bronze.sellers'),
            ('bronze.product_category_name_translation')
    ) AS expected(table_name)
)
SELECT
    e.table_name,
    @batch_id AS batch_id,
    COUNT(l.load_log_id) AS log_entries,
    CASE
        WHEN COUNT(l.load_log_id) = 0 THEN 'FAIL - MISSING LOG'
        WHEN SUM(CASE WHEN l.rows_error > 0 THEN 1 ELSE 0 END) > 0
            THEN 'FAIL - ERRORS RECORDED'
        ELSE 'PASS'
    END AS status
FROM expected_tables e
LEFT JOIN etl.load_log l
    ON l.table_name = e.table_name
    AND l.batch_id = @batch_id
    AND l.package = '01_bronze_load'
GROUP BY e.table_name
ORDER BY e.table_name;