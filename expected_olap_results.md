# Expected sample checks

The CSV has 12 synthetic transactions dated in 2025.

- Expected staging rows: 12
- Expected fact rows after ETL: 12
- Expected total sales amount: 257,400.00

Sales amount is calculated for each row as `(quantity * unit_price) - discount_amount`.

The exact output of each OLAP query depends on the selected filters. Run `sql/06_olap_operations.sql` after loading the sample data to view the result sets.
