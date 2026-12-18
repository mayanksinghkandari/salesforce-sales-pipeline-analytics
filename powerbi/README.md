# Power BI report

Download [Salesforce_Sales_Pipeline_Analytics.pbix](Salesforce_Sales_Pipeline_Analytics.pbix) using GitHub's raw/download control, then open it in Power BI Desktop.

## Refresh setup

1. Download or clone the repository.
2. Keep the supplied CSV datasets in the data directory, or run `python rebuild.py` to generate a fresh build.
3. In Power Query, inspect each imported query's Source step and update local CSV paths to your own dataset location. The saved file uses the author's local paths.
4. Apply changes and refresh the report.
5. Confirm 120 clean opportunities, INR 13,116,000 total deal value and INR 78,000 duplicate correction. Run the corrected regression query when the testing files are added.

## Supplied-file verification

- Source attachment: Salesforce_Sales_Pipeline_Analytics.pbix(2).pbix.
- File size: 286,209 bytes.
- SHA-256: `2aa559b3003808784bbc8d06ce5b25ad64be57444b36aec2b263f97b4e58e5d5`.
- Archive CRC integrity check passed.
- Six visible dashboard pages and four hidden validation pages were found.
- The attachment is byte-identical to the earlier inspected PBIX. A new attachment name does not establish that UI edits were saved.
- Save/reopen, refresh, final UI checks and a 505/505 regression PASS were reported by the author. Power BI Desktop was not executed during this upload.
- Previously identified reset/navigation and conditional-formatting concerns must not be marked independently resolved on the basis of this unchanged binary. A revised saved file is needed to verify later UI changes.

This is the supplied project snapshot, not an independently certified final UI release. The repository remains private during packaging.
