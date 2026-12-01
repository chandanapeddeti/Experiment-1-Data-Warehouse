-- Alternative Snowflake Schema example.
CREATE SCHEMA IF NOT EXISTS snowflake_dw;

DROP TABLE IF EXISTS snowflake_dw.fact_sales CASCADE;
DROP TABLE IF EXISTS snowflake_dw.dim_product CASCADE;
DROP TABLE IF EXISTS snowflake_dw.dim_category CASCADE;
DROP TABLE IF EXISTS snowflake_dw.dim_store CASCADE;
DROP TABLE IF EXISTS snowflake_dw.dim_region CASCADE;

CREATE TABLE snowflake_dw.dim_category (
    category_key BIGSERIAL PRIMARY KEY,
    category_name VARCHAR(60) UNIQUE NOT NULL
);

CREATE TABLE snowflake_dw.dim_product (
    product_key BIGSERIAL PRIMARY KEY,
    product_id VARCHAR(20) UNIQUE NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    brand VARCHAR(60) NOT NULL,
    category_key BIGINT NOT NULL REFERENCES snowflake_dw.dim_category(category_key)
);

CREATE TABLE snowflake_dw.dim_region (
    region_key BIGSERIAL PRIMARY KEY,
    region_name VARCHAR(60) UNIQUE NOT NULL
);

CREATE TABLE snowflake_dw.dim_store (
    store_key BIGSERIAL PRIMARY KEY,
    store_id VARCHAR(20) UNIQUE NOT NULL,
    store_name VARCHAR(100) NOT NULL,
    city VARCHAR(80) NOT NULL,
    region_key BIGINT NOT NULL REFERENCES snowflake_dw.dim_region(region_key)
);

CREATE TABLE snowflake_dw.fact_sales (
    transaction_id VARCHAR(20) PRIMARY KEY,
    sale_date DATE NOT NULL,
    product_key BIGINT NOT NULL REFERENCES snowflake_dw.dim_product(product_key),
    store_key BIGINT NOT NULL REFERENCES snowflake_dw.dim_store(store_key),
    customer_id VARCHAR(20) NOT NULL,
    quantity INTEGER NOT NULL,
    sales_amount NUMERIC(12,2) NOT NULL
);

-- Populate normalized snowflake dimensions from staging.
INSERT INTO snowflake_dw.dim_category(category_name)
SELECT DISTINCT category FROM staging.stg_sales
ON CONFLICT (category_name) DO NOTHING;

INSERT INTO snowflake_dw.dim_product(product_id, product_name, brand, category_key)
SELECT DISTINCT s.product_id, s.product_name, s.brand, c.category_key
FROM staging.stg_sales s
JOIN snowflake_dw.dim_category c ON c.category_name = s.category
ON CONFLICT (product_id) DO NOTHING;

INSERT INTO snowflake_dw.dim_region(region_name)
SELECT DISTINCT region FROM staging.stg_sales
ON CONFLICT (region_name) DO NOTHING;

INSERT INTO snowflake_dw.dim_store(store_id, store_name, city, region_key)
SELECT DISTINCT s.store_id, s.store_name, s.store_city, r.region_key
FROM staging.stg_sales s
JOIN snowflake_dw.dim_region r ON r.region_name = s.region
ON CONFLICT (store_id) DO NOTHING;

INSERT INTO snowflake_dw.fact_sales
SELECT s.transaction_id, s.sale_date, p.product_key, st.store_key,
       s.customer_id, s.quantity,
       (s.quantity * s.unit_price) - s.discount_amount
FROM staging.stg_sales s
JOIN snowflake_dw.dim_product p ON p.product_id = s.product_id
JOIN snowflake_dw.dim_store st ON st.store_id = s.store_id
ON CONFLICT (transaction_id) DO NOTHING;
