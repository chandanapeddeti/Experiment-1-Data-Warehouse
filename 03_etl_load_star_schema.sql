-- SQL transformation and load. Run after staging is populated.
-- Re-running this script is safe for the supplied sample data.
INSERT INTO dw.dim_date
(date_key, full_date, day_number, month_number, month_name, quarter_number, year_number)
SELECT DISTINCT
    TO_CHAR(sale_date, 'YYYYMMDD')::INTEGER,
    sale_date,
    EXTRACT(DAY FROM sale_date)::SMALLINT,
    EXTRACT(MONTH FROM sale_date)::SMALLINT,
    TO_CHAR(sale_date, 'FMMonth'),
    EXTRACT(QUARTER FROM sale_date)::SMALLINT,
    EXTRACT(YEAR FROM sale_date)::SMALLINT
FROM staging.stg_sales
ON CONFLICT (date_key) DO NOTHING;

INSERT INTO dw.dim_customer (customer_id, customer_name, city, customer_segment)
SELECT DISTINCT customer_id, customer_name, customer_city, customer_segment
FROM staging.stg_sales
ON CONFLICT (customer_id) DO UPDATE SET
    customer_name = EXCLUDED.customer_name,
    city = EXCLUDED.city,
    customer_segment = EXCLUDED.customer_segment;

INSERT INTO dw.dim_product (product_id, product_name, category, brand)
SELECT DISTINCT product_id, product_name, category, brand
FROM staging.stg_sales
ON CONFLICT (product_id) DO UPDATE SET
    product_name = EXCLUDED.product_name,
    category = EXCLUDED.category,
    brand = EXCLUDED.brand;

INSERT INTO dw.dim_store (store_id, store_name, city, region)
SELECT DISTINCT store_id, store_name, store_city, region
FROM staging.stg_sales
ON CONFLICT (store_id) DO UPDATE SET
    store_name = EXCLUDED.store_name,
    city = EXCLUDED.city,
    region = EXCLUDED.region;

INSERT INTO dw.fact_sales
(transaction_id, date_key, customer_key, product_key, store_key,
 quantity, unit_price, discount_amount, sales_amount)
SELECT
    s.transaction_id,
    TO_CHAR(s.sale_date, 'YYYYMMDD')::INTEGER,
    c.customer_key,
    p.product_key,
    st.store_key,
    s.quantity,
    s.unit_price,
    s.discount_amount,
    (s.quantity * s.unit_price) - s.discount_amount
FROM staging.stg_sales s
JOIN dw.dim_customer c ON c.customer_id = s.customer_id
JOIN dw.dim_product p ON p.product_id = s.product_id
JOIN dw.dim_store st ON st.store_id = s.store_id
ON CONFLICT (transaction_id) DO UPDATE SET
    date_key = EXCLUDED.date_key,
    customer_key = EXCLUDED.customer_key,
    product_key = EXCLUDED.product_key,
    store_key = EXCLUDED.store_key,
    quantity = EXCLUDED.quantity,
    unit_price = EXCLUDED.unit_price,
    discount_amount = EXCLUDED.discount_amount,
    sales_amount = EXCLUDED.sales_amount;

-- Validation
SELECT COUNT(*) AS fact_rows FROM dw.fact_sales;
SELECT SUM(sales_amount) AS total_sales FROM dw.fact_sales;
