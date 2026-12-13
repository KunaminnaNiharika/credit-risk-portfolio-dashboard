-- 02b_load_data_pgadmin.sql
-- Use this version in pgAdmin's Query Tool (02_load_data.sql is for SQL Shell / psql).
-- Server-side COPY: PostgreSQL itself reads the file, so it must sit somewhere the
-- PostgreSQL service can read (the project's data folder on the D: drive works).
-- data/fannie_mae.csv is listed in .gitignore, so it is never uploaded to GitHub.

COPY loans FROM 'D:/Niharika''s Projects/credit-risk-portfolio-dashboard/data/fannie_mae.csv'
WITH (FORMAT csv, HEADER true, NULL 'NA');

-- Check: should return 420436
SELECT COUNT(*) AS loan_count FROM loans;
