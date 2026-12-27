CREATE OR ALTER PROCEDURE bronze.load_bronze AS

BEGIN 
DECLARE @start_time DATETIME, @end_time DATETIME,@main_st DATETIME,@main_et DATETIME;
BEGIN TRY
SET @main_st= GETDATE();
PRINT '===================================================================';
PRINT 'loading Bronze layer';
PRINT '===================================================================';

PRINT '-------------------------------------------------------------------';
PRINT 'Loading CRM Tables';
PRINT '-------------------------------------------------------------------';

SET @start_time=GETDATE();
PRINT'>>Truncating Table:  crm_cust_info'
TRUNCATE TABLE  bronze.crm_cust_info;

PRINT '>>Inserting data into : crm_cust_info'

BULK INSERT bronze.crm_cust_info
FROM 'C:\Users\Hardik\Downloads\cust_info.csv'
WITH (
	FIRST_ROW=2,
	FIELDTERMINATOR=',',
	ROWTERMINATOR='\n',
	TABLOCK
);
SET @end_time=GETDATE();
PRINT'>>lOAD Duration: '+CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+'seconds';
PRINT '-------------------------------------------------------------------';

SET @start_time=GETDATE();

PRINT'>>Truncating Table:  bronze.crm_prd_info'
TRUNCATE TABLE  bronze.crm_prd_info;

PRINT '>>Inserting data into : bronze.crm_prd_info'

BULK INSERT bronze.crm_prd_info
FROM 'C:\Users\Hardik\Downloads\prd_info.csv'
WITH (
	FIRST_ROW=2,
	FIELDTERMINATOR=',',
	ROWTERMINATOR='\n',
	TABLOCK
);
SET @end_time=GETDATE();
PRINT'>>lOAD Duration: '+CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+'seconds';
PRINT '-------------------------------------------------------------------';

SET @start_time=GETDATE();

PRINT'>>Truncating Table: bronze.crm_sales_details'
TRUNCATE TABLE bronze.crm_sales_details;


PRINT '>>Inserting data into :bronze.crm_sales_details'

BULK INSERT bronze.crm_sales_details
FROM 'C:\Users\Hardik\Downloads\sales_details.csv'
WITH (
	FIRST_ROW=2,
	FIELDTERMINATOR=',',
	ROWTERMINATOR='\n',
	TABLOCK
);
SET @end_time=GETDATE();
PRINT'>>lOAD Duration: '+CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+'seconds';
PRINT '-------------------------------------------------------------------';


PRINT '-------------------------------------------------------------------';
PRINT 'Loading ERP TABLES';
PRINT '-------------------------------------------------------------------';

SET @start_time=GETDATE();

PRINT'>>Truncating Table: bronze.erp_cust_az12'
TRUNCATE TABLE bronze.crm_prd_info;

PRINT '>>Inserting data into :bronze.erp_cust_az12'
BULK INSERT bronze.erp_cust_az12
FROM 'C:\Users\Hardik\Downloads\CUST_AZ12.csv'
WITH (
	FIRST_ROW=2,
	FIELDTERMINATOR=',',
	ROWTERMINATOR='\n',
	TABLOCK
);
SET @end_time=GETDATE();
PRINT'>>lOAD Duration: '+CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+'seconds';
PRINT '-------------------------------------------------------------------';

SET @start_time=GETDATE();

PRINT'>>Truncating Table: bronze.err_loc_a101'
TRUNCATE TABLE bronze.err_loc_a101;

PRINT '>>Inserting data into :bronze.err_loc_a101'

BULK INSERT bronze.err_loc_a101
FROM 'C:\Users\Hardik\Downloads\LOC_A101.csv'
WITH (
	FIRST_ROW=2,
	FIELDTERMINATOR=',',
	ROWTERMINATOR='\n',
	TABLOCK
);
SET @end_time=GETDATE();
PRINT'>>lOAD Duration: '+CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+'seconds';
PRINT '-------------------------------------------------------------------';

SET @start_time=GETDATE();

PRINT'>>Truncating Table: bronze.erp_px_cat_g1v2'
TRUNCATE TABLE bronze.erp_px_cat_g1v2;

PRINT '>>Inserting data into :bronze.erp_px_cat_g1v2'

BULK INSERT bronze.erp_px_cat_g1v2
FROM 'C:\Users\Hardik\Downloads\PX_CAT_G1V2.csv'
WITH (
	FIRST_ROW=2,
	FIELDTERMINATOR=',',
	ROWTERMINATOR='\n',
	TABLOCK
);
SET @end_time=GETDATE();
PRINT'>>lOAD Duration: '+CAST(DATEDIFF(second,@start_time,@end_time) AS NVARCHAR)+'seconds';
PRINT '-------------------------------------------------------------------';

END TRY
BEGIN CATCH
PRINT '=================================================================='
PRINT 'ERROR OCCURED DURING LOADING BRONZE LAYER'
PRINT 'ERROR MESSAGE'+ ERROR_MESSAGE();
PRINT 'Error Message'+ CAST(ERROR_NUMBER() AS NVARCHAR);
PRINT 'ERROR message'+ CAST(ERROR_NUMBER() AS NVARCHAR);
PRINT '=================================================================='
END CATCH

SET @main_et= GETDATE();
PRINT '===================================================================================='
PRINT'>> Bronze layer lOAD Duration: '+CAST(DATEDIFF(second,@main_st,@main_et) AS NVARCHAR)+'seconds';
PRINT '===================================================================================='
END
