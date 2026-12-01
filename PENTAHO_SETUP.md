# Pentaho Data Integration setup

## Transformation overview
`sales_csv_to_staging.ktr` is a starter PDI transformation:
1. Text File Input reads `data/sales_source.csv`.
2. Select Values keeps and orders the source columns.
3. Table Output writes rows to `staging.stg_sales`.

## Configure before running
1. Open Spoon.
2. Open `sales_csv_to_staging.ktr`.
3. Edit the database connection named `sales_dw`.
4. Set the correct PostgreSQL host, database, username and password on your machine.
5. In Text File Input, update the filename to the absolute path of the extracted `data/sales_source.csv`.
6. Use **Preview** to confirm that the CSV columns are read correctly.
7. Run the transformation and verify the staging table.

Create the database and staging table first by running `sql/01_create_source_and_staging.sql`.

## Alternative: load CSV with psql
If you are unable to configure Spoon, you can load the same data using PostgreSQL:

```sql
TRUNCATE TABLE staging.stg_sales;
```

Then from `psql` (client-side `\copy`):

```text
\copy staging.stg_sales(transaction_id,sale_date,customer_id,customer_name,customer_city,customer_segment,product_id,product_name,category,brand,store_id,store_name,store_city,region,quantity,unit_price,discount_amount) FROM 'C:/full/path/to/sales_source.csv' WITH (FORMAT csv, HEADER true);
```

Use forward slashes in the path or escape backslashes. The path must point to the extracted CSV file.
