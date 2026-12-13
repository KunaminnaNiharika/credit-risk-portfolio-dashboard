-- =====================================================================
-- 05_dashboard_view.sql
-- A clean view for Power BI: 17 useful columns, readable names,
-- and the bands from Q2-Q4 and Q12 already calculated.
-- =====================================================================
CREATE OR REPLACE VIEW v_loans_dashboard AS
SELECT
    loan_id,
    orig_dte                AS origination_date,
    state,
    orig_amt                AS loan_amount,
    orig_rt                 AS interest_rate,
    cscore_b                AS credit_score,
    oltv                    AS ltv,
    dti,
    CASE purpose
        WHEN 'P' THEN 'Purchase'
        WHEN 'R' THEN 'Refinance'
        WHEN 'C' THEN 'Cash-out refinance'
    END                     AS loan_purpose,
    CASE fthb_flg WHEN 'Y' THEN 'First-time buyer' ELSE 'Repeat buyer' END AS buyer_type,
    CASE
        WHEN cscore_b IS NULL THEN '0. Missing'
        WHEN cscore_b < 680   THEN '1. 620-679'
        WHEN cscore_b < 720   THEN '2. 680-719'
        WHEN cscore_b < 760   THEN '3. 720-759'
        ELSE                       '4. 760+'
    END                     AS credit_score_band,
    CASE
        WHEN oltv <= 60 THEN '1. 60 or less'
        WHEN oltv <= 80 THEN '2. 61-80'
        WHEN oltv <= 90 THEN '3. 81-90'
        ELSE                 '4. 91+'
    END                     AS ltv_band,
    CASE
        WHEN dti IS NULL THEN '0. Missing'
        WHEN dti <= 20   THEN '1. 20 or less'
        WHEN dti <= 36   THEN '2. 21-36'
        WHEN dti <= 43   THEN '3. 37-43'
        ELSE                  '4. 44+'
    END                     AS dti_band,
    CASE
        WHEN cscore_b < 680 OR dti > 43              THEN '1. High risk'
        WHEN cscore_b < 720 OR oltv > 90 OR dti > 36 THEN '2. Medium risk'
        ELSE                                              '3. Low risk'
    END                     AS risk_segment,
    is_default,
    f120_dte                AS default_date,
    f120_upb                AS balance_at_default
FROM loans;

-- Check: should return 420436 loans and 13592 defaults
SELECT COUNT(*) AS loans, SUM(is_default) AS defaults FROM v_loans_dashboard;