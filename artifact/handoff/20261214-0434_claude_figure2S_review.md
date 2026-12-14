# Review Figure 2S and the Figure 3B label removal

Recipient Claude. Repository `general_dual_simplex_manuscript`.
Paseo workspace `wks_eae2eb8dafb28fa0`.

Review this task read-only. The user requested a supplementary figure in the
Figure 3 layout from `/data/k3_simulation_balanced-population_homo_QVF.rds`,
with NB and Normal in 2S-C and removal of the bottom SNR 10¹ label from
3B and 2S-B. The archive contains Homoskedastic and QVF only. The ratio
plot in C also retains the noiseless control. Panels A and B use SNR 10¹
like Figure 3. Outputs go to `figure/fig2S` and the common generators
accept `--supplement`.

Review the archive selection, data reductions and mapping to the panels,
including Raw, variance bins, spectral normalization and the two RMSE
metrics. Check the SVG labels and any mismatch against the requested scope.
The supplement extract is running at launch and logs to
`/tmp/gds-fig2s-extract.log`. The 6 GB archive expands substantially in
memory. Check the extraction code and log first and avoid reading the full
archive while extraction is still holding it. The lead is checking the
600 dpi artwork and Inkscape bounds separately.

Return a verdict, findings with file and line, and any open questions.
