-- Primary dimensional model: Star Schema.
CREATE SCHEMA IF NOT EXISTS dw;

DROP TABLE IF EXISTS dw.fact_sales CASCADE;
DROP TABLE IF EXISTS dw.dim_date CASCADE;
DROP TABLE IF EXISTS dw.dim_customer CASCADE;
DROP TABLE IF EXISTS dw.dim_product CASCADE;
DROP TABLE IF EXISTS dw.dim_store CASCADE;

CREATE TABLE dw.dim_date (
    date_key       INTEGER PRIMARY KEY, -- YYYYMMDD
    full_date      DATE UNIQUE NOT NULL,
    day_number     SMALLINT NOT NULL,
    month_number   SMALLINT NOT NULL,
    month_name     VARCHAR(15) NOT NULL,
    quarter_number SMALLINT NOT NULL,
    year_number    SMALLINT NOT NULL
);

CREATE TABLE dw.dim_customer (
    customer_key    BIGSERIAL PRIMARY KEY,
    customer_id     VARCHAR(20) UNIQUE NOT NULL,
    customer_name   VARCHAR(100) NOT NULL,
    city            VARCHAR(80) NOT NULL,
    customer_segment VARCHAR(40) NOT NULL
);

CREATE TABLE dw.dim_product (
    product_key   BIGSERIAL PRIMARY KEY,
    product_id    VARCHAR(20) UNIQUE NOT NULL,
    product_name  VARCHAR(100) NOT NULL,
    category      VARCHAR(60) NOT NULL,
    brand         VARCHAR(60) NOT NULL
);

CREATE TABLE dw.dim_store (
    store_key   BIGSERIAL PRIMARY KEY,
    store_id    VARCHAR(20) UNIQUE NOT NULL,
    store_name  VARCHAR(100) NOT NULL,
    city        VARCHAR(80) NOT NULL,
    region      VARCHAR(60) NOT NULL
);

CREATE TABLE dw.fact_sales (
    sales_key       BIGSERIAL PRIMARY KEY,
    transaction_id  VARCHAR(20) UNIQUE NOT NULL,
    date_key        INTEGER NOT NULL REFERENCES dw.dim_date(date_key),
    customer_key    BIGINT NOT NULL REFERENCES dw.dim_customer(customer_key),
    product_key     BIGINT NOT NULL REFERENCES dw.dim_product(product_key),
    store_key       BIGINT NOT NULL REFERENCES dw.dim_store(store_key),
    quantity        INTEGER NOT NULL,
    unit_price      NUMERIC(12,2) NOT NULL,
    discount_amount NUMERIC(12,2) NOT NULL,
    sales_amount    NUMERIC(12,2) NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_fact_sales_date ON dw.fact_sales(date_key);
CREATE INDEX IF NOT EXISTS idx_fact_sales_product ON dw.fact_sales(product_key);
CREATE INDEX IF NOT EXISTS idx_fact_sales_customer ON dw.fact_sales(customer_key);
