# Editor round 1 (Claude Opus 5.6)

**Order judged:** 1, 2, 4, 3, 4A, 5 (your figure names).
**Result:** the editor moved Figure 4 (correspondence analysis) behind Figure 4A. **New order: 1, 2, 3, 4A, 4, 5.**

## Verdict

- *Nature Methods*, *Nature Communications*: do not send to review.
- *Genome Biology*: not in this form; would look again after the main changes.
- *PLOS Computational Biology* or similar: send to review.

Main reason: the theory is clean and the reporting honest. But a standard gene filter removes most of the problem of Figure 1, and the tumor figure drops the comparison of sums that the paper is about.

## Transitions in the order judged

| Step | Verdict | Reason |
|---|---|---|
| 1 → 2 | works | the failure raises the question "must the sums be uniform?" |
| 2 → 4 | weak | the reader wants to know if the failure is fixed, and gets household tasks |
| 4 → 3 | weak | the simulations use nothing from the correspondence analysis |
| 3 → 4A | works | known noise without a filter, then real data with filters |
| 4A → 5 | breaks | 4A favors Uniform under a tumor-like filter; Figure 5 shows only Expression |

Correspondence analysis now stands just before the tumors. It explains why Expression sums were used there: their map is already known. The reason is not accuracy.

## What I changed (on copies only)

| Suggestion | Done |
|---|---|
| New order | yes |
| Central message: "Scaling and gene filtering both set how much each gene counts; GDS makes that choice explicit" | yes, with a softer title |
| Say early that Figure 1 has no gene filter and that filtering rescues Uniform | yes, caption 1 and a short abstract |
| Simulations: fewer panels, logarithmic error axis, add Homoskedastic and QVF sums | yes; the full Figure 3 moves to the supplement |
| Tumors: replace the CPTAC heatmap "Chosen for agreement with B" by Uniform against Expression for all 15 measurements | yes, new panel E; proteins become panel F |
| Tumors: mark weak corners, no color for rows near zero | yes (†, ‡, grey rows). My rule greys two rows, HPV-associated and late epidermal |
| Softer headings and titles | yes |
| Correspondence analysis: move the table "Expected if independent" to the supplement | **no**; it was ranked last, and the table explains what the residuals are |

## Checks

- The editor's numbers agree with the stored data. One refinement: under multiplicative noise QVF equals Uniform (median error of *H* 0.0086 and 0.0087 at SNR 1); it does not beat it.
- No new fits. New panels use `figure/fig3/panelD/input_data.rds`, `figure/fig2S/panelD/input_data.rds` and `artifact/20261224_fig5_tcga_hnsc/sums_measurements.csv`.

## Conflict with your earlier decisions

On 2026-12-21 and 2026-12-23 you kept Homoskedastic and QVF in the supplement and left the link between noise and scaling for the Discussion (`artifact/decisions.md`). This editor asks for the opposite. The copy shows how it would look; your Figure 3 is unchanged.

## Strongest objection

"The failure comes from leaving out a routine filter. Without rare genes the original method has the lowest error (0.32, against 0.41 and 0.38). You give no rule for choosing sums. What does the generalization buy?" The editor's answer: understanding. Filters and sums act on the same quantity.

## Files

- Judged version: `out/20261227_editor_rounds/round1/` (`story.md`, `figures/`)
- Changed version, sent to round 2: `out/20261227_editor_rounds/round2/`
- Brief: `artifact/handoff/20261227-0530_opus_editor-round1.md`
