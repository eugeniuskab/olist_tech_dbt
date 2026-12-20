-- Active: 1796312444754@@127.0.0.1@5432@olist_tech_dbt@public
CREATE SCHEMA IF NOT EXISTS dbt_bronze;

-- 1. Customers
DROP TABLE IF EXISTS dbt_bronze.customers CASCADE;
CREATE TABLE dbt_bronze.customers (
    customer_id VARCHAR(50),
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix VARCHAR(10),
    customer_city VARCHAR(100),
    customer_state VARCHAR(5)
);

-- 2. Sellers
DROP TABLE IF EXISTS dbt_bronze.sellers CASCADE;
CREATE TABLE dbt_bronze.sellers (
    seller_id VARCHAR(50),
    seller_zip_code_prefix VARCHAR(10),
    seller_city VARCHAR(100),
    seller_state VARCHAR(5)
);

-- 3. Category Translation
DROP TABLE IF EXISTS dbt_bronze.category_translation CASCADE;
CREATE TABLE dbt_bronze.category_translation (
    product_category_name VARCHAR(100),
    product_category_name_english VARCHAR(100)
);

-- 4. Products
DROP TABLE IF EXISTS dbt_bronze.products CASCADE;
CREATE TABLE dbt_bronze.products (
    product_id VARCHAR(50),
    product_category_name VARCHAR(100),
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT
);

-- 5. Orders
DROP TABLE IF EXISTS dbt_bronze.orders CASCADE;
CREATE TABLE dbt_bronze.orders (
    order_id VARCHAR(50),
    customer_id VARCHAR(50),
    order_status VARCHAR(30),
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);

-- 6. Order Items
DROP TABLE IF EXISTS dbt_bronze.order_items CASCADE;
CREATE TABLE dbt_bronze.order_items (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date TIMESTAMP,
    price NUMERIC(10, 2),
    freight_value NUMERIC(10, 2)
);

-- 7. Order Payments
DROP TABLE IF EXISTS dbt_bronze.order_payments CASCADE;
CREATE TABLE dbt_bronze.order_payments (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(30),
    payment_installments INT,
    payment_value NUMERIC(10, 2)
);

-- Импорт данных из CSV (запускать из папки ingestion/ или указать полный путь)
\COPY dbt_bronze.customers FROM 'data/customers.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');
\COPY dbt_bronze.sellers FROM 'data/sellers.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');
\COPY dbt_bronze.category_translation FROM 'data/category_translation.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');
\COPY dbt_bronze.products FROM 'data/products.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');
\COPY dbt_bronze.orders FROM 'data/orders.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');
\COPY dbt_bronze.order_items FROM 'data/order_items.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');
\COPY dbt_bronze.order_payments FROM 'data/order_payments.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ',');