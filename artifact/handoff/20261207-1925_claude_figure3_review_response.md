# Figure 3 review outcome

Reviewer: Claude Opus 5.5, profile=Advisor - Claude.
Verdict: accept with changes.

The reviewer independently recomputed A and B from the supplied archives
and compared bar heights in the embedded plots on page 1 of the PDF
outline. The scaled-matrix plot in A used 1/4. A's standardized-matrix plot,
both B plots and the spectra in C used 1/16. The lead matched the draft
levels and labeled A and B. The lead removed “in Z” from the B heading
because the Before bars refer to the raw matrix.

The archive filters, pooled expression bins, per-seed observations,
spectral normalization and RMSE axes passed the review. The reviewer
checked the C spectra, C ratio and D errors through the code, saved inputs
and PDF plots. The lead independently compared the saved Uniform RMSE
against Figure 1B and 1C at `380adacc9c631a9f33e447f6803c4bf78e59629e`.

The draft caption is preserved in the PDF reference. Two statements
need qualification in a later caption pass:

- **C, spectral separation.** The comparison with Uniform supports the
  draft wording for normal and count noise. The comparison with Raw
  depends on the noise model and level. Source: the saved `ratios` table
  in `figure/fig3/panelC/input_data.rds`.
- **D, multiplicative noise.** The H error is higher with Expression and
  Landa than with Uniform at each tested multiplicative noise level. The
  W projection errors are close, and the W deconvolution gap grows with
  noise level. Source: the W and H RMSE rows in
  `figure/fig3/panelD/input_data.rds`.

The simulation generating commits are unknown. The per-panel provenance
files record the archive checksums and versions and the package build
used to extract the plotted inputs.
