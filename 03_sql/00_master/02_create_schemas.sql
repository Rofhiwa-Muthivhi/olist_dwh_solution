/* =============================================================
   create schemas: bronze, silver, gold, etl, batch id sequence
   ============================================================= */

/* use IF SCHEMA_ID to check if the schemas already
   exist and avoid errors when rerunning the script
   */

-- create schemas in the data warehouse database
USE olist_dwh;

-- bronze
IF SCHEMA_ID('bronze') IS NULL
BEGIN
    EXEC('CREATE SCHEMA bronze');
END;

-- silver 

IF SCHEMA_ID('silver') IS NULL
BEGIN
    EXEC('CREATE SCHEMA silver');
END;

-- gold
IF SCHEMA_ID('gold') IS NULL
BEGIN
    EXEC('CREATE SCHEMA gold');
END;


-- etl
IF SCHEMA_ID('etl') IS NULL
BEGIN
    EXEC('CREATE SCHEMA etl');
END;


-- batch id sequence
IF OBJECT_ID('etl.batch_id_seq', 'SO') IS NULL
BEGIN
    CREATE SEQUENCE etl.batch_id_seq
        AS INT
        START WITH 1
        INCREMENT BY 1;
END;
