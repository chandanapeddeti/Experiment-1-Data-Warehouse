-- Fact Constellation (Galaxy) Schema: sales and returns share dimensions.
CREATE SCHEMA IF NOT EXISTS galaxy;

DROP TABLE IF EXISTS galaxy.fact_returns CASCADE;
DROP TABLE IF EXISTS galaxy.fact_sales CASCADE;
DROP TABLE IF EXISTS galaxy.dim_date CASCADE;
DROP TABLE IF EXISTS galaxy.dim_customer CASCADE;
DROP TABLE IF EXISTS galaxy.dim_product CASCADE;
DROP TABLE IF EXISTS galaxy.dim_store CASCADE;

CREATE TABLE galaxy.dim_date (
    date_key INTEGER PRIMARY KEY,
    full_date DATE UNIQUE NOT NULL,
    month_number SMALLINT NOT NULL,
    quarter_number SMALLINT NOT NULL,
    year_number SMALLINT NOT NULL
);
CREATE TABLE galaxy.dim_customer (
    customer_key BIGSERIAL PRIMARY KEY,
    customer_id VARCHAR(20) UNIQUE NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(80) NOT NULL,
    segment VARCHAR(40) NOT NULL
);
CREATE TABLE galaxy.dim_product (
    product_key BIGSERIAL PRIMARY KEY,
    product_id VARCHAR(20) UNIQUE NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(60) NOT NULL
);
CREATE TABLE galaxy.dim_store (
    store_key BIGSERIAL PRIMARY KEY,
    store_id VARCHAR(20) UNIQUE NOT NULL,
    store_name VARCHAR(100) NOT NULL,
    city VARCHAR(80) NOT NULL,
    region VARCHAR(60) NOT NULL
);

CREATE TABLE galaxy.fact_sales (
    sales_fact_key BIGSERIAL PRIMARY KEY,
    transaction_id VARCHAR(20) UNIQUE NOT NULL,
    date_key INTEGER REFERENCES galaxy.dim_date(date_key),
    customer_key BIGINT REFERENCES galaxy.dim_customer(customer_key),
    product_key BIGINT REFERENCES galaxy.dim_product(product_key),
    store_key BIGINT REFERENCES galaxy.dim_store(store_key),
    quantity INTEGER NOT NULL,
    sales_amount NUMERIC(12,2) NOT NULL
);

CREATE TABLE galaxy.fact_returns (
    return_fact_key BIGSERIAL PRIMARY KEY,
    return_id VARCHAR(20) UNIQUE NOT NULL,
    date_key INTEGER REFERENCES galaxy.dim_date(date_key),
    customer_key BIGINT REFERENCES galaxy.dim_customer(customer_key),
    product_key BIGINT REFERENCES galaxy.dim_product(product_key),
    store_key BIGINT REFERENCES galaxy.dim_store(store_key),
    returned_quantity INTEGER NOT NULL,
    refund_amount NUMERIC(12,2) NOT NULL
);

-- The return fact table is intentionally empty because the sample source file
-- contains sales only. Insert return transactions when return-source data is available.
