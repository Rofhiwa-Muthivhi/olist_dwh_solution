/* ===================================================
   create schemas: bronze, silver, gold
   =================================================== */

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


