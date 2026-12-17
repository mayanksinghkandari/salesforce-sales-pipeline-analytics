-- Reference outputs for the 2026 dataset. Run on the rebuilt database.
SELECT source, COUNT(*) AS deals,COUNT(closed_date) AS closed,
       SUM(stage='Closed Won') AS wins,
       ROUND(100.0*SUM(stage='Closed Won')/NULLIF(COUNT(closed_date),0),2) AS win_pct,
       SUM(CASE WHEN stage='Closed Won' THEN amount_inr ELSE 0 END) AS won_inr,
       SUM(CASE WHEN stage='Closed Lost' THEN amount_inr ELSE 0 END) AS lost_inr,
       SUM(CASE WHEN closed_date IS NULL THEN amount_inr ELSE 0 END) AS open_inr
FROM opportunities_clean GROUP BY source ORDER BY won_inr DESC;

SELECT stage,COUNT(*) AS deals,SUM(amount_inr) AS open_inr,
       ROUND(100.0*SUM(amount_inr)/SUM(SUM(amount_inr)) OVER (),2) AS open_share_pct
FROM opportunities_clean WHERE closed_date IS NULL GROUP BY stage ORDER BY open_inr DESC;

SELECT substr(closed_date,1,7) AS month, COUNT(*) AS closed, SUM(stage='Closed Won') AS wins,
       SUM(CASE WHEN stage='Closed Won' THEN amount_inr ELSE 0 END) AS won_inr,
       ROUND(AVG(julianday(closed_date)-julianday(created_date)),2) AS cycle_days
FROM opportunities_clean WHERE closed_date IS NOT NULL GROUP BY month ORDER BY month;

WITH totals AS (
    SELECT account_id,SUM(CASE WHEN stage='Closed Won' THEN amount_inr ELSE 0 END) AS won
    FROM opportunities_clean GROUP BY account_id
), running AS (
    SELECT *, SUM(won) OVER (ORDER BY won DESC,account_id ROWS UNBOUNDED PRECEDING) - won AS prior,
        SUM(won) OVER () AS total FROM totals
)
SELECT CASE WHEN won=0 THEN 'C' WHEN 100*prior<80*total THEN 'A'
            WHEN 100*prior<95*total THEN 'B' ELSE 'C' END AS segment,
       COUNT(*) AS accounts,SUM(won) AS won_inr
FROM running GROUP BY segment ORDER BY segment;

SELECT source,COUNT(*) AS deals,SUM(amount_inr) AS negotiation_inr
FROM opportunities_clean WHERE stage='Negotiation' GROUP BY source ORDER BY negotiation_inr DESC;
SELECT account_id, SUM(amount_inr) AS won_inr FROM opportunities_clean
WHERE stage='Closed Won' GROUP BY account_id ORDER BY won_inr DESC,account_id LIMIT 10;
