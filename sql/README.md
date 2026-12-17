# SQL execution guide

Requires SQLite with window-function support and Python 3 for the automated build.

## Automated build

From the repository root, run:

```sh
python rebuild.py
```

The script runs the seed, cleaning and star-schema scripts in order, validates data and writes `build/pipeline.db`, two opportunity CSVs and five modeled CSVs. Rename an existing `build/` directory before rebuilding. No external Python packages are required.

## Manual sequence

Use a fresh empty SQLite database:

1. `01_data_exploration/01_seed.sql`
2. `01_data_exploration/02_profile.sql` (read-only exploration)
3. `02_data_quality_audit/audit.sql` (raw audit)
4. `03_data_cleaning/clean.sql`
5. `04_data_modeling/star.sql`
6. `05_business_analysis/performance.sql`
7. `06_data_validation/reconcile.sql`

The seed is intended for a fresh database; do not run it against valuable existing tables. Modeling is a reference reconstruction for this synthetic snapshot.

Expected: 120 clean opportunities, 52 open, 68 closed, 36 won, 32 lost; clean INR 13,116,000; open INR 5,727,000; won INR 3,755,000; lost INR 3,634,000. Integrity check: `ok`; foreign-key check: no rows.
