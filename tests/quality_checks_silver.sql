/*
============================================
Quality Checks
============================================
Script Purpose:
    This script performs various quality checks for data consistency, acuracy,
    and standardization across the 'silver' schemas.


Usage Note:
    - Run these checks after data loafing into silver layer
    - Resolve any discrepancies found during the checks

*/



--===========================================
-- Checking silver.crm_prd_info
--===========================================

-- Check for Nulls or Duplicates in primary key
-- Expectation: No Results


SELECT cst_id, COUNT(*)
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 or cst_id IS NULL;


-- Check for unwanted spaces
-- Expectation: No Results


SELECT cst_firstname FROM silver.crm_cust_info
WHERE cst_firstname != TRIM(cst_firstname);


-- Data Standardization & Consistency in low cardinality features
-- cst_material_status, cst_gndr, 
SELECT DISTINCT cst_gndr FROM silver.crm_cust_info;

SELECT DISTINCT cst_material_status FROM silver.crm_cust_info;




--===========================================
-- Checking silver.crm_prd_info
--===========================================

-- Check for duplicates or nulls in primary key
-- Expectation: no result
SELECT prd_id , COUNT(*) 
FROM silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*)> 1  OR prd_id IS NULL;


-- Check for unwanted spaces
-- Expectation: No Result

SELECT * 
FROM silver.crm_prd_info
WHERE prd_line !=  TRIM(prd_line);


-- Check for Nulls or Negative Numbers
-- Expectation: No Results

SELECT prd_cost
FROM silver.crm_prd_info
WHERE prd_cost < 0 OR prd_cost IS NULL;

-- Data Standardization & Consistency
SELECT DISTINCT prd_line FROM silver.crm_prd_info;



-- Check for invalid date orders
SELECT *
FROM silver.crm_prd_info
WHERE prd_end_dt < prd_start_dt;




--===========================================
-- Checking silver.crm_sales_details
--===========================================

-- check for unwanted spaces
SELECT * 
FROM silver.crm_sales_details
WHERE sls_ord_num != TRIM(sls_ord_num);


-- Check if there is any foreign key that does not  exist in the primary key
SELECT * 
FROM silver.crm_sales_details
WHERE sls_cust_id NOT IN (
    SELECT DISTINCT cst_id FROM silver.crm_cust_info
);


SELECT * 
FROM silver.crm_sales_details
WHERE sls_prd_key NOT IN (
    SELECT DISTINCT prd_key FROM silver.crm_prd_info
);

-- Check for invalid dates
SELECT sls_order_dt 
FROM silver.crm_sales_details
WHERE 
    sls_order_dt <= 0 OR 
    LEN(sls_order_dt) != 8 OR 
    sls_order_dt > 20500101 OR 
    sls_order_dt < 19000101;



SELECT sls_ship_dt 
FROM bronze.crm_sales_details
WHERE 
    sls_ship_dt <= 0 OR 
    LEN(sls_ship_dt) != 8 OR 
    sls_ship_dt > 20500101 OR 
    sls_ship_dt < 19000101;


SELECT sls_due_dt 
FROM bronze.crm_sales_details
WHERE 
    sls_due_dt <= 0 OR 
    LEN(sls_due_dt) != 8 OR 
    sls_due_dt > 20500101 OR 
    sls_due_dt < 19000101;



-- Order Date Must Always be earlier than the shipping date or due date
-- so it does not make scence if we deliver an item if we do not order it
SELECT *
FROM silver.crm_sales_details
WHERE sls_order_dt > sls_ship_dt OR sls_order_dt > sls_due_dt;


-- Check Data Consistency: Between Sales, Quantity, and Price
-- >> Sales = Quantity * Price
-- >> Values must not be NULL, Zero or Negative

SELECT distinct
 sls_sales ,
 sls_quantity ,
 sls_price
FROM silver.crm_sales_details
WHERE sls_sales != sls_quantity * sls_price 
OR sls_sales IS NULL Or sls_price  IS NULL OR sls_quantity IS NULL 
OR sls_sales <= 0 Or sls_price  <= 0 OR sls_quantity <=0
ORDER BY sls_sales , sls_quantity , sls_price;





--===========================================
-- Checking silver.erp_cust_az12
--===========================================


-- Check for unmatching data between crm_cust_info and erp_cus_az12 

SELECT 
    *
FROM silver.erp_cust_az12
WHERE cid   NOT IN (SELECT cst_key FROM silver.crm_cust_info);


-- Identify Out-of-Range Dates
SELECT bdate
FROM silver.erp_cust_az12
WHERE bdate < '1924-01-01' OR bdate > GETDATE();

-- Data Standardization & Consistency

SELECT DISTINCT  gen FROM silver.erp_cust_az12;


SELECT * FROM silver.erp_cust_az12;



--===========================================
-- Checking silver.erp_loc_a101
--===========================================

-- Check for unmatching data between crm_cust_info and erp_cus_az12 based on common keys 

SELECT 
     cid , 
     cntry 
FROM silver.erp_loc_a101
WHERE cid  NOT in (
SELECT cst_key FROM silver.crm_cust_info)


-- Data Standardization & Consistency
SELECT DISTINCT
cntry
FROM silver.erp_loc_a101
ORDER BY cntry;

SELECT * FROM silver.erp_loc_a101;





