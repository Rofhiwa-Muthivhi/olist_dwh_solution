
USE [olist_dwh];

/* ==========================================================================
   check if the etl schema and load log table exist in the database
   ========================================================================== */

/* return the "exists" if objects have been created and " missing" if objects
   have not been created */

SELECT
    CASE
        WHEN SCHEMA_ID('etl') IS NOT NULL THEN 'exists'
        ELSE 'missing'
    END AS schema_status,

    CASE
        WHEN OBJECT_ID('etl.load_log', 'U') IS NOT NULL THEN 'exists'
        ELSE 'missing'
    END AS load_log_status;
GO

