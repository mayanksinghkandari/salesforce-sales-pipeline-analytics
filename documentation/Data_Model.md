# Data Model

The central fact connects to account, source, stage and date dimensions as detailed below.

### 9.1 Model census

| Item | Report model count |
| --- | ---: |
| Tables | 9 |
| Business relationships | 5 |
| Active business relationships | 4 |
| Inactive business relationships | 1 |
| Explicit DAX measures | 97 |
| Measures in `_Measures` | 88 |
| Measures in `fact_opportunities` | 7 |
| Measures in `dim_abc` | 2 |
| Data columns shown across the nine tables | 40 |
| Model roles | 0 |
| Perspectives | 0 |
| Model expressions / functions (separate model objects) | 0 / 0 |

The 97 measures include KPI calculations, card wrappers, formatting and audit logic. The model has no declared row-level security roles.

**Internal calendars.** The embedded metadata also contains a private date template and two hidden local date tables linked to the creation and closing dates of `opportunities_raw`. Including those objects gives 12 tables and 7 relationships. The raw table remains independent of the sales star. The table counts below use the nine tables shown in Model View.

### 9.2 Complete table and measure inventory

| Table | Role | Columns | Measures | Rows / coverage |
| --- | --- | ---: | ---: | --- |
| `fact_opportunities` | Clean analytical fact | 7 | 7 | 120 |
| `dim_account` | Connected account dimension | 2 | 0 | 27 |
| `dim_source` | Connected source dimension | 2 | 0 | 4 |
| `dim_stage` | Connected stage dimension | 6 | 0 | 5 |
| `dim_date` | Connected role-playing calendar | 12 | 0 | 365 |
| `opportunities_raw` | Raw audit table outside the sales star | 7 | 0 | 121 |
| `_Measures` | Disconnected measure container | 1 | 88 | 1 placeholder row |
| `dim_abc` | Disconnected ABC classification axis | 1 | 2 | 3 categories (A, B, C) |
| `dim_reconciliation` | Disconnected reconciliation/waterfall axis | 2 | 0 | 3 stages |
| **Total** | | **40** | **97** | |

The 521 rows previously documented for the five star-schema CSV exports remain correct: 120 fact rows plus 401 dimension rows. The original audit CSV adds 121 raw rows; helper tables are not part of that five-file export. Do not count raw and clean opportunity records together when producing sales KPIs. `opportunities_clean` is a SQLite staging table, not a tenth imported Power BI table.

### 9.3 Complete Power BI field list

The field inventory covers the nine report tables. The PBIX data and column metadata confirm their names and counts. Section 6 defines the business fields.

| Table | Columns |
| --- | --- |
| `_Measures` | `Placeholder` |
| `dim_abc` | `ABC Category` |
| `dim_account` | `account_id`, `account_key` |
| `dim_date` | `date_key`, `day_name`, `day_of_month`, `day_of_week`, `full_date`, `is_weekend`, `month_name`, `month_number`, `quarter`, `quarter_name`, `year`, `year_month` |
| `dim_reconciliation` | `Reconciliation Stage`, `Sort Order` |
| `dim_source` | `source_key`, `source_name` |
| `dim_stage` | `is_closed`, `is_won`, `stage_category`, `stage_key`, `stage_name`, `stage_order` |
| `fact_opportunities` | `account_key`, `amount_inr`, `closed_date_key`, `created_date_key`, `opportunity_id`, `source_key`, `stage_key` |
| `opportunities_raw` | `account_id`, `amount_inr`, `closed_date`, `created_date`, `opportunity_id`, `source`, `stage` |

#### Disconnected table dictionary

| Table / field | Purpose |
| --- | --- |
| `_Measures[Placeholder]` | Technical container field, hidden in report view; it is not a business measure. |
| `dim_abc[ABC Category]` | Category label for segmentation visuals. Category assignment and aggregation are driven by measures rather than a physical relationship to the fact. |
| `dim_reconciliation[Reconciliation Stage]` | Waterfall/category axis for raw value, duplicate adjustment and reconciled total. |
| `dim_reconciliation[Sort Order]` | Numeric order 1–3. The saved axis has no model-level Sort by column assignment. |
| `opportunities_raw` business columns | Original opportunity values and dates for investigating duplicate records and calculating the raw-to-clean adjustment. Same seven business attributes as the SQLite raw table, with typed dates in the report. |


### 9.4 Power BI relationship configuration

| Dimension key | Fact foreign key | Cardinality | Cross-filter direction | Status |
| --- | --- | --- | --- | --- |
| `dim_account[account_key]` | `fact_opportunities[account_key]` | 1:* | Single (dimension to fact) | Active |
| `dim_source[source_key]` | `fact_opportunities[source_key]` | 1:* | Single (dimension to fact) | Active |
| `dim_stage[stage_key]` | `fact_opportunities[stage_key]` | 1:* | Single (dimension to fact) | Active |
| `dim_date[date_key]` | `fact_opportunities[created_date_key]` | 1:* | Single (dimension to fact) | Active |
| `dim_date[date_key]` | `fact_opportunities[closed_date_key]` | 1:* | Single (dimension to fact) | Inactive |

Creation-date reporting uses the active calendar relationship. Closing-date measures use `USERELATIONSHIP()` within `CALCULATE()` to activate the closing-date relationship for the relevant calculation. This separates opportunity generation from sales outcomes while maintaining a shared calendar.


### 9.5 Report-facing model hygiene

The fact foreign keys, connected dimension keys and `_Measures[Placeholder]` are hidden. The fact amount uses fixed decimal storage and sums by default. Relationship keys use whole numbers without default summation.

The calendar contains 365 dates. Its model category is Time and `full_date` is its date key for time intelligence. The integer `date_key` handles relationships. The `year_month` column is text. Model sort mappings pair `month_name` with `month_number`, `quarter_name` with `quarter`, `day_name` with `day_of_week` and `stage_name` with `stage_order`.
