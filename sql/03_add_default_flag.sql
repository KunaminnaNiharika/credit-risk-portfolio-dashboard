-- 03_add_default_flag.sql
-- Default definition: the loan ever reached 120+ days delinquent (F120_DTE is not null).
-- This matches the 3.2% default rate used in the STAT8107 case study.

ALTER TABLE loans ADD COLUMN IF NOT EXISTS is_default int;

UPDATE loans
SET is_default = CASE WHEN f120_dte IS NOT NULL THEN 1 ELSE 0 END;

-- Check: overall default rate (expect about 3.23%)
SELECT
    COUNT(*)                                   AS loans,
    SUM(is_default)                            AS defaults,
    ROUND(100.0 * AVG(is_default), 2)          AS default_rate_pct
FROM loans;
