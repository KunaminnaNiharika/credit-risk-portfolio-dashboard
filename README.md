# Credit Risk Portfolio Dashboard (SQL + Power BI)

> 🚧 In progress (December 2026). Analysing default risk across 420,436 US mortgages with PostgreSQL and Power BI.

## Business problem
A lender wants to know which borrowers and loans are most likely to default, so it can set credit policy and price risk.

## Data
- **Source:** Fannie Mae Single-Family Loan Performance data (sample used in Macquarie University STAT8107)
- **Size:** 420,436 loans, 75 columns, originated 2016
- **Default definition:** loan reached 120+ days delinquent (`F120_DTE` not null). Overall default rate: **3.23%**
- The full CSV is not stored here (137 MB). `data/sample_1000.csv` holds the first 1,000 rows.

## Approach
1. Load raw data into PostgreSQL (`sql/01`–`03`)
2. Star schema and 12 business questions in SQL *(next)*
3. Power BI dashboard with DAX measures *(next)*

## Repository structure
```
sql/         SQL scripts, run in order
data/        1,000-row sample of the raw data
powerbi/     Power BI file (.pbix)
images/      Dashboard screenshots and schema diagram
notebooks/   Python notebooks
```

## How to run
1. Install PostgreSQL and create a database: `CREATE DATABASE credit_risk;`
2. In SQL Shell (psql): `\c credit_risk`, then run each script with `\i 'path/to/sql/01_create_table.sql'` (then 02 and 03)
3. Update the file path in `sql/02_load_data.sql` to where your CSV is saved

## Results
*Coming soon.*
