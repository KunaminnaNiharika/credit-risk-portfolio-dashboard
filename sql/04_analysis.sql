-- =====================================================================
-- 04_analysis.sql  |  12 business questions on 420,436 mortgages
-- Run each question on its own in pgAdmin: highlight it, then press F5.
-- Default = loan reached 120+ days late (is_default = 1).
-- =====================================================================


-- ---------------------------------------------------------------------
-- Q1. What is the overall size and default rate of the portfolio?
-- (Worked example)
-- COUNT(*)        counts rows (loans)
-- SUM(is_default) adds up the 1s, so it counts defaults
-- AVG(is_default) is the share of 1s, so x 100 = default rate in %
-- ---------------------------------------------------------------------
SELECT
    COUNT(*)                            AS loans,
    SUM(is_default)                     AS defaults,
    ROUND(100.0 * AVG(is_default), 2)   AS default_rate_pct,
    ROUND(SUM(orig_amt) / 1e9, 1)       AS total_lent_usd_billion
FROM loans;


-- ---------------------------------------------------------------------
-- Q2. Does a lower credit score mean a higher default rate?
-- (Worked example)
-- CASE WHEN puts each loan into a band; GROUP BY 1 groups by that band.
-- Bands start at 620 because that is the lowest score in this data.
-- ---------------------------------------------------------------------
SELECT
    CASE
        WHEN cscore_b IS NULL THEN '0. Missing'
        WHEN cscore_b < 680   THEN '1. 620-679'
        WHEN cscore_b < 720   THEN '2. 680-719'
        WHEN cscore_b < 760   THEN '3. 720-759'
        ELSE                       '4. 760+'
    END                                 AS credit_score_band,
    COUNT(*)                            AS loans,
    SUM(is_default)                     AS defaults,
    ROUND(100.0 * AVG(is_default), 2)   AS default_rate_pct
FROM loans
GROUP BY 1
ORDER BY 1;


-- ---------------------------------------------------------------------
-- Q3. Does a higher loan-to-value ratio (oltv) mean more defaults?
-- LTV = loan amount / property value x 100. High LTV = small deposit.
-- Same pattern as Q2: only the column (oltv) and the band edges change.
-- ---------------------------------------------------------------------
SELECT
    CASE
        WHEN oltv <= 60 THEN '1. 60 or less'
        WHEN oltv <= 80 THEN '2. 61-80'
        WHEN oltv <= 90 THEN '3. 81-90'
        ELSE                 '4. 91+'
    END                                 AS ltv_band,
    COUNT(*)                            AS loans,
    SUM(is_default)                     AS defaults,
    ROUND(100.0 * AVG(is_default), 2)   AS default_rate_pct
FROM loans
GROUP BY 1
ORDER BY 1;


-- ---------------------------------------------------------------------
-- Q4. Does a higher debt-to-income ratio (dti) mean more defaults?
-- DTI = monthly debt payments / monthly income x 100.
-- Same pattern again. NULL check comes first so missing DTI gets its own band.
-- 43 is a common lending cut-off, which is why it is a band edge.
-- ---------------------------------------------------------------------
SELECT
    CASE
        WHEN dti IS NULL THEN '0. Missing'
        WHEN dti <= 20   THEN '1. 20 or less'
        WHEN dti <= 36   THEN '2. 21-36'
        WHEN dti <= 43   THEN '3. 37-43'
        ELSE                  '4. 44+'
    END                                 AS dti_band,
    COUNT(*)                            AS loans,
    SUM(is_default)                     AS defaults,
    ROUND(100.0 * AVG(is_default), 2)   AS default_rate_pct
FROM loans
GROUP BY 1
ORDER BY 1;


-- ---------------------------------------------------------------------
-- Q5. Risk matrix: how do credit score and deposit size combine?
-- NEW IDEA: AVG(...) FILTER (WHERE ...) calculates the average only for
-- rows that match the condition, so each LTV band becomes its own column.
-- Read it like a heat map: top-right = riskiest, bottom-left = safest.
-- ---------------------------------------------------------------------
SELECT
    CASE
        WHEN cscore_b < 680 THEN '1. 620-679'
        WHEN cscore_b < 720 THEN '2. 680-719'
        WHEN cscore_b < 760 THEN '3. 720-759'
        ELSE                     '4. 760+'
    END                                                                       AS credit_score_band,
    ROUND(100.0 * AVG(is_default) FILTER (WHERE oltv <= 60), 2)               AS ltv_60_or_less,
    ROUND(100.0 * AVG(is_default) FILTER (WHERE oltv BETWEEN 61 AND 80), 2)   AS ltv_61_80,
    ROUND(100.0 * AVG(is_default) FILTER (WHERE oltv BETWEEN 81 AND 90), 2)   AS ltv_81_90,
    ROUND(100.0 * AVG(is_default) FILTER (WHERE oltv > 90), 2)                AS ltv_91_plus
FROM loans
WHERE cscore_b IS NOT NULL
GROUP BY 1
ORDER BY 1;


-- ---------------------------------------------------------------------
-- Q6. Which 10 states have the highest default rate?
-- NEW IDEA: HAVING filters groups AFTER grouping (WHERE filters rows BEFORE).
-- We skip states with under 1,000 loans because small groups give unreliable rates.
-- ---------------------------------------------------------------------
SELECT
    state,
    COUNT(*)                            AS loans,
    SUM(is_default)                     AS defaults,
    ROUND(100.0 * AVG(is_default), 2)   AS default_rate_pct
FROM loans
GROUP BY state
HAVING COUNT(*) >= 1000
ORDER BY default_rate_pct DESC
LIMIT 10;


-- ---------------------------------------------------------------------
-- Q7. In which year did loans go into default, and how much money was at risk?
-- NEW IDEA: EXTRACT(YEAR FROM date) pulls the year out of a date.
-- f120_dte = date the loan first hit 120 days late; f120_upb = balance owed then.
-- (All loans were taken out Jan-Mar 2016, so this shows WHEN trouble arrived.)
-- ---------------------------------------------------------------------
SELECT
    EXTRACT(YEAR FROM f120_dte)::int                         AS default_year,
    COUNT(*)                                                 AS new_defaults,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)       AS pct_of_all_defaults,
    ROUND(SUM(f120_upb) / 1e6, 1)                            AS balance_at_default_usd_million
FROM loans
WHERE is_default = 1
GROUP BY 1
ORDER BY 1;


-- ---------------------------------------------------------------------
-- Q8. Do first-time home buyers default more?
-- CASE turns the Y/N code into readable labels for the dashboard.
-- ---------------------------------------------------------------------
SELECT
    CASE fthb_flg WHEN 'Y' THEN 'First-time buyer' ELSE 'Repeat buyer' END   AS buyer_type,
    COUNT(*)                                                               AS loans,
    SUM(is_default)                                                        AS defaults,
    ROUND(100.0 * AVG(is_default), 2)                                      AS default_rate_pct
FROM loans
GROUP BY 1
ORDER BY default_rate_pct DESC;

-- ---------------------------------------------------------------------
-- Q9. Do purchase loans or refinances default more?
-- ---------------------------------------------------------------------
SELECT
    CASE purpose
        WHEN 'P' THEN 'Purchase'
        WHEN 'R' THEN 'Refinance'
        WHEN 'C' THEN 'Cash-out refinance'
    END                                 AS loan_purpose,
    COUNT(*)                            AS loans,
    SUM(is_default)                     AS defaults,
    ROUND(100.0 * AVG(is_default), 2)   AS default_rate_pct
FROM loans
GROUP BY 1
ORDER BY default_rate_pct DESC;


-- ---------------------------------------------------------------------
-- Q10. Rank states by risk AND by size (window functions)
-- RANK() OVER (ORDER BY ...) numbers rows without removing them.
-- ---------------------------------------------------------------------
SELECT
    state,
    COUNT(*)                                        AS loans,
    ROUND(100.0 * AVG(is_default), 2)               AS default_rate_pct,
    RANK() OVER (ORDER BY AVG(is_default) DESC)     AS risk_rank,
    RANK() OVER (ORDER BY COUNT(*) DESC)            AS size_rank
FROM loans
GROUP BY state
HAVING COUNT(*) >= 1000
ORDER BY risk_rank;


-- ---------------------------------------------------------------------
-- Q11. Running total of balance that went into default, month by month
-- Step 1 (CTE): summarise defaults per month.
-- Step 2: add a running total with SUM() OVER (ORDER BY ...).
-- ---------------------------------------------------------------------
WITH monthly AS (
    SELECT
        DATE_TRUNC('month', f120_dte)::date   AS default_month,
        COUNT(*)                              AS new_defaults,
        SUM(f120_upb)                         AS balance_defaulted
    FROM loans
    WHERE is_default = 1
    GROUP BY 1
)
SELECT
    default_month,
    new_defaults,
    ROUND(balance_defaulted / 1e6, 1)                                   AS balance_usd_million,
    ROUND(SUM(balance_defaulted) OVER (ORDER BY default_month) / 1e6, 1) AS running_total_usd_million
FROM monthly
ORDER BY default_month;


-- ---------------------------------------------------------------------
-- Q12. Sort loans into Low / Medium / High risk with a simple rule,
--      then check: does the rule really separate good and bad loans?
-- Rule (based on Q2-Q4): High = score < 680 OR DTI > 43
--                        Medium = score < 720 OR LTV > 90 OR DTI > 36
--                        Low = everything else
-- (The few loans with a missing score or DTI fall into Low.)
-- ---------------------------------------------------------------------
SELECT
    CASE
        WHEN cscore_b < 680 OR dti > 43                 THEN '1. High risk'
        WHEN cscore_b < 720 OR oltv > 90 OR dti > 36    THEN '2. Medium risk'
        ELSE                                                 '3. Low risk'
    END                                                          AS risk_segment,
    COUNT(*)                                                     AS loans,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)           AS pct_of_loans,
    SUM(is_default)                                              AS defaults,
    ROUND(100.0 * SUM(is_default) / SUM(SUM(is_default)) OVER (), 1) AS pct_of_defaults,
    ROUND(100.0 * AVG(is_default), 2)                            AS default_rate_pct
FROM loans
GROUP BY 1
ORDER BY 1;


