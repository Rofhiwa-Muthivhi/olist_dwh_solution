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


### Child Package Execution and Configuration

I use SSIS Execute Package Tasks to connect the Master Package to its child packages. Since all packages belong to the same SSIS project, I use Project References under the Project Deployment Model to execute them.

I also configured parameter bindings to pass the required information from the Master Package to the child packages.

**Batch ID (p_batch_id)**

The Master Package generates a unique batch ID when an ETL execution begins. This value is passed to the child packages through their package parameters.

This ensures that the loading activities across Bronze, Silver, and Gold can be associated with the same ETL batch, making the entire process easier to trace and monitor.

**Project Parameter (p_sourcefilepath)**

I use the project parameter p_sourcefilepath to store the directory containing the source CSV files. The Flat File Connection Managers reference this parameter instead of using hard-coded file paths.

This is particularly useful when someone downloads the repository and wants to run the project on another computer. They only need to update the project parameter to point to their local dataset directory rather than changing the file path in every connection.

**Project Connection Managers**

I use Project Connection Managers to centralize database connectivity across the SSIS packages. This avoids maintaining separate database connection configurations in every package.

When setting up the project on another computer, the developer can update the connection settings to point to their own SQL Server instance and the olist_dwh database.

Together, these configurations make the solution easier to configure, reuse, maintain, and execute across different environments.

### Layer Implementation

With the Master Package responsible for orchestration and configuration, the following sections explain how each layer is implemented, including its loading approach, transformations, logging, and validation.