# Project Overview

Mayank Singh Kandari built this project to answer two questions. Which open opportunities warrant follow-up, and can a reviewer reconcile the dashboard with the raw CRM export?

The synthetic dataset covers 120 unique opportunities, four lead sources and 27 accounts. SQLite preserves the input and builds a star schema. Power Query imports six CSVs. Six Power BI pages cover pipeline, source performance, monthly trends, account concentration and the audit trail.

Workflow: SQL seed → SQLite audit and cleaning → star schema → CSV exports → Power Query → DAX → six report pages.

The reproducible build starts from a SQL seed. It reconstructs the snapshot independently of the original development database.
