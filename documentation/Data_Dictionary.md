# Data Dictionary

### 6.1 Data source and provenance

The source is a synthetic Salesforce-style CRM dataset distributed as a SQLite SQL seed script (`manras_pipeline_raw(1).sql`). It was created for learning and portfolio demonstration, not exported from a live Salesforce organisation. All monetary amounts are in Indian rupees (INR) and represent opportunity deal value, not necessarily recognised revenue or cash received.

| Data profile | Value |
| --- | ---: |
| Raw records | 121 |
| Distinct opportunity IDs | 120 |
| Duplicate records removed | 1 |
| Raw deal value | ₹1,31,94,000 |
| Duplicate excess value | ₹78,000 |
| Clean deal value | ₹1,31,16,000 |
| Open opportunities (no closing date) | 52 |
| Closed opportunities | 68 |
| Closing-date coverage | 11 Sep–6 Dec 2026 |
| Creation-date coverage | 1 Sep–19 Nov 2026 |

The original seed was checked by executing it in an in-memory SQLite database. Its duplicated opportunity, OPP-002, has two identical records valued at ₹78,000 each. Retaining one record reconciles the raw and clean totals.

### 6.2 SQLite database table inventory

| Table | Grain / purpose | Records |
| --- | --- | ---: |
| `opportunities_raw` | Original opportunity rows, including an intentional duplicate | 121 |
| `opportunities_clean` | One validated row per unique opportunity | 120 |
| `fact_opportunities` | One opportunity with dimension keys and deal amount | 120 |
| `dim_account` | One unique customer account | 27 |
| `dim_source` | One acquisition source | 4 |
| `dim_stage` | One defined CRM opportunity stage | 5 |
| `dim_date` | One calendar date in 2026 | 365 |

The star schema contains 120 fact rows and 401 dimension rows. Record counts for the transformed tables are based on the project's reported SQLite validation results. The Power BI model includes these five star-schema tables, the raw audit table and three disconnected helper/container tables. The clean staging table is not separately loaded into Power BI.

### 6.3 Raw and clean opportunity dictionary

The raw and clean datasets use the same business attributes. Cleaning removes duplicate rows and retains the original business meaning.

| Column | SQLite type | Business definition / validation |
| --- | --- | --- |
| `opportunity_id` | TEXT | Opportunity identifier (e.g., OPP-002); required, nonblank; unique after cleaning |
| `account_id` | TEXT | Customer account identifier (e.g., ACC-03); required |
| `source` | TEXT | Acquisition channel; Outbound, Partner, Referral or Web |
| `stage` | TEXT | Current opportunity stage; one of five defined stages |
| `amount_inr` | INTEGER | Opportunity value in INR; non-negative |
| `created_date` | TEXT | Required creation date, ISO format YYYY-MM-DD |
| `closed_date` | TEXT | Actual closing date, ISO format YYYY-MM-DD; nullable for open deals; not earlier than creation date |

### 6.4 Fact table — `fact_opportunities`

**Grain:** One record per opportunity. **Primary key:** `opportunity_id`.

| Column | SQLite type | Business definition / validation |
| --- | --- | --- |
| `opportunity_id` | TEXT | Unique, required and nonblank primary key |
| `account_key` | INTEGER | Required foreign key to `dim_account.account_key` |
| `source_key` | INTEGER | Required foreign key to `dim_source.source_key` |
| `stage_key` | INTEGER | Required foreign key to `dim_stage.stage_key` |
| `created_date_key` | INTEGER | Required YYYYMMDD foreign key to `dim_date.date_key` |
| `closed_date_key` | INTEGER | Nullable YYYYMMDD foreign key to `dim_date.date_key`; when present, not earlier than creation key |
| `amount_inr` | INTEGER | Required non-negative opportunity value in INR; additive across distinct opportunities |

### 6.5 Dimension tables

#### `dim_account`

| Column | SQLite type | Business definition |
| --- | --- | --- |
| `account_key` | INTEGER | Surrogate primary key |
| `account_id` | TEXT | Unique, nonblank business identifier, such as ACC-03 |

#### `dim_source`

| Column | SQLite type | Business definition |
| --- | --- | --- |
| `source_key` | INTEGER | Surrogate primary key |
| `source_name` | TEXT | Unique acquisition channel name |

| Source key | Source name |
| ---: | --- |
| 1 | Outbound |
| 2 | Partner |
| 3 | Referral |
| 4 | Web |

#### `dim_stage`

| Column | SQLite type | Business definition |
| --- | --- | --- |
| `stage_key` | INTEGER | Surrogate primary key |
| `stage_name` | TEXT | Unique CRM stage name |
| `stage_category` | TEXT | Open or Closed |
| `stage_order` | INTEGER | Unique display sequence |
| `is_closed` | INTEGER | 1 for closed stages; otherwise 0 |
| `is_won` | INTEGER | 1 for Closed Won; otherwise 0 |

| Stage order | Stage name | Category | is_closed | is_won |
| ---: | --- | --- | ---: | ---: |
| 1 | Qualification | Open | 0 | 0 |
| 2 | Proposal | Open | 0 | 0 |
| 3 | Negotiation | Open | 0 | 0 |
| 4 | Closed Won | Closed | 1 | 1 |
| 5 | Closed Lost | Closed | 1 | 0 |

#### `dim_date`

**Coverage:** 1 January–31 December 2026 (365 unique dates).

| Column | Logical type | Business definition |
| --- | --- | --- |
| `date_key` | Integer | Primary key in YYYYMMDD format |
| `full_date` | Date | Actual calendar date, stored as ISO text in SQLite and typed as Date in Power BI |
| `year` | Integer | Calendar year |
| `quarter` | Integer | Calendar quarter (1–4) |
| `quarter_name` | Text | Display label for calendar quarter |
| `month_number` | Integer | Calendar month (1–12) |
| `month_name` | Text | Month display name |
| `year_month` | Text | YYYY-MM reporting label; retain Text type in Power BI |
| `day_of_month` | Integer | Day within the month |
| `day_of_week` | Integer | Weekday index |
| `day_name` | Text | Weekday display name |
| `is_weekend` | Integer | Weekend indicator (1 = weekend, 0 = weekday) |

### 6.6 Data interpretation and validation rules

- Open opportunities must have no recorded closing date; these 52 null values are valid, not missing-data errors.
- Closed opportunities should have a closing date on or after their creation date.
- Closed Won and Closed Lost are mutually exclusive outcomes. Win rate uses closed opportunities as its denominator.
- Required foreign keys must resolve to a dimension record; the optional closing-date key is valid when null.
- Dates used for creation-based and closing-based reporting share the same calendar dimension.
- Distinct account counts must be recomputed at the reporting grain rather than added across categories.
- This dictionary documents the SQL reporting tables. Power BI-specific helper tables and their fields are documented in [Data_Model.md](Data_Model.md). The exact measure catalogue is a separate packaging step.
