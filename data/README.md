# Synthetic CRM datasets

| Folder | Snapshot |
|---|---|
| raw | 121 rows; OPP-002 intentionally occurs twice |
| cleaned | 120 unique opportunity rows |
| modeled | fact_opportunities 120; dim_account 27; dim_source 4; dim_stage 5; dim_date 365 |

Amounts are INR. Blank closing dates/keys identify open opportunities. The raw duplicate is retained for audit evidence. Data is synthetic and has no live Salesforce connection.

Seven CSV files were compared byte-for-byte with a fresh `python rebuild.py` output. The calendar covers 2026; December activity is partial. See [SQL execution guide](../sql/README.md).
