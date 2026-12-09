# E-Commerce Analytics Platform using dbt

```
DBT_CAP.RAW (sources.yml) -> STG -> INT -> MARTS        (+ AUDIT, SEEDS, SNAPSHOTS)
```

| Layer | Folder | Schema | Built as | Job |
|---|---|---|---|---|
| Source | models/sources.yml | RAW | n/a | points dbt at the 5 raw tables |
| Staging | models/staging | STG | view (table in prod) | clean, cast, rename, dedupe, standardise |
| Intermediate | models/intermediate | INT | view | joins and business rules |
| Marts | models/marts | MARTS | table | star schema, KPIs, incremental fact |
| Audit | models/audit | AUDIT | table | data quality Pass/Fail |
| Seeds | seeds | SEEDS | table | customer_segments thresholds |
| Snapshots | snapshots | SNAPSHOTS | snapshot | customer history (SCD type 2) |

## Requirement map (capstone_training.docx)

| Task | Where |
|---|---|
| 1 Staging models | models/staging/stg_*.sql (renames: catalog_price, order_status, payment_amount) |
| 2 Data quality tests | _stg_models.yml, _marts_models.yml (unique, not_null, accepted_values, relationships) and tests/ |
| 3 Intermediate | int_order_details, int_customer_orders (plus int_order_items_enriched, int_orders_enriched) |
| 4 Star schema | dim_customers, dim_products, dim_date, fct_orders, fct_sales |
| 5 Business KPIs | kpi_customers, kpi_customer_lifetime_value, kpi_sales_summary, kpi_monthly_revenue, kpi_product_revenue, kpi_best_selling_product, kpi_category_revenue, kpi_category_growth |
| 6 Incremental | models/marts/fct_sales_incremental.sql |
| 7 Snapshot | snapshots/customers_snapshot.sql |
| 8 Macros | macros/format_currency.sql, generate_surrogate_key.sql, parse_mixed_date and clean_number (cleaning_helpers.sql), generate_schema_name.sql |
| 9 Documentation | descriptions in every _*.yml, then `dbt docs generate` and `dbt docs serve` |
| 10 Audit model | models/audit/audit_data_quality.sql |
| Bonus | exposures (models/exposures.yml), seeds, packages (dbt_utils), Jinja vars (dbt_project.yml), environment targets (profiles.yml.example), source freshness (ready to enable, see sources.yml) |
| CI/CD concept | .github/workflows/dbt_ci.yml |

## Run order
```
dbt deps                         # installs dbt_utils (once)
dbt seed                         # loads customer_segments
dbt run                          # staging, intermediate, marts, audit
dbt snapshot                     # customer history table
dbt test                         # all tests
dbt build                        # seeds + models + snapshots + tests in dependency order
dbt docs generate
dbt docs serve                   # open the lineage graph
```

## Demos
Incremental model:
```
dbt run --select fct_sales_incremental                 # first run loads everything
dbt run --select fct_sales_incremental                 # next run merges only the latest dates
dbt run --select fct_sales_incremental --full-refresh  # rebuild from scratch
```

Snapshot (SCD type 2):
```sql
-- 1. run: dbt snapshot
-- 2. change a customer in raw:
UPDATE DBT_CAP.RAW.CUSTOMERS SET city = 'Goa' WHERE customer_id = 'C0001';
-- 3. run: dbt snapshot
-- 4. look at the history:
SELECT customer_id, city, dbt_valid_from, dbt_valid_to
FROM DBT_CAP.SNAPSHOTS.CUSTOMERS_SNAPSHOT WHERE customer_id = 'C0001';
```

Environments: `dbt build --target prod` (staging is built as tables in prod).
Variables: `dbt run --vars '{active_window_days: 30}'`.

## Business rules
- Duplicates: raw tables carry no load metadata, so staging keeps one row per key, preferring the row with the most complete values.
- Status values are mapped to Completed / Returned / Cancelled / Unknown.
- Future dates (signup, order, payment) are set to NULL.
- A valid order line has an existing order and product, quantity > 0, and a price (line price, else catalogue price).
- order_total = sum of valid lines. recognized_revenue = order_total for Completed orders only.
- Active customer = Completed order within active_window_days (default 90) of the latest order date in the data.
- Repeat customer = 2 or more Completed orders.
- Orphan customer ids are kept and flagged (is_orphan_customer).

## Expected results (the data is dirty on purpose)
- Relationship tests on orphan customers, order lines, payments and missing dates.
- audit_data_quality shows Fail for raw duplicates and for columns with blanks. Staging duplicate checks should show Pass.

## Architecture can also be MEDALLION 
- Following would then be my classification 
1. Source.yml remains in root folder of models .
2. Stg -> Bronze
3. Int + marts -> Silver 
4. KPI's -> Gold 

Now this is again relative to architecture preferred by Developer.




