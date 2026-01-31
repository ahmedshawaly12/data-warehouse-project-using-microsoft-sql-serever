/*
==========================================================
Stored Procedure: Load Silver Layer (Bronze -> Silver)
========================================================
Script purpose:
    This Stored Procedure performs the ETL (Extract, Transform, Load) process to populate
    the  'Silver' schema tables from Bronze tables 
  
    It performs the following actions:
     - Truncate the silver tables berfore loading the data.
     - Transforming and cleanising the data from the Bronze tables and insert it into the silver tables.

Parameter:
    None

  This stored Procedure doesn't accept any parameter or return any values.

Usage Example:
    EXEC silver.load_silver;

===================================================================
*/




CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN
     DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME; 
     BEGIN TRY

          SET @batch_start_time = GETDATE();
          PRINT '=========================================================';
          PRINT 'Loading Silver Layer';
          PRINT '=========================================================';


          PRINT ' ';
          PRINT '---------------------------------------------------------';
          PRINT 'Loading CRM Tables';
          PRINT '---------------------------------------------------------';
       
          ---============================================================================
          --- insert into silver.crm_cust_info
          ---============================================================================

          SET @start_time = GETDATE();
          PRINT '>> Truncating Table: silver.crm_cust_info';
          TRUNCATE TABLE silver.crm_cust_info;

          PRINT '>> Inserting Data Into: silver.crm_cust_info';
          INSERT INTO silver.crm_cust_info (
          cst_id,
          cst_key,
          cst_firstname,
          cst_lastname,
          cst_material_status,
          cst_gndr,
          cst_create_date
          )
          SELECT 
          cst_id,
          cst_key, 
          TRIM(cst_fistname) AS cst_fistname, 
          TRIM(cst_lastname) AS cst_lastname, 

          CASE WHEN UPPER(TRIM(cst_material_status)) = 'S' THEN 'Single'
               WHEN UPPER(TRIM(cst_material_status)) = 'M' THEN 'Married'
               ELSE 'n/a'
          END cst_material_status,   -- Normalize material status values to readable format

          CASE WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female' 
               WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
               ELSE 'n/a'
          END cst_gndr,  -- Normalize gender values to readable format
          cst_create_date
          FROM (
          SELECT *, ROW_NUMBER() OVER ( partition by cst_id order by cst_create_date desc) as flag_last
          FROM bronze.crm_cust_info
          WHERE cst_id IS NOT NULL
          )t
          WHERE flag_last = 1 ;   -- select the most recent record by customer

          SET @end_time = GETDATE();
          PRINT '>> Load duration : '+  CAST( DATEDIFF(second, @start_time , @end_time) AS VARCHAR ) + ' seconds';
          PRINT '>> ------------------------';




          ---============================================================================
          --- insert into silver.crm_prd_info
          ---============================================================================


          SET @start_time = GETDATE();
          PRINT '>> Truncating Table: silver.crm_prd_info';
          TRUNCATE TABLE silver.crm_prd_info;

          PRINT '>> Inserting Data Into: silver.crm_prd_info';
          INSERT INTO silver.crm_prd_info (
          prd_id,
          cat_id,
          prd_key,
          prd_nm,
          prd_cost,
          prd_line,
          prd_start_dt,
          prd_end_dt
          )
          SELECT
          prd_id, 
          REPLACE(SUBSTRING(prd_key, 1, 5),'-', '_') AS cat_id , -- Extract Category ID
          SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key,        -- Extract Product Key
          prd_nm, 
          ISNULL(prd_cost, 0) AS prd_cost, 
          CASE UPPER(TRIM(prd_line)) 
               WHEN  'M' THEN 'Mountain'
               WHEN  'R' THEN 'Road'
               WHEN  'S' THEN 'Other Sales'
               WHEN  'T' THEN 'Touring'
               ELSE 'n/a'
          END AS prd_line,  -- Map product line codes to descriptive values
          CAST(prd_start_dt AS DATE) AS prd_start_dt, 
          CAST(
          LEAD(prd_start_dt) OVER (partition by prd_key order by prd_start_dt)-1 
          AS DATE
          ) AS prd_end_dt -- Calculate end date as one day before the nest start date
          FROM bronze.crm_prd_info;

          SET @end_time = GETDATE();
          PRINT '>> Load duration : '+  CAST( DATEDIFF(second, @start_time , @end_time) AS VARCHAR ) + ' seconds';
          PRINT '>> ------------------------';




          ---============================================================================
          --- insert into silver.crm_sales_details
          ---============================================================================


          
          SET @start_time = GETDATE();
          PRINT '>> Truncating Table: silver.crm_sales_details';
          TRUNCATE TABLE silver.crm_sales_details;

          PRINT '>> Inserting Data Into: silver.crm_sales_details';
          INSERT INTO silver.crm_sales_details (
          sls_ord_num,
          sls_prd_key,
          sls_cust_id,
          sls_order_dt,
          sls_ship_dt,
          sls_due_dt, 
          sls_sales,
          sls_quantity,
          sls_price
          )
          SELECT 
          sls_ord_num,
          sls_prd_key, 
          sls_cust_id, 
               
          CASE WHEN sls_order_dt <= 0 OR LEN(sls_order_dt) != 8  THEN NULL
               ELSE CAST(CAST( sls_order_dt AS varchar) AS DATE)
          END AS sls_order_dt,
               
          CASE WHEN sls_ship_dt <= 0 OR LEN(sls_ship_dt) != 8  THEN NULL
               ELSE CAST(CAST( sls_ship_dt AS varchar) AS DATE)
          END AS sls_ship_dt,

          CASE WHEN sls_due_dt <= 0 OR LEN(sls_due_dt) != 8  THEN NULL
               ELSE CAST(CAST( sls_due_dt AS varchar) AS DATE)
          END AS sls_due_dt,

          CASE WHEN sls_sales <= 0 OR sls_sales IS NULL OR sls_sales != sls_quantity * ABS(sls_price)
                    THEN sls_quantity * ABS(sls_price)
               ELSE sls_sales 
          END AS sls_sales  ,  -- Recalculate sales if original value is missing or incorrect
          
          sls_quantity, 
          
          CASE WHEN sls_price <=0 OR sls_price IS NULL 
                    THEN sls_sales / NULLIF(sls_quantity, 0)
               ELSE sls_price
          END AS  sls_price  -- Derive price if original value is  invalid
          FROM bronze.crm_sales_details;

          SET @end_time = GETDATE();
          PRINT '>> Load duration : '+  CAST( DATEDIFF(second, @start_time , @end_time) AS VARCHAR ) + ' seconds';
          PRINT '>> ------------------------';


          PRINT ' ';
          PRINT '---------------------------------------------------------';
          PRINT 'Loading ERP Tables';
          PRINT '---------------------------------------------------------';
                 
          ---============================================================================
          --- insert into silver.erp_cust_az12
          ---============================================================================


          SET @start_time = GETDATE();
          PRINT '>> Truncating Table: silver.erp_cust_az12';
          TRUNCATE TABLE silver.erp_cust_az12;

          PRINT '>> Inserting Data Into: silver.erp_cust_az12';
          INSERT INTO silver.erp_cust_az12 (cid, bdate, gen)
          SELECT 
               CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid))
               ELSE cid
               END cid , -- Remove 'NAS' prefix if present
               
               CASE WHEN bdate > GETDATE() THEN NULL
                    ELSE bdate
               END AS bdate,  -- set future birthdates to Null
               
               CASE WHEN gen LIKE 'M%' THEN 'Male'
               WHEN gen LIKE 'F%' THEN 'Female'
               ELSE 'n/a'
               END As gen   -- Normalize Gender Values and handle unknown cases
          FROM bronze.erp_cust_az12;

          SET @end_time = GETDATE();
          PRINT '>> Load duration : '+  CAST( DATEDIFF(second, @start_time , @end_time) AS VARCHAR ) + ' seconds';
          PRINT '>> ------------------------';



          ---============================================================================
          --- insert into silver.erp_loc_a101
          ---============================================================================


          SET @start_time = GETDATE();
          PRINT '>> Truncating Table: silver.erp_loc_a101';
          TRUNCATE TABLE silver.erp_loc_a101;

          PRINT '>> Inserting Data Into: silver.erp_loc_a101';
          INSERT INTO silver.erp_loc_a101 (cid, cntry)
          SELECT 
               REPLACE(cid, '-', '') AS cid, 
               CASE WHEN REPLACE( TRIM(cntry), CHAR(13), '') = 'DE' THEN 'Germany'
               WHEN REPLACE(TRIM(cntry), CHAR(13), '') IN ('US', 'USA') THEN 'United States'
               WHEN REPLACE(TRIM(cntry), CHAR(13), '') = '' OR REPLACE(TRIM(cntry), CHAR(13), '') IS NULL THEN 'n/a'
               ELSE REPLACE(TRIM(cntry), CHAR(13), '')
          END AS cntry  -- Normalize and Handling missing or blank country codes
          FROM bronze.erp_loc_a101;

          SET @end_time = GETDATE();
          PRINT '>> Load duration : '+  CAST( DATEDIFF(second, @start_time , @end_time) AS VARCHAR ) + ' seconds';
          PRINT '>> ------------------------';



          ---============================================================================
          --- insert into silver.erp_loc_a101
          ---============================================================================

          SET @start_time = GETDATE();
          PRINT '>> Truncating Table: silver.erp_px_cat_g1v2';
          TRUNCATE TABLE silver.erp_px_cat_g1v2;

          PRINT '>> Inserting Data Into: silver.erp_px_cat_g1v2';

          INSERT INTO silver.erp_px_cat_g1v2 (id, cat, subcat, maintenance)
          SELECT 
          id, 
          cat, 
          subcat, 
          REPLACE(maintenance, CHAR(13), '') AS maintenance
          FROM bronze.erp_px_cat_g1v2;

          SET @end_time = GETDATE();
          PRINT '>> Load duration : '+  CAST( DATEDIFF(second, @start_time , @end_time) AS VARCHAR ) + ' seconds';
          PRINT '>> ------------------------';


          SET @batch_end_time = GETDATE();
          PRINT '============================================================';
          PRINT 'Loading Silver Layer is completed';
          PRINT '  - Total Load Duration : '+  CAST( DATEDIFF(second, @batch_start_time , @batch_end_time) AS VARCHAR ) + ' seconds';
          PRINT '============================================================';

     END TRY

     BEGIN CATCH

          PRINT '============================================================';
          PRINT 'ERROR OCCURED DURING LOADING SILVER LAYER';
          PRINT 'ERROR MESSAGE ' + ERROR_MESSAGE() ;
          PRINT '============================================================';



     END CATCH

END;


