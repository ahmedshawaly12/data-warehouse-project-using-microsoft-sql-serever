#  Enterprise Sales Data Warehouse (Medallion Architecture)

An end-to-end **Enterprise Data Warehouse (EDW)** project built on **Microsoft SQL Server**, implementing the **Medallion Architecture (Bronze → Silver → Gold)** to integrate **CRM and ERP** data sources and deliver **business-ready analytical datasets**.

This project demonstrates real-world **data engineering practices** including raw data ingestion, cleansing, transformation, dimensional modeling, and analytics-ready views.

---

## 🏗️ Architecture Overview

The data warehouse follows a layered **Medallion Architecture**:

- **Bronze** – Raw data ingestion from CSV files  
- **Silver** – Cleaned, standardized, and validated data  
- **Gold** – Business-ready dimensions and fact views  

![ETL Architecture](docs/ETL.drawio.png)

---

##  Data Flow

The pipeline processes data in a controlled and repeatable flow:

**Source Systems → Bronze → Silver → Gold → BI / Analytics**

![Data Flow](docs/DataFlow2.drawio.png)

---

##  Data Integration Model

Customer, Product, and Sales data are integrated across **CRM** and **ERP** systems to create a unified analytical view.

![Data Integration](docs/Data%20Integration%20-%20business%20obj.drawio.png)

---

## ⭐ Sales Data Mart (Star Schema)

The Gold layer exposes a **Sales Data Mart** optimized for reporting and BI tools.

- **Fact Table:** `fact_sales`
- **Dimensions:** `dim_customers`, `dim_products`

![Sales Data Mart](docs/Data%20Mart.drawio.png)

