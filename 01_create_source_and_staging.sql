-- Create source and staging objects for the Sales Data Warehouse.
CREATE SCHEMA IF NOT EXISTS source;
CREATE SCHEMA IF NOT EXISTS staging;

DROP TABLE IF EXISTS staging.stg_sales;
CREATE TABLE staging.stg_sales (
    transaction_id    VARCHAR(20) PRIMARY KEY,
    sale_date         DATE NOT NULL,
    customer_id       VARCHAR(20) NOT NULL,
    customer_name     VARCHAR(100) NOT NULL,
    customer_city     VARCHAR(80) NOT NULL,
    customer_segment  VARCHAR(40) NOT NULL,
    product_id        VARCHAR(20) NOT NULL,
    product_name      VARCHAR(100) NOT NULL,
    category          VARCHAR(60) NOT NULL,
    brand             VARCHAR(60) NOT NULL,
    store_id          VARCHAR(20) NOT NULL,
    store_name        VARCHAR(100) NOT NULL,
    store_city        VARCHAR(80) NOT NULL,
    region            VARCHAR(60) NOT NULL,
    quantity          INTEGER NOT NULL CHECK (quantity > 0),
    unit_price        NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0),
    discount_amount   NUMERIC(12,2) NOT NULL DEFAULT 0 CHECK (discount_amount >= 0)
);

-- Optional: use psql \copy as described in pentaho/PENTAHO_SETUP.md.
