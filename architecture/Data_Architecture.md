# Data architecture

```mermaid
flowchart TD
    S["Synthetic CRM SQL seed: 121 rows"] --> R["SQLite opportunities_raw"]
    R --> A["Duplicate and data-quality audit"]
    A --> C["opportunities_clean: 120 unique opportunities"]
    C --> M["SQL fact and four dimensions"]
    M --> E["Five modeled CSVs"]
    R --> O["Raw audit CSV"]
    E --> Q["Power Query: local CSV imports"]
    O --> Q
    Q --> P["Power BI semantic model: 97 measures"]
    P --> D["Six dashboard pages"]
    P --> T["505-check regression suite"]
    R --> V["Raw-to-clean reconciliation: INR 78,000"]
    C --> V
```

The cleaned CSV is an additional staging export; it is not separately imported into Power BI. Seven CSVs are supplied, six are imported. The SQLite database is reconstructed from the synthetic seed. No live Salesforce connection or scheduled ingestion is implemented. Runtime results are author-reported; SQL reconstruction was independently checked.
