# Review the Expression reference in Figure 2S

Recipient Claude. Repository `general_dual_simplex_manuscript`.
Paseo workspace `wks_eae2eb8dafb28fa0`.

Review read-only. The user requested Expression as reference scaling in
Figure 2S, taller lower B plots in Figures 3 and 2S, and a commit after
verification. Expression uses only the matching runs from the Figure 3
archive. Homoskedastic and QVF still use the supplementary archive.
The extraction verifies the run grid and raw feature statistics. Look at
`figure/fig3/extract_data.R`, the output provenance and, when regenerated,
`figure/fig2S/panel*/input_data.rds`. Extraction is running at launch and
logs to `/tmp/gds-fig2s-expression-extract.log`. The lead is checking layout
and exports. Please avoid loading the large archives during the extraction.
Return findings with file and line and a verdict.
