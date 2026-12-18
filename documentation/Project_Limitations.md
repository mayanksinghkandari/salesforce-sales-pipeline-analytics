# Project Limitations

Synthetic Salesforce-style CRM data; no live Salesforce integration. Opportunity values are INR deal amounts, not recognized revenue. Costs, margins and stage history are unavailable.

Creation data ends 19 November 2026; closing data ends 6 December. December is partial. Closed-deal cycles exclude open opportunities.

The author supplied a final 505/505 runtime PASS with zero mismatches across 97 referenced measures, and confirmed refresh and save/reopen. This does not prove every possible filter context. Three currency-average checks use a tolerance of INR 0.0001.

The uploaded native PBIX is identical to the earlier inspected copy; later UI edits are not independently verified in that binary. Current screenshots show remaining presentation issues and a Web-filtered pipeline example. See ../powerbi/README.md and ../dashboards/README.md.
