# EXPERIMENT 1: CREATION OF A DATA WAREHOUSE

## Aim
To build a Sales Data Warehouse using Pentaho Data Integration and SQL, design Star, Snowflake and Fact Constellation schemas, implement the ETL process, and perform OLAP operations.

## Software requirements
1. PostgreSQL database
2. Pentaho Data Integration (Spoon)
3. Java runtime supported by the installed Pentaho version
4. pgAdmin or psql

## Introduction
A data warehouse is a centralized repository that stores integrated, historical data for reporting and analysis. It is designed to support decision-making by organizing data around important business subjects.

A Sales Data Warehouse helps an organization analyze sales by date, customer, product and store. It separates measurable business events, such as quantity sold and sales amount, from descriptive information stored in dimension tables.

## Data warehouse architecture
1. Data source: sales transaction CSV file.
2. ETL layer: Pentaho Data Integration extracts the CSV records and loads them into a staging table. SQL transformations clean and load dimension and fact tables.
3. Data warehouse: PostgreSQL stores the dimensional model.
4. Analysis layer: SQL OLAP queries summarize and compare sales.

## Dataset description
The sample dataset is synthetic and contains 12 sales transactions. Each row contains:
- Transaction ID
- Sale date
- Customer ID and customer details
- Product ID and product details
- Store ID and store details
- Quantity
- Unit price
- Discount amount

The sales amount is calculated as `(quantity * unit_price) - discount_amount`.

## Dimensional modelling

### 1. Star Schema
The Star Schema contains one central fact table connected directly to denormalized dimension tables.

**Fact table: `dw.fact_sales`**
- `sales_key`: surrogate primary key
- `transaction_id`: source transaction identifier
- `date_key`, `customer_key`, `product_key`, `store_key`: dimension foreign keys
- `quantity`, `unit_price`, `discount_amount`, `sales_amount`: measures

**Dimension tables**
- `dw.dim_date`: date, day, month, quarter and year
- `dw.dim_customer`: customer name, city and segment
- `dw.dim_product`: product name, category and brand
- `dw.dim_store`: store name, city and region

The Star Schema is easy to understand and supports efficient analytical queries.

### 2. Snowflake Schema
The Snowflake Schema normalizes dimension data into related sub-dimension tables. In this example:
- Product dimension is split into product and category tables.
- Store dimension is split into store and region tables.

This reduces repeated descriptive values but requires additional joins.

### 3. Fact Constellation Schema
A Fact Constellation (Galaxy) Schema contains multiple fact tables that share common dimensions. This example defines:
- `galaxy.fact_sales`: sales transactions
- `galaxy.fact_returns`: product returns
- Shared dimensions: date, product, customer and store

This model supports analysis of both sales and returns.

## ETL process
ETL stands for Extract, Transform and Load.

1. **Extract:** Pentaho reads the source CSV file.
2. **Stage:** The records are loaded into `staging.stg_sales`.
3. **Transform:** SQL converts dates and numeric values, removes duplicate transaction identifiers, and derives the sales amount.
4. **Load dimensions:** Unique date, customer, product and store records are inserted into dimension tables.
5. **Load fact:** Each transaction is inserted into the fact table with the corresponding dimension keys.

## OLAP operations

### Slice
Selects one value of a dimension. Example: sales for the year 2025.

### Dice
Selects a sub-cube using multiple dimension filters. Example: sales for Electronics in Hyderabad during 2025.

### Roll-up
Aggregates data to a higher level. Example: daily sales summarized by month and year.

### Drill-down
Moves from summarized data to a more detailed level. Example: yearly sales expanded into quarterly and monthly sales.

### Pivot
Rotates the view of data to compare measures across different dimensions. The SQL example uses conditional aggregation to show sales by product category and year.

## Procedure
1. Create the `sales_dw` database.
2. Execute the source and staging table creation script.
3. Create the Star Schema tables.
4. Configure the PostgreSQL connection in Pentaho Spoon.
5. Import the CSV file using Text File Input.
6. Map the fields to the Table Output step and load `staging.stg_sales`.
7. Execute the SQL ETL script to populate dimensions and the fact table.
8. Execute the OLAP queries and observe the results.
9. Create the Snowflake and Fact Constellation structures using their respective SQL files.

## Result
A sample Sales Data Warehouse design was prepared with Star, Snowflake and Fact Constellation schemas. A Pentaho CSV-to-staging ETL template and SQL dimension/fact loading scripts were provided. SQL queries demonstrate Slice, Dice, Roll-up, Drill-down and Pivot operations.

## Conclusion
The experiment demonstrates the basic data warehouse workflow, dimensional modelling, ETL implementation and OLAP analysis using open-source tools. The sample data can be replaced with actual organizational sales data for further study.
