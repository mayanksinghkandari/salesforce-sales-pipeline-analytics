# SQL validation results

A fresh temporary build was executed from the repository seed, clean and modeling scripts. All seven published CSVs matched the regenerated outputs byte-for-byte. Exploration, audit, performance and reconciliation scripts executed successfully.

| Check | Result |
|---|---|
| Raw records / distinct IDs | 121 / 120 |
| Raw value | INR 13,194,000 |
| Clean records / distinct IDs | 120 / 120 |
| Clean value | INR 13,116,000 |
| Excess duplicate value | INR 78,000 |
| Open / closed / won | 52 / 68 / 36 |
| Open / won value | INR 5,727,000 / INR 3,755,000 |
| Field mappings from clean to fact | 0 mismatches |
| SQLite integrity_check | ok |
| SQLite foreign_key_check | 0 violations |

The database distributed here is rebuilt from source; Power BI Desktop testing is separate.
