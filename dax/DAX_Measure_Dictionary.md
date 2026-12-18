# DAX Measure Dictionary

97 exact saved expressions extracted offline from the uploaded native PBIX. Source SHA-256: `2aa559b3003808784bbc8d06ce5b25ad64be57444b36aec2b263f97b4e58e5d5`. Extraction verifies saved text, not execution of every formula. The author reported 505/505 runtime checks passing.

## ABC Account Count

Home table: `_Measures`  
Format: `0`

```dax
ABC Account Count =
VAR AccountTable =
    ADDCOLUMNS(
        VALUES(dim_account[account_id]),
        "@Category", [Account ABC Category Logic]
    )

VAR SelectedCategories =
    VALUES(dim_abc[ABC Category])

RETURN
    COALESCE(
        COUNTROWS(
            FILTER(
                AccountTable,
                [@Category] IN SelectedCategories
            )
        ),
        0
    )
```

## ABC Category Background Color

Home table: `dim_abc`  
Format: `(default)`

```dax
ABC Category Background Color =
SWITCH(
    [Account ABC Category],
    "A", "#DCFCE7",
    "B", "#FEF3C7",
    "C", "#E2E8F0",
    BLANK()
)
```

## ABC Won Deal Value

Home table: `_Measures`  
Format: `"₹"\ #,0.00;#,0.00\ -"₹";"₹"\ #,0.00`

```dax
ABC Won Deal Value =
VAR AccountTable =
    ADDCOLUMNS(
        VALUES(dim_account[account_id]),
        "@Category", [Account ABC Category Logic],
        "@WonValue", COALESCE([Won Deal Value], 0)
    )

VAR SelectedCategories =
    VALUES(dim_abc[ABC Category])

RETURN
    COALESCE(
        SUMX(
            FILTER(
                AccountTable,
                [@Category] IN SelectedCategories
            ),
            [@WonValue]
        ),
        0
    )
```

## ABC Won Value Contribution %

Home table: `_Measures`  
Format: `0.00%;-0.00%;0.00%`

```dax
ABC Won Value Contribution % =
DIVIDE(
    [ABC Won Deal Value],
    CALCULATE(
        [Won Deal Value],
        REMOVEFILTERS(dim_abc)
    )
)
```

## Account ABC Category

Home table: `_Measures`  
Format: `(default)`

```dax
Account ABC Category =
IF(
    ISINSCOPE(dim_account[account_id]),
    [Account ABC Category Logic],
    BLANK()
)
```

## Account ABC Category Logic

Home table: `_Measures`  
Format: `(default)`

```dax
Account ABC Category Logic =
VAR CurrentAccount =
    SELECTEDVALUE(dim_account[account_id])

VAR CurrentValue =
    COALESCE([Won Deal Value], 0)

VAR AccountTable =
    ADDCOLUMNS(
        ALLSELECTED(dim_account[account_id]),
        "@WonValue", COALESCE([Won Deal Value], 0)
    )

VAR PreviousValue =
    SUMX(
        FILTER(
            AccountTable,
            [@WonValue] > CurrentValue
                ||
            (
                [@WonValue] = CurrentValue
                    &&
                dim_account[account_id] < CurrentAccount
            )
        ),
        [@WonValue]
    )

VAR TotalWonValue =
    SUMX(
        AccountTable,
        [@WonValue]
    )

VAR PreviousPct =
    DIVIDE(PreviousValue, TotalWonValue, 0)

RETURN
    IF(
        NOT HASONEVALUE(dim_account[account_id]),
        BLANK(),
        SWITCH(
            TRUE(),
            CurrentValue = 0, "C",
            PreviousPct < 0.80, "A",
            PreviousPct < 0.95, "B",
            "C"
        )
    )
```

## Account Performance Rank

Home table: `_Measures`  
Format: `0`

```dax
Account Performance Rank =
IF(
    ISINSCOPE(dim_account[account_id]),
    RANKX(
        ALL(dim_account[account_id]),
        COALESCE([Won Deal Value], 0),
        ,
        DESC,
        DENSE
    )
)
```

## Account Sequential Rank

Home table: `_Measures`  
Format: `0`

```dax
Account Sequential Rank =
VAR CurrentAccount =
    SELECTEDVALUE(dim_account[account_id])

VAR CurrentValue =
    COALESCE([Won Deal Value], 0)

VAR AccountTable =
    ADDCOLUMNS(
        ALLSELECTED(dim_account[account_id]),
        "@WonValue", COALESCE([Won Deal Value], 0)
    )

RETURN
    IF(
        ISINSCOPE(dim_account[account_id]),
        1 +
        COUNTROWS(
            FILTER(
                AccountTable,
                [@WonValue] > CurrentValue
                    ||
                (
                    [@WonValue] = CurrentValue
                    &&
                    dim_account[account_id] < CurrentAccount
                )
            )
        )
    )
```

## Account Won Value Contribution %

Home table: `_Measures`  
Format: `0.00%;-0.00%;0.00%`

```dax
Account Won Value Contribution % =
DIVIDE(
    [Won Deal Value],
    CALCULATE(
        [Won Deal Value],
        ALLSELECTED(dim_account[account_id])
    )
)
```

## Audit Status Color

Home table: `_Measures`  
Format: `(default)`

```dax
Audit Status Color =
SWITCH(
    [Overall Audit Status],
    "PASS", "#15803D",
    "FAIL", "#B91C1C",
    "#64748B"
)
```

## Average Deal Value

Home table: `_Measures`  
Format: `"₹"#,0.00;#,0.00\ -"₹";"₹"#,0.00`

```dax
Average Deal Value =
AVERAGE(fact_opportunities[amount_inr])
```

## Average Lost Deal Value

Home table: `_Measures`  
Format: `"₹"\ #,0.00;#,0.00\ -"₹";"₹"\ #,0.00`

```dax
Average Lost Deal Value =
DIVIDE(
    [Lost Deal Value],
    [Lost Opportunities]
)
```

## Average Lost Sales Cycle Days

Home table: `_Measures`  
Format: `(default)`

```dax
Average Lost Sales Cycle Days =
CALCULATE(
    [Average Sales Cycle Days],
    dim_stage[is_closed] = 1,
    dim_stage[is_won] = 0
)
```

## Average Open Deal Value

Home table: `_Measures`  
Format: `"₹"\ #,0.00;#,0.00\ -"₹";"₹"\ #,0.00`

```dax
Average Open Deal Value =
DIVIDE(
    [Open Pipeline Value],
    [Open Opportunities]
)
```

## Average Sales Cycle Days

Home table: `_Measures`  
Format: `(default)`

```dax
Average Sales Cycle Days =
AVERAGEX(
    FILTER(
        fact_opportunities,
        NOT ISBLANK(fact_opportunities[closed_date_key])
    ),
    VAR CreatedDate =
        RELATED(dim_date[full_date])
    VAR ClosedDate =
        LOOKUPVALUE(
            dim_date[full_date],
            dim_date[date_key],
            fact_opportunities[closed_date_key]
        )
    RETURN
        DATEDIFF(CreatedDate, ClosedDate, DAY)
)
```

## Average Sales Cycle Days by Close Date

Home table: `_Measures`  
Format: `0.00`

```dax
Average Sales Cycle Days by Close Date =
CALCULATE(
    AVERAGEX(
        FILTER(
            fact_opportunities,
            NOT ISBLANK(fact_opportunities[closed_date_key])
        ),
        VAR CreatedDate =
            LOOKUPVALUE(
                dim_date[full_date],
                dim_date[date_key],
                fact_opportunities[created_date_key]
            )
        VAR ClosedDate =
            LOOKUPVALUE(
                dim_date[full_date],
                dim_date[date_key],
                fact_opportunities[closed_date_key]
            )
        RETURN
            DATEDIFF(CreatedDate, ClosedDate, DAY)
    ),
    USERELATIONSHIP(
        fact_opportunities[closed_date_key],
        dim_date[date_key]
    )
)
```

## Average Won Deal Value

Home table: `_Measures`  
Format: `"₹"\ #,0.00;#,0.00\ -"₹";"₹"\ #,0.00`

```dax
Average Won Deal Value =
DIVIDE(
    [Won Deal Value],
    [Won Opportunities]
)
```

## Average Won Deal Value by Close Date

Home table: `_Measures`  
Format: `"₹"\ #,0.00;#,0.00\ -"₹";"₹"\ #,0.00`

```dax
Average Won Deal Value by Close Date =
DIVIDE(
    [Won Deal Value by Close Date],
    [Won Opportunities by Close Date]
)
```

## Average Won Sales Cycle Days

Home table: `_Measures`  
Format: `(default)`

```dax
Average Won Sales Cycle Days =
CALCULATE(
    [Average Sales Cycle Days],
    dim_stage[is_won] = 1
)
```

## Best Performing Source

Home table: `_Measures`  
Format: `(default)`

```dax
Best Performing Source =
VAR TopSource =
    TOPN(
        1,
        ADDCOLUMNS(
            VALUES(dim_source[source_name]),
            "@WonValue", [Won Deal Value]
        ),
        [@WonValue], DESC,
        dim_source[source_name], ASC
    )
RETURN
    CONCATENATEX(
        TopSource,
        dim_source[source_name],
        ", "
    )
```

## Category A Accounts

Home table: `dim_abc`  
Format: `0`

```dax
Category A Accounts =
CALCULATE(
    [ABC Account Count],
    'dim_abc'[ABC Category] = "A"
)
```

## Clean Deal Value

Home table: `fact_opportunities`  
Format: `\$#,0.###############;(\$#,0.###############);\$#,0.###############`

```dax
Clean Deal Value =
CALCULATE(
    SUM('fact_opportunities'[amount_inr]),
    REMOVEFILTERS()
)
```

## Clean Records

Home table: `fact_opportunities`  
Format: `0`

```dax
Clean Records =
CALCULATE(
    COUNTROWS('fact_opportunities'),
    REMOVEFILTERS()
)
```

## Clean Unique Opportunities

Home table: `_Measures`  
Format: `0`

```dax
Clean Unique Opportunities =
DISTINCTCOUNT(fact_opportunities[opportunity_id])
```

## Closed Deal Value

Home table: `_Measures`  
Format: `"₹"\ #,0.00;#,0.00\ -"₹";"₹"\ #,0.00`

```dax
Closed Deal Value =
[Won Deal Value] + [Lost Deal Value]
```

## Closed Deals Missing Closing Date

Home table: `_Measures`  
Format: `0`

```dax
Closed Deals Missing Closing Date =
COALESCE(
    COUNTROWS(
        FILTER(
            fact_opportunities,
            RELATED(dim_stage[is_closed]) = 1
            && ISBLANK(fact_opportunities[closed_date_key])
        )
    ),
    0
)
```

## Closed Opportunities

Home table: `_Measures`  
Format: `0`

```dax
Closed Opportunities =
CALCULATE(
    [Total Opportunities],
    dim_stage[is_closed] = 1
)
```

## Closed Opportunities Card

Home table: `_Measures`  
Format: `0`

```dax
Closed Opportunities Card =
COALESCE(
    [Closed Opportunities],
    0
)
```

## Cumulative Account %

Home table: `_Measures`  
Format: `0.00%;-0.00%;0.00%`

```dax
Cumulative Account % =
DIVIDE(
    [Account Sequential Rank],
    CALCULATE(
        DISTINCTCOUNT(dim_account[account_id]),
        REMOVEFILTERS(dim_account)
    )
)
```

## Cumulative Account Won Value

Home table: `_Measures`  
Format: `"₹"\ #,0.00;#,0.00\ -"₹";"₹"\ #,0.00`

```dax
Cumulative Account Won Value =
VAR CurrentRank =
    [Account Sequential Rank]

VAR AccountTable =
    ADDCOLUMNS(
        ALLSELECTED(dim_account[account_id]),
        "@WonValue", COALESCE([Won Deal Value], 0)
    )

RETURN
    IF(
        ISINSCOPE(dim_account[account_id]),
        SUMX(
            TOPN(
                CurrentRank,
                AccountTable,
                [@WonValue], DESC,
                dim_account[account_id], ASC
            ),
            [@WonValue]
        )
    )
```

## Cumulative Account Won Value %

Home table: `_Measures`  
Format: `0.00%;-0.00%;0.00%`

```dax
Cumulative Account Won Value % =
DIVIDE(
    [Cumulative Account Won Value],
    CALCULATE(
        [Won Deal Value],
        ALLSELECTED(dim_account)
    )
)
```

## Cumulative Win Rate %

Home table: `_Measures`  
Format: `0.00%;-0.00%;0.00%`

```dax
Cumulative Win Rate % =
DIVIDE(
    [Cumulative Won Opportunities],
    CALCULATE(
        [Opportunities Closed by Date],
        DATESYTD(dim_date[full_date])
    )
)
```

## Cumulative Won Deal Value

Home table: `_Measures`  
Format: `"₹"\ #,0;#,0\ -"₹";"₹"\ #,0`

```dax
Cumulative Won Deal Value =
VAR CurrentDate =
    MAX(dim_date[full_date])
RETURN
    CALCULATE(
        [Won Deal Value by Close Date],
        FILTER(
            ALLSELECTED(dim_date),
            dim_date[full_date] <= CurrentDate
        )
    )
```

## Cumulative Won Opportunities

Home table: `_Measures`  
Format: `0`

```dax
Cumulative Won Opportunities =
CALCULATE(
    [Won Opportunities by Close Date],
    DATESYTD(dim_date[full_date])
)
```

## Data Retention Rate

Home table: `fact_opportunities`  
Format: `0.00%;-0.00%;0.00%`

```dax
Data Retention Rate =
DIVIDE(
    [Clean Records],
    [Raw Records]
)
```

## Duplicate Excess Value

Home table: `_Measures`  
Format: `"₹"\ #,0;#,0\ -"₹";"₹"\ #,0`

```dax
Duplicate Excess Value =
COALESCE(
    SUMX(
        VALUES('opportunities_raw'[opportunity_id]),
        VAR Occurrences =
            CALCULATE(
                COUNTROWS('opportunities_raw')
            )
        VAR RecordedValue =
            CALCULATE(
                SUM('opportunities_raw'[amount_inr])
            )
        VAR OriginalValue =
            CALCULATE(
                MAX('opportunities_raw'[amount_inr])
            )
        RETURN
            IF(
                Occurrences > 1,
                RecordedValue - OriginalValue,
                0
            )
    ),
    0
)
```

## Duplicate Financial Impact

Home table: `fact_opportunities`  
Format: `"₹"\ #,0.00;#,0.00\ -"₹";"₹"\ #,0.00`

```dax
Duplicate Financial Impact =
[Raw Deal Value] - [Clean Deal Value]
```

## Duplicate Record Rate

Home table: `fact_opportunities`  
Format: `0.00%;-0.00%;0.00%`

```dax
Duplicate Record Rate =
DIVIDE(
    [Duplicate Records Removed],
    [Raw Records]
)
```

## Duplicate Records Removed

Home table: `fact_opportunities`  
Format: `0`

```dax
Duplicate Records Removed =
[Raw Records] - [Clean Records]
```

## Excess Duplicate Records

Home table: `_Measures`  
Format: `#,0`

```dax
Excess Duplicate Records =
COALESCE(
    SUMX(
        VALUES('opportunities_raw'[opportunity_id]),
        VAR Occurrences =
            CALCULATE(
                COUNTROWS('opportunities_raw')
            )
        RETURN
            MAX(Occurrences - 1, 0)
    ),
    0
)
```

## Financial Reconciliation Value

Home table: `_Measures`  
Format: `"₹"\ #,0.00;#,0.00\ -"₹";"₹"\ #,0.00`

```dax
Financial Reconciliation Value =
SWITCH(
    SELECTEDVALUE(
        dim_reconciliation[Reconciliation Stage]
    ),
    "Raw Deal Value", [Raw Deal Value],
    "Duplicate Adjustment", -[Duplicate Financial Impact],
    BLANK()
)
```

## Invalid Date Sequence

Home table: `_Measures`  
Format: `0`

```dax
Invalid Date Sequence =
COALESCE(
    COUNTROWS(
        FILTER(
            fact_opportunities,
            NOT ISBLANK(fact_opportunities[closed_date_key])
            && fact_opportunities[closed_date_key]
                < fact_opportunities[created_date_key]
        )
    ),
    0
)
```

## Lost Deal Value

Home table: `_Measures`  
Format: `"₹"\ #,0.00;#,0.00\ -"₹";"₹"\ #,0.00`

```dax
Lost Deal Value =
CALCULATE(
    [Total Deal Value],
    dim_stage[is_closed] = 1,
    dim_stage[is_won] = 0
)
```

## Lost Deal Value by Close Date

Home table: `_Measures`  
Format: `"₹"\ #,0;#,0\ -"₹";"₹"\ #,0`

```dax
Lost Deal Value by Close Date =
CALCULATE(
    [Lost Deal Value],
    USERELATIONSHIP(
        fact_opportunities[closed_date_key],
        dim_date[date_key]
    )
)
```

## Lost Opportunities

Home table: `_Measures`  
Format: `0`

```dax
Lost Opportunities =
CALCULATE(
    [Total Opportunities],
    dim_stage[is_closed] = 1,
    dim_stage[is_won] = 0
)
```

## Lost Opportunities Card

Home table: `_Measures`  
Format: `0`

```dax
Lost Opportunities Card =
COALESCE(
    [Lost Opportunities],
    0
)
```

## Lost Opportunities by Close Date

Home table: `_Measures`  
Format: `0`

```dax
Lost Opportunities by Close Date =
CALCULATE(
    [Lost Opportunities],
    USERELATIONSHIP(
        fact_opportunities[closed_date_key],
        dim_date[date_key]
    )
)
```

## Maximum Sales Cycle Days

Home table: `_Measures`  
Format: `0`

```dax
Maximum Sales Cycle Days =
MAXX(
    FILTER(
        fact_opportunities,
        NOT ISBLANK(fact_opportunities[closed_date_key])
    ),
    DATEDIFF(
        RELATED(dim_date[full_date]),
        LOOKUPVALUE(
            dim_date[full_date],
            dim_date[date_key],
            fact_opportunities[closed_date_key]
        ),
        DAY
    )
)
```

## Minimum Sales Cycle Days

Home table: `_Measures`  
Format: `0`

```dax
Minimum Sales Cycle Days =
MINX(
    FILTER(
        fact_opportunities,
        NOT ISBLANK(fact_opportunities[closed_date_key])
    ),
    DATEDIFF(
        RELATED(dim_date[full_date]),
        LOOKUPVALUE(
            dim_date[full_date],
            dim_date[date_key],
            fact_opportunities[closed_date_key]
        ),
        DAY
    )
)
```

## Missing Mandatory Fields

Home table: `_Measures`  
Format: `0`

```dax
Missing Mandatory Fields =
COALESCE(
    COUNTROWS(
        FILTER(
            fact_opportunities,
            ISBLANK(fact_opportunities[opportunity_id])
            || TRIM(fact_opportunities[opportunity_id]) = ""
            || ISBLANK(fact_opportunities[account_key])
            || ISBLANK(fact_opportunities[source_key])
            || ISBLANK(fact_opportunities[stage_key])
            || ISBLANK(fact_opportunities[created_date_key])
            || ISBLANK(fact_opportunities[amount_inr])
        )
    ),
    0
)
```

## MoM Growth Color

Home table: `_Measures`  
Format: `(default)`

```dax
MoM Growth Color =
SWITCH(
    TRUE(),
    ISBLANK([MoM Won Value Growth %]), "#9CA3AF",
    [MoM Won Value Growth %] > 0, "#2E7D32",
    [MoM Won Value Growth %] < 0, "#D32F2F",
    "#9CA3AF"
)
```

## MoM Growth Matrix %

Home table: `_Measures`  
Format: `0.00%;-0.00%;0.00%`

```dax
MoM Growth Matrix % =
IF(
    ISINSCOPE(dim_date[year_month]),
    [MoM Won Value Growth %],
    BLANK()
)
```

## MoM Won Value Growth %

Home table: `_Measures`  
Format: `0.00%;-0.00%;0.00%`

```dax
MoM Won Value Growth % =
VAR CurrentValue =
    [Won Deal Value by Close Date]
VAR PreviousValue =
    [Previous Month Won Deal Value]
RETURN
    DIVIDE(
        CurrentValue - PreviousValue,
        PreviousValue
    )
```

## Negative Deal Values

Home table: `_Measures`  
Format: `0`

```dax
Negative Deal Values =
COALESCE(
    COUNTROWS(
        FILTER(
            fact_opportunities,
            fact_opportunities[amount_inr] < 0
        )
    ),
    0
)
```

## Open Deals With Closing Date

Home table: `_Measures`  
Format: `0`

```dax
Open Deals With Closing Date =
COALESCE(
    COUNTROWS(
        FILTER(
            fact_opportunities,
            RELATED(dim_stage[is_closed]) = 0
            && NOT ISBLANK(fact_opportunities[closed_date_key])
        )
    ),
    0
)
```

## Open Opportunities

Home table: `_Measures`  
Format: `0`

```dax
Open Opportunities =
CALCULATE(
    [Total Opportunities],
    dim_stage[is_closed] = 0
)
```

## Open Pipeline Value

Home table: `_Measures`  
Format: `"₹"\ #,0.00;#,0.00\ -"₹";"₹"\ #,0.00`

```dax
Open Pipeline Value =
COALESCE(
    CALCULATE(
        SUM(fact_opportunities[amount_inr]),
        KEEPFILTERS(dim_stage[is_closed] = 0)
    ),
    0
)
```

## Opportunities Closed by Date

Home table: `_Measures`  
Format: `0`

```dax
Opportunities Closed by Date =
CALCULATE(
    [Closed Opportunities],
    USERELATIONSHIP(
        fact_opportunities[closed_date_key],
        dim_date[date_key]
    )
)
```

## Opportunities Created

Home table: `_Measures`  
Format: `0`

```dax
Opportunities Created =
COALESCE([Total Opportunities], 0)
```

## Overall Audit Status

Home table: `_Measures`  
Format: `(default)`

```dax
Overall Audit Status =
IF(
    [Clean Records] > 0
        && [Total Data Quality Issues] = 0,
    "PASS",
    "FAIL"
)
```

## Pareto Threshold %

Home table: `_Measures`  
Format: `0%;-0%;0%`

```dax
Pareto Threshold % =0.80
```

## Previous Month Won Deal Value

Home table: `_Measures`  
Format: `"₹"\ #,0.00;#,0.00\ -"₹";"₹"\ #,0.00`

```dax
Previous Month Won Deal Value =
CALCULATE(
    [Won Deal Value by Close Date],
    DATEADD(
        dim_date[full_date],
        -1,
        MONTH
    )
)
```

## Raw Deal Value

Home table: `fact_opportunities`  
Format: `0`

```dax
Raw Deal Value =
CALCULATE(
    SUM('opportunities_raw'[amount_inr]),
    REMOVEFILTERS()
)
```

## Raw Duplicate Records

Home table: `_Measures`  
Format: `0`

```dax
Raw Duplicate Records =
[Raw Records] - [Raw Unique Opportunities]
```

## Raw Records

Home table: `_Measures`  
Format: `0`

```dax
Raw Records =
CALCULATE(
    COUNTROWS('opportunities_raw'),
    REMOVEFILTERS()
)
```

## Raw Unique Opportunities

Home table: `_Measures`  
Format: `0`

```dax
Raw Unique Opportunities =
DISTINCTCOUNT(opportunities_raw[opportunity_id])
```

## Record Occurrences

Home table: `_Measures`  
Format: `0`

```dax
Record Occurrences =
COUNTROWS(opportunities_raw)
```

## Recorded Deal Value

Home table: `_Measures`  
Format: `"₹"\ #,0;#,0\ -"₹";"₹"\ #,0`

```dax
Recorded Deal Value =
SUM(opportunities_raw[amount_inr])
```

## Referential Integrity Status

Home table: `_Measures`  
Format: `(default)`

```dax
Referential Integrity Status =
IF(
    [Total Foreign Key Violations] = 0
        && [Missing Mandatory Fields] = 0,
    "PASS",
    "FAIL"
)
```

## Remaining Duplicate Records

Home table: `_Measures`  
Format: `0`

```dax
Remaining Duplicate Records =
[Clean Records] - [Clean Unique Opportunities]
```

## Source Performance Rank

Home table: `_Measures`  
Format: `0`

```dax
Source Performance Rank =
IF(
    ISINSCOPE(dim_source[source_name]),
    RANKX(
        ALL(dim_source[source_name]),
        [Won Deal Value],
        ,
        DESC,
        DENSE
    )
)
```

## Source Won Value Contribution %

Home table: `_Measures`  
Format: `0.00%;-0.00%;0.00%`

```dax
Source Won Value Contribution % =
DIVIDE(
    [Won Deal Value],
    CALCULATE(
        [Won Deal Value],
        REMOVEFILTERS(dim_source)
    )
)
```

## Stage Background Color

Home table: `_Measures`  
Format: `(default)`

```dax
Stage Background Color =
SWITCH(
    SELECTEDVALUE(dim_stage[stage_name]),
    "Qualification", "#DBEAFE",
    "Proposal", "#BFDBFE",
    "Negotiation", "#FEF3C7",
    "Closed Won", "#DCFCE7",
    "Closed Lost", "#FEE2E2",
    "#FFFFFF"
)
```

## Stage Deal Value Contribution %

Home table: `_Measures`  
Format: `0.00%;-0.00%;0.00%`

```dax
Stage Deal Value Contribution % =
DIVIDE(
    [Total Deal Value],
    CALCULATE(
        [Total Deal Value],
        REMOVEFILTERS(dim_stage)
    )
)
```

## Top 10 Account Contribution %

Home table: `_Measures`  
Format: `0.00%;-0.00%;0.00%`

```dax
Top 10 Account Contribution % =
VAR AccountTable =
    ADDCOLUMNS(
        ALLSELECTED(dim_account[account_id]),
        "@WonValue", [Won Deal Value]
    )
VAR Top10Accounts =
    TOPN(
        10,
        AccountTable,
        [@WonValue], DESC,
        dim_account[account_id], ASC
    )
VAR Top10Value =
    SUMX(Top10Accounts, [@WonValue])
VAR TotalWonValue =
    SUMX(AccountTable, [@WonValue])
RETURN
    DIVIDE(Top10Value, TotalWonValue)
```

## Top Performing Account

Home table: `_Measures`  
Format: `(default)`

```dax
Top Performing Account =
VAR AccountTable =
    ADDCOLUMNS(
        VALUES(dim_account[account_id]),
        "@WonValue", [Won Deal Value]
    )
VAR TopAccount =
    TOPN(
        1,
        FILTER(AccountTable, [@WonValue] > 0),
        [@WonValue], DESC,
        dim_account[account_id], ASC
    )
RETURN
    MAXX(
        TopAccount,
        dim_account[account_id]
    )
```

## Total Accounts

Home table: `_Measures`  
Format: `0`

```dax
Total Accounts =
DISTINCTCOUNT(fact_opportunities[account_key])
```

## Total Data Quality Issues

Home table: `_Measures`  
Format: `0`

```dax
Total Data Quality Issues =
CALCULATE(
    COALESCE([Remaining Duplicate Records], 0)
        + COALESCE([Missing Mandatory Fields], 0)
        + COALESCE([Negative Deal Values], 0)
        + COALESCE([Invalid Date Sequence], 0)
        + COALESCE([Closed Deals Missing Closing Date], 0)
        + COALESCE([Open Deals With Closing Date], 0)
        + COALESCE([Total Foreign Key Violations], 0),
    REMOVEFILTERS()
)
```

## Total Deal Value

Home table: `_Measures`  
Format: `"₹"#,0.00;#,0.00\ -"₹";"₹"#,0.00`

```dax
Total Deal Value =
SUM(fact_opportunities[amount_inr])
```

## Total Foreign Key Violations

Home table: `_Measures`  
Format: `0`

```dax
Total Foreign Key Violations =
    [Unmatched Account Keys]
    + [Unmatched Source Keys]
    + [Unmatched Stage Keys]
    + [Unmatched Created Date Keys]
    + [Unmatched Closed Date Keys]
```

## Total Opportunities

Home table: `_Measures`  
Format: `0`

```dax
Total Opportunities =
COUNTROWS(fact_opportunities)
```

## Total Sources

Home table: `_Measures`  
Format: `0`

```dax
Total Sources =
DISTINCTCOUNT(fact_opportunities[source_key])
```

## Unique Opportunities

Home table: `_Measures`  
Format: `0`

```dax
Unique Opportunities =
DISTINCTCOUNT(fact_opportunities[opportunity_id])
```

## Unmatched Account Keys

Home table: `_Measures`  
Format: `0`

```dax
Unmatched Account Keys =
COALESCE(
    COUNTROWS(
        FILTER(
            fact_opportunities,
            NOT (
                fact_opportunities[account_key]
                    IN ALL(dim_account[account_key])
            )
        )
    ),
    0
)
```

## Unmatched Closed Date Keys

Home table: `_Measures`  
Format: `0`

```dax
Unmatched Closed Date Keys =
COALESCE(
    COUNTROWS(
        FILTER(
            fact_opportunities,
            NOT ISBLANK(fact_opportunities[closed_date_key])
            &&
            NOT (
                fact_opportunities[closed_date_key]
                    IN ALL(dim_date[date_key])
            )
        )
    ),
    0
)
```

## Unmatched Created Date Keys

Home table: `_Measures`  
Format: `0`

```dax
Unmatched Created Date Keys =
COALESCE(
    COUNTROWS(
        FILTER(
            fact_opportunities,
            NOT (
                fact_opportunities[created_date_key]
                    IN ALL(dim_date[date_key])
            )
        )
    ),
    0
)
```

## Unmatched Source Keys

Home table: `_Measures`  
Format: `0`

```dax
Unmatched Source Keys =
COALESCE(
    COUNTROWS(
        FILTER(
            fact_opportunities,
            NOT (
                fact_opportunities[source_key]
                    IN ALL(dim_source[source_key])
            )
        )
    ),
    0
)
```

## Unmatched Stage Keys

Home table: `_Measures`  
Format: `0`

```dax
Unmatched Stage Keys =
COALESCE(
    COUNTROWS(
        FILTER(
            fact_opportunities,
            NOT (
                fact_opportunities[stage_key]
                    IN ALL(dim_stage[stage_key])
            )
        )
    ),
    0
)
```

## Value Based Win Rate %

Home table: `_Measures`  
Format: `0.00%;-0.00%;0.00%`

```dax
Value Based Win Rate % =
DIVIDE(
    [Won Deal Value],
    [Closed Deal Value]
)
```

## Win Rate %

Home table: `_Measures`  
Format: `0.00%;-0.00%;0.00%`

```dax
Win Rate % =
DIVIDE(
    COALESCE([Won Opportunities], 0),
    [Closed Opportunities]
)
```

## Win Rate by Close Date %

Home table: `_Measures`  
Format: `0.00%;-0.00%;0.00%`

```dax
Win Rate by Close Date % =
DIVIDE(
    [Won Opportunities by Close Date],
    [Opportunities Closed by Date]
)
```

## Won Deal Value

Home table: `_Measures`  
Format: `"₹"\ #,0.00;#,0.00\ -"₹";"₹"\ #,0.00`

```dax
Won Deal Value =
CALCULATE(
    SUM(fact_opportunities[amount_inr]),
    KEEPFILTERS(dim_stage[is_won] = 1)
)
```

## Won Deal Value Card

Home table: `_Measures`  
Format: `"₹"\ #,0.00;#,0.00\ -"₹";"₹"\ #,0.00`

```dax
Won Deal Value Card =
COALESCE(
    [Won Deal Value],
    0
)
```

## Won Deal Value by Close Date

Home table: `_Measures`  
Format: `"₹"\ #,0;#,0\ -"₹";"₹"\ #,0`

```dax
Won Deal Value by Close Date =
COALESCE(
    CALCULATE(
        [Won Deal Value],
        USERELATIONSHIP(
            fact_opportunities[closed_date_key],
            dim_date[date_key]
        )
    ),
    0
)
```

## Won Opportunities

Home table: `_Measures`  
Format: `0`

```dax
Won Opportunities =
CALCULATE(
    [Total Opportunities],
    dim_stage[is_won] = 1
)
```

## Won Opportunities Card

Home table: `_Measures`  
Format: `0`

```dax
Won Opportunities Card =
COALESCE(
    [Won Opportunities],
    0
)
```

## Won Opportunities by Close Date

Home table: `_Measures`  
Format: `(default)`

```dax
Won Opportunities by Close Date =
COALESCE(
    CALCULATE(
        [Won Opportunities],
        USERELATIONSHIP(
            fact_opportunities[closed_date_key],
            dim_date[date_key]
        )
    ),
    0
)
```

