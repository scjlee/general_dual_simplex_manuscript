# Review response: simplified Panel 3E presentation PNG (SNR 100–1 update)

- **Reviewer:** Claude (`Advisor - Claude`, `claude/claude-opus-5-5`, agent `5e7ab367-eba2-4f21-bd71-e24498b81627`, archived)
- **Request:** `artifact/handoff/20261216-0415_claude_panel3E_snr100_1_review.md`
- **Verdict:** **APPROVE**

---

**Verdict: APPROVE.** The figure plots the right data with the right labels, and I found nothing blocking. I edited no files.

Script lines refer to `render_panel3E_simplified.R` in the scratch folder. I ran lines 1–112 in memory, without the export, and checked the built plot data.

## Data checks (all pass)

- **Filter (lines 13–18):** it uses `rmse`, as Panel 3E does (`figure/fig3/render_plots.R:171-172`). There are 320 rows, with 20 distinct seeds in each of 16 conditions and no non-finite values.
- **SNR labels (lines 20, 24):** `0` → ∞, `1/100` → 100, `1/10` → 10 and `1` → 1, consistent with `figure/fig3/render_plots.R:16-17`.
- **Marginals (lines 21, 25):** Uniform is Sinkhorn `#D55E00` and Expression is CA `#009E73`, with no swap.
- **Y-axes (lines 55, 77–83):** linear and starting at 0. All 160 points per factor are drawn at their source values.
- **Outliers (lines 61, 65–69):** hidden boxplot outliers still appear as seed points, with no vertical jitter.

## Visual check (pass)

I opened the PNG (3449 × 1795 px, which matches 146 × 76 mm at 600 dpi).

- `Pure signal` fits on one line with clear padding, and `NB noise` is centred.
- Ticks, axis units, box and point alignment, and the legend are correct. Nothing is clipped or overlapping.

## Non-blocking findings

1. **The spoken claim should stay within what is shown.**
   - **H, NB noise:** CA is lower in 20/20 seeds at all three SNRs. The Sinkhorn/CA median ratios are about 4.6, 8.3 and 25 at SNR 100, 10 and 1.
   - **W, NB noise:** CA is lower in 20/20 seeds at SNR 10 and 1 (ratios 4.2 and 11.2). At SNR 100 it is lower in only 15/20, with medians 4% apart.
   - **Pure signal:** both errors are near zero, and CA is not lower (5/20 seeds for W, 8/20 for H).
2. **The result is specific to NB noise.** Under multiplicative noise, which is not shown, Sinkhorn has the lower H error in 20/20 seeds at every SNR. Say "under NB noise", not "CA is better".
3. **The Sinkhorn boxes at SNR 10 summarize a wide, uneven spread.** For H, five seeds lie at 0.28–0.32 and the rest at or below about 0.08. The box top (0.129) falls in the empty gap between them, so point to the seeds, not the box.
4. **The script header is out of date (lines 1–4).** It does not mention the restriction to SNR 100, 10 and 1. This does not affect the figure.

## Open question for the user

Should the generator be saved in the repository? It exists only in an agent scratch folder (lines 114–115), so the PNG has no tracked script. This is carried over from the previous review.
