# Power BI star schema

```mermaid
flowchart TB
    A["dim_account: 27 accounts"] -->|"account_key: 1 to many, active"| F["fact_opportunities: 120 opportunities"]
    S["dim_source: 4 sources"] -->|"source_key: 1 to many, active"| F
    G["dim_stage: 5 stages"] -->|"stage_key: 1 to many, active"| F
    D["dim_date: 365 dates"] -->|"date_key to created_date_key: active"| F
    D -.->|"date_key to closed_date_key: inactive"| F
    subgraph H["Disconnected from the sales star"]
      R["opportunities_raw: 121 audit rows"]
      B["dim_abc: A, B, C"]
      W["dim_reconciliation: waterfall stages"]
      M["_Measures: measure container"]
    end
```

All five business relationships filter from dimension to fact. Closing-date calculations use USERELATIONSHIP. Fact grain is one row per opportunity; opportunity_id is the identifier, amount_inr the deal value. There are nine business/helper tables. Internal auto-date/template tables are excluded from this count. No RLS roles are defined.

[Complete model dictionary](../documentation/Data_Model.md)
