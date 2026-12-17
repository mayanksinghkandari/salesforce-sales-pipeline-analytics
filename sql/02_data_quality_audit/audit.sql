-- Investigate conflicting records before deduplicating. This seed contains one exact repeat.
SELECT opportunity_id, count(*) AS copies, sum(amount_inr) AS recorded_inr,
 sum(amount_inr)-max(amount_inr) AS excess_if_identical
FROM opportunities_raw GROUP BY opportunity_id HAVING count(*)>1;
WITH versions AS (SELECT DISTINCT * FROM opportunities_raw)
SELECT opportunity_id, count(*) AS versions FROM versions GROUP BY opportunity_id HAVING count(*)>1;
SELECT * FROM opportunities_raw WHERE amount_inr < 0 OR amount_inr IS NULL
 OR created_date IS NULL OR closed_date < created_date
 OR (stage IN ('Closed Won','Closed Lost')) <> (closed_date IS NOT NULL);
