PRAGMA integrity_check;
PRAGMA foreign_key_check;
WITH raw AS (SELECT count(*) n,sum(amount_inr) v FROM opportunities_raw),
clean AS (SELECT count(*) n,sum(amount_inr) v FROM opportunities_clean)
SELECT raw.n-clean.n AS removed_rows,raw.v-clean.v AS removed_inr,clean.v AS clean_inr FROM raw,clean;
SELECT count(*) AS deals, sum(is_closed) AS closed, sum(is_won) AS won,
round(100.0*sum(is_won)/nullif(sum(is_closed),0),2) AS win_pct,
sum(amount_inr*(1-is_closed)) AS open_inr, sum(amount_inr*is_won) AS won_inr,
sum(amount_inr*(is_closed-is_won)) AS lost_inr
FROM fact_opportunities JOIN dim_stage USING(stage_key);
