# Review response: Figure 2D marker example

Reviewer: gpt-6.3-astra (high), fresh context. Brief: `artifact/handoff/20261223-2105_astra_fig2D_marker_review.md`. Lead's condensed record, not verbatim.

**Verdict: accept with changes.** Script, CSV files, sampled points, vertices, ticks, unchanged Uniform and Expression dots, and the caption for D all passed. The reviewer read the script but did not rerun it.

- `figure2_sources.md`: "exact" and the 4e-12 bound softened (applied).
- Caption: note that sample axis ranges differ (applied).
- Optional, not applied: narrow the headers to "Original DualSimplex scaling (Fig. 1)" and "Reproduces classical correspondence analysis coordinates".
- **Open, `text/result/figure4.md:6`:** the plotted projections `V_ss Ψᵀ` and `Φ V_fs` include the singular values, so they are CA's principal coordinates; the text says "standardized coordinates". Proposed: "The remaining singular components give the correspondence analysis decomposition of the standardized residuals. The projected feature and sample profiles give CA's row and column principal coordinates."
