# KPI Definitions

The following definitions and numerical baselines reconcile the analytical model with the previously verified SQLite outputs and report screenshots. Values apply before account, stage, source or date filtering. Deal values are presented in INR, not revenue.

| KPI | Definition | Baseline |
| --- | --- | ---: |
| Total / Unique Opportunities | Count / distinct count of opportunity IDs in the clean fact | 120 / 120 |
| Total Accounts | Distinct represented accounts | 27 |
| Total Sources | Distinct acquisition sources | 4 |
| Open / Closed Opportunities | Count grouped by closed flag | 52 / 68 |
| Won / Lost Opportunities | Won count / closed non-won count | 36 / 32 |
| Total Deal Value | Sum of clean fact amounts | ₹1,31,16,000 |
| Open Pipeline Value | Sum of open opportunity amounts | ₹57,27,000 |
| Closed Deal Value | Won plus lost deal value | ₹73,89,000 |
| Won Deal Value | Sum of Closed Won amounts | ₹37,55,000 |
| Lost Deal Value | Sum of Closed Lost amounts | ₹36,34,000 |
| Win Rate % | 36 ÷ 68 | 52.94% |
| Value Based Win Rate % | ₹37,55,000 ÷ ₹73,89,000 | 50.82% |
| Average Deal Value | Total clean deal value ÷ total opportunities | ₹1,09,300 |
| Average Open Deal Value | Open value ÷ open opportunities | ₹1,10,134.62 |
| Average Won Deal Value | Won value ÷ won opportunities | ₹1,04,305.56 |
| Average Lost Deal Value | Lost value ÷ lost opportunities | ₹1,13,562.50 |
| Average Sales Cycle Days | Mean creation-to-close elapsed days for closed deals | 12.38 days |
| Best Performing Source | Highest won value | Referral (₹13,77,000) |
| Top Performing Account | Highest won value | ACC-03 (₹4,45,000) |
| Top 10 Account Contribution % | Top 10 won value ÷ overall won value | 74.14% |
| Pareto Threshold % | Reference threshold on Pareto chart | 80% |
| Category A Accounts | Accounts needed to cross the 80% threshold, including crossing account | 12 |
| Raw Records / Clean Records | Original and retained record counts | 121 / 120 |
| Duplicate Financial Impact | Raw value less clean value | ₹78,000 |
| Data Retention Rate | Clean record count ÷ raw record count | 99.17% |
| Duplicate Record Rate | Excess raw records ÷ raw record count | 0.83% |
| Total Foreign Key Violations | Previously verified unmatched keys | 0 |
| Total Data Quality Issues | Remaining issues on the audit page | 0 |
| Overall Audit Status | Previously validated audit result | PASS |


These are snapshot benchmarks. The audit status covers data-quality rules only. The final author-supplied runtime result was 505/505 PASS; UI behavior and untested filter combinations remain separate checks.
