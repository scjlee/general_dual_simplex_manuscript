# Response: review of the Lead's editorial feedback

Reviewer: gemini-4-neon (xhigh), 2026-12-27, fresh agent `5aee01e0`. Opened Figures 1-5, 2S and the DREAM pilot plot. Summary by the Lead (Claude Opus 5.6), not verbatim; checks by the Lead against stored tables. DREAM paths are in `artifact/20261225_fig5_dream/`.

**Verdict.** The diagnosis of the story is mostly right, and DREAM should be Figure 4. Do not stake the paper on QVF. Desk reject at Nature Methods, unlikely at Genome Biology, strong fit for Bioinformatics or PLOS Computational Biology.

**The six problems.** Agrees with 1 to 5. Problem 6 (missing competitors) is overstated: published DREAM results exist (`published_tables.csv`), and beating other tools does not answer why GDS is needed over filtered Uniform.

Confirmed by the Lead

- **QVF, error of the Lead.** The Lead quoted QVF medians without the medians of the other sums; the DREAM note reports means for those. Same 48 pairs, counts, median subspace score (`counts_vs_tpm.csv`, `qvf_side_check.csv`): all genes QVF 0.79, Expression 0.82, Landa 0.82; coding genes above 1 per million QVF 0.86, Uniform 0.93; published filter QVF 0.90, Uniform 0.88. Means: 0.67, 0.65, 0.64; 0.68, 0.80; 0.74, 0.79.
- QVF equals Landa (difference below 1e-14) in 10 of 32 runs, including all 8 with coding genes above 1 per million.
- `fit_qvf()` compares the whole spectrum with pure noise (`dso-scaling.R:468-485`), although 12 components in 18 or 30 samples leave little noise spectrum.
- Random starts agree less with Expression and Landa. Raw counts, DS1-DS2: 1 of 8 starts within 1% of the best loss for Expression in all six gene sets (the best itself); Uniform 8 of 8 with all genes and 1 to 8 with filters.
- TCGA and DREAM used different solvers (`artifact/20261226_gene-filters_dream-and-tcga.md`).
- Read-sampling noise is below 0.5% of the variance of Z in TCGA for the genes used (`artifact/20261224_fig5_tcga_hnsc.md`, "Failed predictions and limits").
- In DS1-DS2 cancer is 74% of the mixture; every choice of sums estimates 12 to 27%.
- "Vertex identification" and "Reverse scaling" in `text/method/method.md` are empty.

Where the Lead differs

- Neon says that the message survives DREAM cleanly. The half on abundant genes is weaker on raw counts: gain 0.04 for Expression with an interval that includes zero (-0.003 to 0.08), 0.06 for Landa (0.02 to 0.11).
- Neon marks a filtered Uniform control in Figure 1 as optional. The Lead would make it a must, since both agree on the straw man problem.
- QVF has the highest mean subspace score in all four settings that keep rare genes, but never clearly after they are removed.

Neon's extra analyses for DREAM. Must: filter sweep on raw counts (projection only, no solver); signed matching and agreement of starts (stored fits); independent review of `17_raw_counts.R` and `15_contrasts.R`. Optional: QVF deconvolution (must if QVF enters the main text), accuracy of W, competitors from the published table.

Correspondence analysis: supplement, with one paragraph in the Figure 2 text. Best argument against: it hides the link to a known method and the most intuitive picture of the corners.
