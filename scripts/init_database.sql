/*
=================================
Create Database & Schemas
=================================
Script Purpose: 

    this script creates a new database "DataWarehouse" after checking if it's already exists
    or not so if it exist it will drop it so be carefull with the database if it exist with 
    the same name.
    
    after that we create three schemas ( bronze, silver, gold ).

*/

USE master;
GO

-- Drop and recreate the 'DataWarehouse' database

IF EXISTS(SELECT 1 FROM sys.databases WHERE name='DataWarehouse')
BEGIN
    ALTER DATABASE DataWarehouse SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE DataWarehouse;
END;
GO


CREATE DATABASE DataWarehouse;
GO

USE DataWarehouse;
GO

-- Create Schemas
CREATE SCHEMA bronze;
GO

CREATE SCHEMA silver;
GO

CREATE SCHEMA gold;
GO

