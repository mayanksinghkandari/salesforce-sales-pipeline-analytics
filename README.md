# Salesforce Sales Pipeline Analytics

**SQL · SQLite · Power Query · DAX · Power BI**  
By [Mayank Singh Kandari](https://github.com/mayanksinghkandari)

An end-to-end analytics portfolio project that turns synthetic CRM opportunity records into a validated sales reporting model and six interactive Power BI pages.

The project answers three practical questions: **Where is revenue concentrated? Which sources and stages need attention? Can the reported numbers be trusted?**

> **Dataset:** Synthetic Salesforce-style CRM data, September–December 2026. This is an independent learning project, with no live Salesforce integration or actual customer data.

**Repository status:** Packaging in progress. The folder structure and this overview are available. SQL scripts, seven CSV datasets, the rebuilt SQLite database and SQL validation evidence are now available. The supplied PBIX is now available; ten author-supplied screenshots are now available; detailed DAX evidence is being added in subsequent steps. The project results below describe the tested local project.

## Results at a glance

| Metric | Result |
|---|---:|
| Raw records → clean opportunities | 121 → 120 |
| Customer accounts / lead sources / stages | 27 / 4 / 5 |
| Total deal value | ₹13,116,000 |
| Won deal value | ₹3,755,000 |
| Open pipeline value | ₹5,727,000 |
| Won / lost / open opportunities | 36 / 32 / 52 |
| Win rate — won ÷ closed | 52.94% |
| Average closed sales cycle | 12.38 days |
| Duplicate overstatement corrected | ₹78,000 |
| Power BI model | 9 business/helper tables, 5 business relationships |
| DAX / report pages | 97 measures / 6 visible pages |

## Business questions

- How much pipeline is open, and how is it distributed across sales stages?
- Which acquisition sources contribute the most wins and deal value?
- How do monthly sales outcomes and sales-cycle duration change?
- How concentrated is won value across customer accounts?
- Do duplicate records, invalid dates or unmatched keys affect reported KPIs?

## Workflow

```mermaid
flowchart LR
    A["Synthetic CRM SQL seed"] --> B["SQLite profiling and quality checks"]
    B --> C["Deduplication and reconciliation"]
    C --> D["Fact and dimension tables"]
    D --> E["CSV exports and Power Query"]
    E --> F["Power BI model and DAX"]
    F --> G["Six report pages"]
    F --> H["Runtime regression tests"]
```

**Data preparation:** Retain the original audit data, investigate OPP-002, remove its identical duplicate and reconcile record counts and amounts.

**Modeling:** Build a central `fact_opportunities` table connected to account, source, stage and date dimensions. Four business relationships are active; the closing-date relationship is inactive and used by the relevant DAX measures. Disconnected helpers support ABC segmentation, reconciliation and measure organization.

**Analytics:** Define pipeline KPIs, source performance, closing-date metrics, month-over-month growth, account ranking, cumulative contribution and ABC classification.

**Validation:** Compare source and modeled data, check key integrity, test DAX across filter contexts, then verify report behavior in Power BI Desktop.

## Dashboard pages

| Page | Main purpose |
|---|---|
| Executive Overview | Summary KPIs, monthly won value, stage distribution and leading accounts |
| Sales Pipeline Analysis | Open pipeline by stage/source, deal outcomes and opportunity detail |
| Source Performance | Win rates, source contribution, sales-cycle duration and comparison matrix |
| Sales Trends | Created vs. closed opportunities, monthly results, growth and cumulative won value |
| Account Intelligence | Account performance, selected-context Pareto analysis and ABC segmentation |
| Data Quality & Audit | Duplicate investigation, remaining data-quality issues and financial reconciliation |

See the [six-page screenshot gallery](dashboards/README.md) and [four validation screenshots](testing/screenshots/README.md). The pipeline preview is Web-filtered; captions document remaining visible UI issues.

![Executive Overview](dashboards/01_executive_overview.webp)

## Findings and recommended actions

- **Negotiation holds 46.15% of open pipeline:** 24 opportunities worth ₹2,643,000. Review stalled negotiations and next actions before treating all open value as equally likely to close.
- **Referral leads won value:** ₹1,377,000 with a 63.16% win rate. Web has a similar 62.50% win rate and the largest open pipeline, ₹2,042,000. Compare lead quality using additional observations before reallocating resources.
- **Won value is concentrated:** 12 of 27 accounts contribute 82.50%; the top ten contribute 74.14%. Prioritize retention and relationship coverage for leading accounts.
- **Partner losses deserve investigation:** 13 lost deals total ₹1,443,000. Collect loss reasons before attributing outcomes to the acquisition channel.
- **Duplicate removal corrected ₹78,000 of overstatement:** preserve raw records and repeat reconciliation on each refresh.

These findings describe a small synthetic snapshot and do not establish causal effects.

## Testing and evidence

The author supplied a final Power BI Desktop regression result of:

```text
Status: PASS
Measures referenced: 97
Expected checks: 505
Actual checks: 505
Mismatches: 0
```

The suite initially reported 45 mismatches. Corrections addressed global audit scope, per-opportunity duplicate aggregation, selected-account ABC calculations and numeric comparison precision. Later Pareto changes were followed by another successful regression run.

- Six imported tables were independently compared with their CSV snapshots.
- All 97 exact saved measure expressions were extracted from the supplied native PBIX.
- Targeted ABC, Pareto and global audit outputs were reviewed across account/source selections.
- Save/reopen, successful refresh and final UI verification were confirmed by the author.
- Three currency-average comparisons allow an absolute tolerance of ₹0.0001. Other comparisons use strict equality on the suite's formatted values, preserving blank-versus-zero distinctions.

**Evidence boundary:** 505/505 means the defined checks passed. It does not establish correctness for every possible filter combination. The native model was inspected offline; subsequent UI corrections were author-confirmed and have not been independently re-inspected. Detailed test files will be added to [testing/](testing/).

## Repository organization

| Folder | Contents |
|---|---|
| [data/](data/) | Raw, cleaned and modeled synthetic CSVs |
| [database/](database/) | Reproducible SQLite database |
| [sql/](sql/) | Exploration, quality audit, cleaning, modeling, business analysis and validation |
| [powerbi/](powerbi/) | Final native report and Power Query definitions |
| [dax/](dax/) | Exact saved measure catalogue |
| [dashboards/](dashboards/) | Final page screenshots |
| [documentation/](documentation/) | Requirements, dictionaries, KPI definitions, findings and limitations |
| [architecture/](architecture/) | Data flow and star-schema diagrams |
| [testing/](testing/) | Regression queries and validation evidence |

## Running the project

The SQL and data pipeline is runnable now. See the [SQL execution guide](sql/README.md) and [SQL validation results](testing/SQL_Validation_Results.md).

```sh
python rebuild.py
```

This creates a fresh `build/` folder and protects existing builds from overwrite. Download the [native Power BI report](powerbi/Salesforce_Sales_Pipeline_Analytics.pbix) and read its [setup and verification notes](powerbi/README.md). The full workflow is:

1. Rebuild the synthetic dataset in SQLite using the supplied seed and modeling scripts.
2. Export or use the validated CSV snapshot.
3. Open the final native report in Power BI Desktop and configure the local CSV source paths.
4. Refresh, confirm the audit totals and run the corrected regression query in DAX Query View.
5. Test report navigation, slicers and reset controls.

SQL commands are documented in the execution guide. The uploaded PBIX is byte-identical to the previously inspected copy; later UI corrections are not independently evidenced by this attachment.

## Limitations

- Data covers a synthetic 2026 snapshot. Opportunities were created through 19 November and closed through 6 December; **December is a partial month**.
- Closed-deal sales cycles exclude opportunities still open.
- Current opportunity stages do not provide stage-transition history or conversion timing.
- Acquisition costs and margins are absent, so channel ROI and profitability cannot be calculated.
- ABC classification includes the account that crosses the prior cumulative threshold; zero-won-value accounts belong to Category C.
- Refresh currently uses local CSV files. Automated ingestion, incremental refresh and production access controls are outside this project's scope.

## Author and license

**Mayank Singh Kandari** — BCA student building a data analytics portfolio.  
[GitHub profile](https://github.com/mayanksinghkandari)

Licensed under the [MIT License](LICENSE).
