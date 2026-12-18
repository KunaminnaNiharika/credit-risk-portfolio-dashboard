# Credit Risk Portfolio Dashboard (SQL + Power BI)

> ✅ Completed December 2026. End-to-end analysis of default risk across 420,436 US mortgages with PostgreSQL and Power BI.

![Portfolio Overview](images/01_portfolio_overview.png)

## Business problem
A lender wants to know which borrowers and loans are most likely to default, so it can set credit policy and price risk.

## Data
- **Source:** Fannie Mae Single-Family Loan Performance data (sample used in Macquarie University STAT8107)
- **Size:** 420,436 loans, 75 columns, originated 2016, about $97 billion lent
- **Default definition:** loan reached 120+ days delinquent (`F120_DTE` not null)
- **Headline:** 13,592 defaults, an overall default rate of **3.23%**, with about **$2.89 billion** of unpaid balance at the point of default
- The full CSV is not stored here (137 MB). `data/sample_1000.csv` holds the first 1,000 rows.

## Key findings
1. **Credit score is the strongest driver.** Borrowers scoring 620–679 default at **9.32%**, against **1.45%** for 760+: about 6.4 times higher.
2. **Smaller deposits mean more risk.** Loans with LTV above 90% default at **4.96%**, against **2.03%** at 60% or less.
3. **Higher debt load adds risk.** DTI of 44%+ defaults at **5.27%**, against **1.29%** at 20% or less.
4. **Risks stack up.** A 620–679 score combined with LTV above 90% defaults at **12.90%**, about 4 times the portfolio average.
5. **A simple rule finds the riskiest loans.** The High-risk segment (score < 680 or DTI > 43) is **20.4% of loans but 41.1% of defaults**, defaulting at 6.52% (2.0x the average). The Low-risk segment is 39.1% of loans but only 15.4% of defaults (1.27%).
6. **Timing matters.** 7,999 of the 13,592 defaults (59%) first reached 120 days late in **2020**, peaking in **July 2020 (3,163 new defaults)**, during the COVID-19 pandemic.
7. **Geography and purpose.** Among states with 1,000+ loans, Florida (6.09%), New York (5.74%) and Louisiana (5.39%) have the highest default rates. Cash-out refinances (3.71%) and purchases (3.57%) default more than rate/term refinances (2.36%).
8. **Data quality flag.** Loans with missing DTI default at **10.13%**, about 3 times the average, so missing DTI is itself a risk signal worth investigating.

## Dashboard
Three report pages in `powerbi/credit_risk_dashboard.pbix`:

**1. Portfolio Overview:** KPI cards, top 10 states by default rate, default rate by loan purpose, slicers for loan purpose and buyer type.

**2. Risk Drivers:** default rate by credit score, LTV and DTI bands, a credit score × LTV risk matrix (heatmap), and key findings.
![Risk Drivers](images/02_risk_drivers.png)

**3. Risk Segments & Timing:** share of loans vs share of defaults by risk segment, segment risk multiples, and new defaults per month.
![Risk Segments and Timing](images/03_risk_segments_timing.png)

## Approach
1. **Load** raw data into PostgreSQL and add a default flag (`sql/01`–`03`)
2. **Analyse** 12 business questions in SQL (`sql/04_analysis.sql`): default rate by credit score, LTV and DTI bands, a credit score × LTV risk matrix, top states, timing of defaults, a running total of defaulted balance, and a simple Low / Medium / High risk segmentation. Techniques: `CASE` banding, `FILTER`, `HAVING`, CTEs and window functions (`RANK`, running `SUM`)
3. **Model** a clean view for Power BI (`sql/05_dashboard_view.sql` → `v_loans_dashboard`): 17 readable columns with bands and risk segment pre-calculated
4. **Measure** with DAX in Power BI, checked against the SQL results
5. **Visualise** in a three-page Power BI report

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
| % of Loans / % of Defaults | Share of loans and of defaults in each risk segment, using `ALL ( Loans[risk_segment] )` |
| Default Rate (1k+ loans) | `IF ( [Loan Count] >= 1000, [Default Rate] )`, used to rank states without small territories distorting the top 10 |

Validation: Power BI returns 420,436 loans and 13,592 defaults, matching `sql/05_dashboard_view.sql`; defaults by year sum back to 13,592.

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

## Tools
PostgreSQL · pgAdmin · SQL · Power BI Desktop · DAX · Git / GitHub
