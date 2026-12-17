PRAGMA foreign_keys = ON;
BEGIN IMMEDIATE;
CREATE TABLE dim_account (
    account_key INTEGER PRIMARY KEY,
    account_id TEXT NOT NULL UNIQUE CHECK(length(trim(account_id)) > 0)
);
INSERT INTO dim_account(account_key, account_id)
SELECT row_number() OVER (ORDER BY account_id), account_id
FROM (SELECT DISTINCT account_id FROM opportunities_clean);

CREATE TABLE dim_source (
    source_key INTEGER PRIMARY KEY,
    source_name TEXT NOT NULL UNIQUE CHECK(length(trim(source_name)) > 0)
);
INSERT INTO dim_source VALUES (1,'Outbound'),(2,'Partner'),(3,'Referral'),(4,'Web');

CREATE TABLE dim_stage (
    stage_key INTEGER PRIMARY KEY,
    stage_name TEXT NOT NULL UNIQUE,
    stage_category TEXT NOT NULL CHECK(stage_category IN ('Open','Closed')),
    stage_order INTEGER NOT NULL UNIQUE,
    is_closed INTEGER NOT NULL CHECK(is_closed IN (0,1)),
    is_won INTEGER NOT NULL CHECK(is_won IN (0,1)),
    CHECK(is_closed = (stage_category='Closed') AND is_won <= is_closed)
);
INSERT INTO dim_stage VALUES
(1,'Qualification','Open',1,0,0),(2,'Proposal','Open',2,0,0),
(3,'Negotiation','Open',3,0,0),(4,'Closed Won','Closed',4,1,1),
(5,'Closed Lost','Closed',5,1,0);

CREATE TABLE dim_date (
    date_key INTEGER PRIMARY KEY,
    full_date TEXT NOT NULL UNIQUE,
    year INTEGER NOT NULL, quarter INTEGER NOT NULL,
    quarter_name TEXT NOT NULL, month_number INTEGER NOT NULL,
    month_name TEXT NOT NULL, year_month TEXT NOT NULL,
    day_of_month INTEGER NOT NULL, day_of_week INTEGER NOT NULL,
    day_name TEXT NOT NULL, is_weekend INTEGER NOT NULL
);
WITH RECURSIVE calendar(d) AS (
    SELECT '2026-01-01' UNION ALL
    SELECT date(d, '+1 day') FROM calendar WHERE d < '2026-12-31'
), parts AS (
    SELECT d, CAST(strftime('%m', d) AS INTEGER) AS m,
           CAST(strftime('%w', d) AS INTEGER) AS w FROM calendar
)
INSERT INTO dim_date
SELECT CAST(strftime('%Y%m%d',d) AS INTEGER), d, 2026, (m+2)/3, 'Q'||((m+2)/3),
    m, CASE m WHEN 1 THEN 'January' WHEN 2 THEN 'February' WHEN 3 THEN 'March'
    WHEN 4 THEN 'April' WHEN 5 THEN 'May' WHEN 6 THEN 'June' WHEN 7 THEN 'July'
    WHEN 8 THEN 'August' WHEN 9 THEN 'September' WHEN 10 THEN 'October'
    WHEN 11 THEN 'November' ELSE 'December' END,
    strftime('%Y-%m',d), CAST(strftime('%d',d) AS INTEGER), w,
    CASE w WHEN 0 THEN 'Sunday' WHEN 1 THEN 'Monday' WHEN 2 THEN 'Tuesday'
    WHEN 3 THEN 'Wednesday' WHEN 4 THEN 'Thursday' WHEN 5 THEN 'Friday' ELSE 'Saturday' END,
    w IN (0,6) FROM parts;

CREATE TABLE fact_opportunities (
    opportunity_id TEXT PRIMARY KEY NOT NULL CHECK(LENGTH(TRIM(opportunity_id)) > 0),
    account_key INTEGER NOT NULL REFERENCES dim_account(account_key),
    source_key INTEGER NOT NULL REFERENCES dim_source(source_key),
    stage_key INTEGER NOT NULL REFERENCES dim_stage(stage_key),
    created_date_key INTEGER NOT NULL REFERENCES dim_date(date_key),
    closed_date_key INTEGER REFERENCES dim_date(date_key),
    amount_inr INTEGER NOT NULL CHECK(amount_inr >= 0),
    CHECK(closed_date_key IS NULL OR closed_date_key >= created_date_key)
);
-- LEFT JOIN preserves unexpected rows so a missing mandatory mapping cannot silently drop a deal.
INSERT INTO fact_opportunities
SELECT c.opportunity_id, a.account_key, s.source_key, st.stage_key,
       cd.date_key, cl.date_key, c.amount_inr
FROM opportunities_clean c
LEFT JOIN dim_account a ON c.account_id = a.account_id
LEFT JOIN dim_source s ON c.source = s.source_name
LEFT JOIN dim_stage st ON c.stage = st.stage_name
LEFT JOIN dim_date cd ON c.created_date = cd.full_date
LEFT JOIN dim_date cl ON c.closed_date = cl.full_date;
CREATE TEMP TABLE load_check (passed INTEGER NOT NULL CHECK(passed = 1));
INSERT INTO load_check SELECT
    (SELECT COUNT(*) FROM opportunities_clean) = (SELECT COUNT(*) FROM fact_opportunities)
    AND NOT EXISTS (
      SELECT 1 FROM fact_opportunities f
      JOIN opportunities_clean c USING(opportunity_id)
      JOIN dim_stage st USING(stage_key)
      LEFT JOIN dim_date cl ON f.closed_date_key = cl.date_key
      WHERE c.closed_date IS NOT cl.full_date
      OR st.is_closed <> (f.closed_date_key IS NOT NULL)
    );
DROP TABLE load_check;
COMMIT;
