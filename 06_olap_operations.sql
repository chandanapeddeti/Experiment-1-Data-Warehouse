-- OLAP examples using the Star Schema.

-- 1. SLICE: sales for one year (2025).
SELECT d.year_number, SUM(f.sales_amount) AS total_sales
FROM dw.fact_sales f
JOIN dw.dim_date d ON d.date_key = f.date_key
WHERE d.year_number = 2025
GROUP BY d.year_number;

-- 2. DICE: selected category, city and year.
SELECT p.category, st.city, d.year_number,
       SUM(f.sales_amount) AS total_sales
FROM dw.fact_sales f
JOIN dw.dim_product p ON p.product_key = f.product_key
JOIN dw.dim_store st ON st.store_key = f.store_key
JOIN dw.dim_date d ON d.date_key = f.date_key
WHERE p.category IN ('Electronics', 'Home')
  AND st.city IN ('Hyderabad', 'Guntur')
  AND d.year_number = 2025
GROUP BY p.category, st.city, d.year_number
ORDER BY p.category, st.city;

-- 3. ROLL-UP: aggregate daily transactions to month and year.
SELECT d.year_number, d.month_number, d.month_name,
       SUM(f.sales_amount) AS monthly_sales
FROM dw.fact_sales f
JOIN dw.dim_date d ON d.date_key = f.date_key
GROUP BY ROLLUP (d.year_number, d.month_number, d.month_name)
ORDER BY d.year_number, d.month_number;

-- 4. DRILL-DOWN: yearly -> quarterly -> monthly sales.
SELECT d.year_number, d.quarter_number, d.month_number,
       SUM(f.sales_amount) AS sales
FROM dw.fact_sales f
JOIN dw.dim_date d ON d.date_key = f.date_key
GROUP BY d.year_number, d.quarter_number, d.month_number
ORDER BY d.year_number, d.quarter_number, d.month_number;

-- 5. PIVOT-style report: category sales by year using conditional aggregation.
SELECT p.category,
       SUM(CASE WHEN d.year_number = 2025 THEN f.sales_amount ELSE 0 END) AS sales_2025,
       SUM(CASE WHEN d.year_number = 2026 THEN f.sales_amount ELSE 0 END) AS sales_2026
FROM dw.fact_sales f
JOIN dw.dim_product p ON p.product_key = f.product_key
JOIN dw.dim_date d ON d.date_key = f.date_key
GROUP BY p.category
ORDER BY p.category;

-- Additional useful query: sales by customer segment.
SELECT c.customer_segment, SUM(f.sales_amount) AS total_sales
FROM dw.fact_sales f
JOIN dw.dim_customer c ON c.customer_key = f.customer_key
GROUP BY c.customer_segment
ORDER BY total_sales DESC;
