# Credit Risk Portfolio Dashboard (SQL + Power BI)

> 🚧 In progress (December 2026). Analysing default risk across 420,436 US mortgages with PostgreSQL and Power BI.

## Business problem
A lender wants to know which borrowers and loans are most likely to default, so it can set credit policy and price risk.

## Data
- **Source:** Fannie Mae Single-Family Loan Performance data (sample used in Macquarie University STAT8107)
- **Size:** 420,436 loans, 75 columns, originated 2016
- **Default definition:** loan reached 120+ days delinquent (`F120_DTE` not null)
- **Headline:** 13,592 defaults, an overall default rate of **3.23%**, with about **$2.89 billion** of unpaid balance at the point of default
- The full CSV is not stored here (137 MB). `data/sample_1000.csv` holds the first 1,000 rows.

## Approach
1. ✅ **Load** raw data into PostgreSQL and add a default flag (`sql/01`–`03`)
2. ✅ **Analyse** 12 business questions in SQL (`sql/04_analysis.sql`): default rate by credit score, LTV and DTI bands, a credit score × LTV risk matrix, top states, timing of defaults, a running total of defaulted balance, and a simple Low / Medium / High risk segmentation. Techniques: `CASE` banding, `FILTER`, `HAVING`, CTEs and window functions (`RANK`, running `SUM`)
3. ✅ **Model** a clean view for Power BI (`sql/05_dashboard_view.sql` → `v_loans_dashboard`): 17 readable columns with bands and risk segment pre-calculated
4. ✅ **DAX measures** in Power BI (`powerbi/credit_risk_dashboard.pbix`), checked against the SQL results
5. 🔄 **Dashboard pages** *(in progress)*: Portfolio Overview, Risk Drivers, Risk Segments & Timing

## DAX measures
| Measure | Definition |
|---|---|
| Loan Count | `COUNTROWS ( Loans )` |
| Defaults | `CALCULATE ( [Loan Count], Loans[is_default] = 1 )` |
| Default Rate | `DIVIDE ( [Defaults], [Loan Count] )` |
| Balance at Default | `SUM ( Loans[balance_at_default] )` |
| Total Lent | `SUM ( Loans[loan_amount] )` |
| Avg Credit Score | `AVERAGE ( Loans[credit_score] )` |
| Portfolio Default Rate | `CALCULATE ( [Default Rate], ALL ( Loans ) )` |
| Risk Multiple | `DIVIDE ( [Default Rate], [Portfolio Default Rate] )`, how many times the average a segment defaults |
| % of Loans / % of Defaults | Share of loans and of defaults in each risk segment |

Validation: Power BI returns 420,436 loans and 13,592 defaults, matching `sql/05_dashboard_view.sql`.

## Repository structure
```
sql/         SQL scripts, run in order (01 → 05)
data/        1,000-row sample of the raw data
powerbi/     Power BI file (.pbix)
images/      Dashboard screenshots
notebooks/   Python notebooks
```

## How to run
1. Install PostgreSQL and create a database: `CREATE DATABASE credit_risk;`
2. Run `sql/01_create_table.sql`, then load the CSV with `sql/02_load_data.sql` (psql) or `sql/02b_load_data_pgadmin.sql` (pgAdmin). Update the file path to where your CSV is saved
3. Run `sql/03_add_default_flag.sql`, `sql/04_analysis.sql` and `sql/05_dashboard_view.sql`
4. Open `powerbi/credit_risk_dashboard.pbix` and refresh: it connects to `localhost`, database `credit_risk`, view `v_loans_dashboard`

## Results
*Dashboard screenshots and key findings coming soon.*
