
/* =========================================================
   create data warehouse databases
   ========================================================= */

/* use IF DB_ID to check if the data warehouse databases
   already exist and avoid errors when rerunning the script
   */

IF DB_ID('olist_dwh') IS NULL
BEGIN
    CREATE DATABASE olist_dwh;
END;

