USE master;
GO

-- drop and recreate the 'DataWarehouse' database
IF EXISTS(SELECT 1 FROM sys.databases WHERE name='DataWarehouse')
BEGIN
	ALTER DATABASE DataWarehouse SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
	DROP DATABASE DataWarehouse;
END;
GO

CREATE DATABASE DataWarehouse
GO

USE DataWarehouse;
GO

DROP SCHEMA IF EXISTS gold;
GO
CREATE SCHEMA gold;
GO
DROP SCHEMA IF EXISTS silver;
GO
CREATE SCHEMA silver;
GO
DROP SCHEMA IF EXISTS bronze;
GO
CREATE SCHEMA bronze;
GO
