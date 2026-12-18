# Portable Power Query templates

Six M queries adapted from the project query templates to the repository data layout. These are not claimed to be byte-identical exports of the uploaded PBIX. Column counts were checked against the supplied CSVs; these adapted queries have not been executed in Power BI Desktop here.

1. Back up your PBIX.
2. Create a Text parameter named DataRoot pointing to the absolute local repository data folder, without a trailing backslash (example: C:\Projects\salesforce-sales-pipeline-analytics\data).
3. In each existing query's Advanced Editor, use the matching .m file. Preserve query names and load settings. Do not create duplicate tables.
4. The five modeled queries read data/modeled; opportunities_raw reads data/raw. Do not point DataRoot at build unless you reorganize its output to this layout.
5. Apply, refresh and run the corrected regression suite. Expect 120 clean opportunities, 121 raw records and INR 78,000 duplicate correction.

Keep dim_date.year_month as text and fact amount_inr as Currency.Type. The cleaned staging CSV is not separately imported. Existing relationships and DAX are maintained in the PBIX, not recreated by these templates.
