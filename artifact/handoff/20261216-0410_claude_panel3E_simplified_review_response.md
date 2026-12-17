# Review response: simplified Panel 3E presentation PNG

- **Reviewer:** Claude (`Advisor - Claude`, `claude/claude-opus-5-5`, agent `f40fd49a-e29f-4791-bddd-a15789f90cb3`, archived)
- **Request:** `artifact/handoff/20261216-0410_claude_panel3E_simplified_review.md`
- **Verdict:** **APPROVE**

---

**Verdict: APPROVE.** The figure plots the right data with the right labels. I found nothing that blocks it, and I edited no repository files.

Script lines refer to `render_panel3E_simplified.R`. I ran lines 1–92 in memory, without the export step, and checked the resulting plot data.

## Data checks (all pass)

- **Metric and filter (line 13):** it uses `rmse`, as Panel 3E does in `figure/fig3/render_plots.R:170-171`, not `oracle_rmse`.
- **Rows:** 480 rows, with 20 distinct seeds in each of the 24 conditions and no non-finite values.
- **Labels and colours (lines 15, 20):** Uniform is Sinkhorn `#D55E00` and Expression is CA `#009E73`, with no swap. Each colour has 120 points per factor.
- **SNR order (lines 18–19):** the labels match `figure/fig3/render_plots.R:18-19`, and the source factor order is kept.
- **Y-axis (lines 50, 72–78):** linear from 0, and all 240 points per factor are drawn. The limits use only the plotted subset, so the H maximum is 0.5077 instead of 0.5082 in Panel 3E, which is not visible.
- **Outliers (lines 56, 60–64):** the hidden boxplot outliers still appear as seed points, with no vertical jitter.

## Visual check (pass)

I opened the PNG (3543 × 1843 px). Strip labels, axis units, horizontal SNR ticks, point and box alignment, and the legend are all correct. Nothing is clipped or overlapping.

## Non-blocking findings

1. **The NB-only view does not generalize.** Under multiplicative noise, which this slide omits, Sinkhorn has the lower H error in all 20 seeds at every SNR. Its H median is about half of CA's. Say "under NB noise", not "CA is better".
2. **The linear scale hides small differences.**
   - **H, NB noise:** CA is lower in 20/20 seeds at every SNR.
   - **W, NB noise:** CA is lower in 20/20 seeds only at SNR 10¹ and 10⁰. At 10²–10⁴ it is lower in 14–16 of 20, with medians within about 5%.
   - **Pure signal:** both errors are near zero, and CA is not lower (5/20 seeds for W, 8/20 for H).
3. **"CA" and "Sinkhorn" name the scaling targets.** Both arms report GDS deconvolution error. Say "CA scaling" aloud so it isn't heard as classical CA performing the deconvolution. The mapping agrees with `artifact/20261215_lab_presentation_ca_geometry_summary.md:123`.
4. **The generator is outside the repository (lines 109–110).** It sits in an agent scratch folder, so the PNG has no tracked script or provenance record. That fits the PNG-only request, but the figure may be hard to regenerate later. The source archive's generating commit is also unknown (`figure/fig3/panelD/package_commit.txt`).

## Open question for the user

Should the generator be saved in the repository, or is the PNG alone enough for this talk?
