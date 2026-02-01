/*
============================================
Create Gold Views
============================================
Script Purpose:
    this script creates views for the 'gold' layer and if it exist it will drop it.

    Each view performs transformations and combines data from the Silver layer 
    to produce a clean, enriched, and business-ready dataset.

    query the views directly for analysing and reporting.
    

*/



-- ==================================
-- Create Dimension Table: customers
-- ==================================


IF OBJECT_ID('gold.dim_customers', 'V') IS NOT NULL
    DROP VIEW gold.dim_customers;
GO 

CREATE VIEW gold.dim_customers AS
SELECT 
    ROW_NUMBER() OVER (ORDER BY cst_id) AS customer_key ,
    ci.cst_id AS customer_id, 
    ci.cst_key AS customer_number, 
    ci.cst_firstname AS first_name, 
    ci.cst_lastname As last_name,
    CASE WHEN ci.cst_gndr != 'n/a' THEN ci.cst_gndr
         ELSE COALESCE(ca.gen, 'n/a')
    END AS gender,  
    lo.cntry AS country,
    ci.cst_material_status AS material_status, 
    ca.bdate AS birthdate,
    ci.cst_create_date AS create_date
FROM silver.crm_cust_info ci
LEFT JOIN silver.erp_cust_az12 ca 
ON ci.cst_key = ca.cid
LEFT JOIN silver.erp_loc_a101 lo 
ON ci.cst_key = lo.cid;
GO





-- ==================================
-- Create Dimension Table: products
-- ==================================

IF OBJECT_ID('gold.dim_products', 'V') IS NOT NULL
    DROP VIEW gold.dim_products;
GO

CREATE VIEW gold.dim_products AS
SELECT 
    ROW_NUMBER() OVER (ORDER BY pd.prd_start_dt, pd.prd_key) AS product_key ,
    pd.prd_id AS product_id,
    pd.prd_key AS product_number, 
    pd.prd_nm AS product_name,
    pd.cat_id AS category_id,
    ct.cat AS category,
    ct.subcat AS subcategory,
    ct.maintenance AS maintenance,
    pd.prd_cost AS cost, 
    pd.prd_line AS product_line,
    pd.prd_start_dt AS start_date
FROM silver.crm_prd_info pd
LEFT JOIN silver.erp_px_cat_g1v2 ct 
ON pd.cat_id = ct.id
WHERE prd_end_dt IS NULL;  -- Filter out all historical data
GO



-- ==================================
-- Create Fact Table: sales
-- ==================================


IF OBJECT_ID('gold.fact_sales', 'V') IS NOT NULL
    DROP VIEW gold.fact_sales;
GO


CREATE VIEW gold.fact_sales AS
SELECT 
    sd.sls_ord_num AS order_number, 
    pd.product_key, 
    cu.customer_key, 
    sd.sls_order_dt As order_date, 
    sd.sls_ship_dt As shipping_date, 
    sd.sls_due_dt AS due_date, 
    sd.sls_sales AS sales_amount, 
    sd.sls_quantity AS quantity, 
    sd.sls_price AS price
FROM silver.crm_sales_details sd
LEFT JOIN gold.dim_customers cu 
ON sd.sls_cust_id = cu.customer_id
LEFT JOIN gold.dim_products pd
ON sd.sls_prd_key = pd.product_number;
GO






