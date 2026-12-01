# Schema design notes

## Star Schema (primary implementation)

```text
                 dim_date
                    |
dim_customer -- fact_sales -- dim_product
                    |
                 dim_store
```

The fact table stores numeric measures and foreign keys. Each dimension stores descriptive attributes used for filtering, grouping and reporting.

## Snowflake Schema

```text
fact_sales
  |-- dim_date
  |-- dim_customer
  |-- dim_product ---- dim_category
  |-- dim_store ------ dim_region
```

Product category and store region are stored separately to reduce duplication.

## Fact Constellation Schema

```text
                 dim_date
                /         \
          fact_sales     fact_returns
             /  \          /   \
      dim_customer       dim_product
             \              /
                dim_store
```

Two fact tables share conformed dimensions. This allows sales and returns to be analyzed using consistent product, date, customer and store descriptions.
