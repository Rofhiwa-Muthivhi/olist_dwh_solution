## Master SSIS Package – Orchestration

The Master SSIS Package (00_master.dtsx) is the main entry point of my ETL solution. Its purpose is to prepare the database environment and coordinate the execution of the Bronze, Silver, and Gold packages in the correct order.

The package performs the following tasks:

1. Creates the olist_dwh database and the required schemas (bronze, silver, gold, and etl).
2. Creates the batch and load logging structures.
3. Initializes the ETL batch and generates a unique batch ID.
4. Executes the Bronze package to load the nine CSV datasets.
5. Executes the Silver package to clean, validate, and standardize the data.
6. Executes the Gold dimension and fact packages to populate the analytical model.

I designed the Master Package to centralize execution, maintain the correct loading sequence, and provide batch-level and table-level tracking through the ETL logging structures.

This makes the pipeline easier to execute, monitor, maintain, and troubleshoot.