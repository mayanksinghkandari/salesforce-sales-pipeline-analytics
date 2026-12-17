# SQLite snapshot

`manras_pipeline_raw.db` is a reproducible reconstruction from the synthetic seed, not the original development database. Despite its historical filename it contains raw, clean, fact and dimension tables.

Raw: 121 rows / INR 13,194,000. Clean: 120 opportunities / INR 13,116,000. Duplicate correction: INR 78,000.

Run `python rebuild.py` from the repository root to create a fresh database at `build/pipeline.db`. Existing build folders are protected from overwrite.
