-- 02_load_data.sql
-- Run this in "SQL Shell (psql)", NOT in pgAdmin's Query Tool
-- (\copy is a psql command that reads the file from your own laptop).
-- Missing values in the CSV are written as NA, so NA is loaded as NULL.

\copy loans FROM 'C:/Users/nihar/Downloads/fannie_mae.csv' WITH (FORMAT csv, HEADER true, NULL 'NA')

-- Check: should return 420436
SELECT COUNT(*) AS loan_count FROM loans;
