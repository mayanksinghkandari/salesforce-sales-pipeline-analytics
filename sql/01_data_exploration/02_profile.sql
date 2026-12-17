SELECT count(*) AS raw_rows,count(DISTINCT opportunity_id) AS unique_ids,
 min(created_date) AS first_created,max(created_date) AS last_created,max(closed_date) AS last_closed
FROM opportunities_raw;
SELECT stage,source,count(*) AS records FROM opportunities_raw GROUP BY stage,source ORDER BY stage,source;
