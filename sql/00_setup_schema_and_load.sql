-- =====================================================================
-- 00_setup_schema_and_load.sql
-- Creates the database and the 4 Olist tables used in this project,
-- then loads the CSVs from the Kaggle dataset (see data/README.md).
-- Tested for MySQL 8.0. Run once before the analysis scripts.
-- =====================================================================

CREATE DATABASE IF NOT EXISTS supply_chain_db;
USE supply_chain_db;

-- ---------- Tables ----------
CREATE TABLE IF NOT EXISTS olist_customers_dataset (
    customer_id               VARCHAR(32) PRIMARY KEY,
    customer_unique_id        VARCHAR(32),
    customer_zip_code_prefix  VARCHAR(5),
    customer_city             VARCHAR(64),
    customer_state            CHAR(2)
);

CREATE TABLE IF NOT EXISTS olist_orders_dataset (
    order_id                        VARCHAR(32) PRIMARY KEY,
    customer_id                     VARCHAR(32),
    order_status                    VARCHAR(16),
    order_purchase_timestamp        DATETIME,
    order_approved_at               DATETIME NULL,
    order_delivered_carrier_date    DATETIME NULL,
    order_delivered_customer_date   DATETIME NULL,
    order_estimated_delivery_date   DATETIME
);

CREATE TABLE IF NOT EXISTS olist_products_dataset (
    product_id                  VARCHAR(32) PRIMARY KEY,
    product_category_name       VARCHAR(64) NULL,
    product_name_lenght         INT NULL,
    product_description_lenght  INT NULL,
    product_photos_qty          INT NULL,
    product_weight_g            INT NULL,
    product_length_cm           INT NULL,
    product_height_cm           INT NULL,
    product_width_cm            INT NULL
);

CREATE TABLE IF NOT EXISTS olist_order_items_dataset (
    order_id             VARCHAR(32),
    order_item_id        INT,
    product_id           VARCHAR(32),
    seller_id            VARCHAR(32),
    shipping_limit_date  DATETIME,
    price                DECIMAL(10,2),
    freight_value        DECIMAL(10,2),
    PRIMARY KEY (order_id, order_item_id)
);

-- ---------- Load data ----------
-- Requires: SET GLOBAL local_infile = 1;  (and the client started with --local-infile=1)
-- Change the paths below to where you saved the CSVs.
-- Alternative: MySQL Workbench > right-click table > Table Data Import Wizard.

LOAD DATA LOCAL INFILE 'data/olist_customers_dataset.csv'
INTO TABLE olist_customers_dataset
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'data/olist_orders_dataset.csv'
INTO TABLE olist_orders_dataset
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES
(order_id, customer_id, order_status, order_purchase_timestamp,
 @approved, @carrier, @delivered, order_estimated_delivery_date)
SET order_approved_at             = NULLIF(@approved, ''),
    order_delivered_carrier_date  = NULLIF(@carrier, ''),
    order_delivered_customer_date = NULLIF(@delivered, '');

LOAD DATA LOCAL INFILE 'data/olist_products_dataset.csv'
INTO TABLE olist_products_dataset
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES
(product_id, @cat, @nl, @dl, @ph, @w, @l, @h, @wd)
SET product_category_name      = NULLIF(@cat, ''),
    product_name_lenght        = NULLIF(@nl, ''),
    product_description_lenght = NULLIF(@dl, ''),
    product_photos_qty         = NULLIF(@ph, ''),
    product_weight_g           = NULLIF(@w, ''),
    product_length_cm          = NULLIF(@l, ''),
    product_height_cm          = NULLIF(@h, ''),
    product_width_cm           = NULLIF(TRIM(TRAILING '\r' FROM @wd), '');

LOAD DATA LOCAL INFILE 'data/olist_order_items_dataset.csv'
INTO TABLE olist_order_items_dataset
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;

-- ---------- Sanity check (expected row counts) ----------
-- orders 99,441 | order_items 112,650 | customers 99,441 | products 32,951
SELECT 'orders' AS tbl, COUNT(*) AS n FROM olist_orders_dataset
UNION ALL SELECT 'order_items', COUNT(*) FROM olist_order_items_dataset
UNION ALL SELECT 'customers',   COUNT(*) FROM olist_customers_dataset
UNION ALL SELECT 'products',    COUNT(*) FROM olist_products_dataset;
