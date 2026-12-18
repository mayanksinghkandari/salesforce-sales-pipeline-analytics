# Runtime test evidence

The project author supplied a final Power BI Desktop result: 505 expected checks, 505 actual checks, zero mismatches, 97 measures referenced. This is author-supplied evidence, not a new independent Desktop execution.

Initial failures progressed from 45 to 5 to 2 to zero after audit scope, duplicate aggregation, ABC context and precision comparison corrections. A later Pareto rerun also passed. Save/reopen, refresh and final UI checks were confirmed by the author. The unchanged uploaded PBIX does not independently establish that subsequent UI edits were saved. See [PBIX notes](../powerbi/README.md) and [screenshot caveats](../dashboards/README.md).

Run the corrected TXT query in DAX Query View against the supplied synthetic snapshot. It reports a summary and failed checks only; no measure overrides are used. Three currency averages use absolute tolerance INR 0.0001. Other comparisons use six-decimal formatted values with blank/zero distinctions. Passing covers the defined scenarios only.

[Reported result](Final_Runtime_Result.tsv) | [Query](PowerBI_Runtime_Test_Corrected.txt)
