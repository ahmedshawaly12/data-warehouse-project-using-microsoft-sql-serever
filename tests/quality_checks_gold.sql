/*
============================================
Quality Checks
============================================
Script Purpose:
    This script performs quality checks to validate the integrity, consistency, 
    and accuracy of the Gold Layer. 


Usage Note:
    - Run these checks after data loafing into gold layer
    - Resolve any discrepancies found during the checks

*/



--===========================================
-- Checking gold.dim_customers
--===========================================


--- -- Check for Uniqueness of Customer Key in gold.dim_customers
SELECT customer_key , COUNT(*) as duplicate_count 
FROM gold.dim_customers
GROUP BY customer_key
HAVING COUNT(*) > 1;



--===========================================
-- Checking gold.dim_products
--===========================================


--- -- Check for Uniqueness of Product Key in gold.dim_products
SELECT product_key , COUNT(*) as duplicate_count 
FROM gold.dim_products
GROUP BY product_key
HAVING COUNT(*) > 1;



--===========================================
-- Checking gold.fact_sales
--===========================================

-- Foreign Key integrity (Dimensions)
SELECT * 
FROM gold.fact_sales f 
LEFT JOIN gold.dim_customers c 
ON f.customer_key = c.customer_key
LEFT JOIN gold.dim_products p 
ON f.product_key = p.product_key
WHERE c.customer_key is null or p.product_key IS NULL;



