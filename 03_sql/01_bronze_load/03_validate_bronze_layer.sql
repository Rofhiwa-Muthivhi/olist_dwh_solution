/*
    olist data warehouse solution
    layer: bronze
    objective: validate bronze layer implementation
*/

USE [olist_stg];

SET NOCOUNT ON;


/* =========================================================
    schema validation
   ========================================================= */

SELECT
    'bronze' AS schema_name,
    CASE WHEN SCHEMA_ID('bronze') IS NOT NULL
         THEN 'PASS' ELSE 'FAIL'
    END AS status

UNION ALL

SELECT
    'etl',
    CASE WHEN SCHEMA_ID('etl') IS NOT NULL
         THEN 'PASS' ELSE 'FAIL'
    END;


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
    etl load log validation
   ========================================================= */

SELECT
    'etl.load_log' AS table_name,
    CASE
        WHEN OBJECT_ID('etl.load_log', 'U') IS NOT NULL
        THEN 'PASS'
        ELSE 'FAIL'
    END AS status;


/* inspect load log records */

IF OBJECT_ID('etl.load_log', 'U') IS NOT NULL
BEGIN

    SELECT
        load_log_id,
        batch_id,
        source_file,
        rows_loaded,
        load_status,
        load_timestamp
    FROM etl.load_log
    ORDER BY load_log_id DESC;

END;
