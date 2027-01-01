# Editor round 2 (GPT-6.3 Astra)

**Order judged:** 1, 2, 3, 4A, 4, 5 (your figure names), with the changes of round 1.
**Result:** the editor moved Figure 4 (correspondence analysis) to the supplement. **Final order: 1, 2, 3, 4A, 5.**

## Verdict

- *Genome Biology*: send to review.
- *Nature Methods*: decline in this form.

Main reason: the paper explains a preprocessing step that matters, and Figure 4A shows this on real data. But there is no rule for choosing the sums on new data.

## Transitions in the order judged

| Step | Verdict | Reason |
|---|---|---|
| 1 → 2 | works | the failure raises the question |
| 2 → 3 | works | the simulations test the new freedom |
| 3 → 4A | works | but QVF disappears without explanation |
| 4A → 4 | breaks | the reader wants the tumors and gets household tasks |
| 4 → 5 | weak | UMAPs hide the map that was just explained |

## What I changed (on copies only)

| Suggestion | Done |
|---|---|
| Correspondence analysis: one line in Figure 2D and its caption; the full figure becomes Supplementary Figure 1 | yes |
| Tumors: show first what changes with Uniform sums, then the biology | yes, new panel B: 15 measurements, shared corners, half splits |
| Bridge to the tumors: "how much does the choice of sums change the interpretation?" | yes |
| Figure 1: move spectra (D, left) and rank traces (E, left) to the supplement; signal and noise directly under the errors | yes |
| Say that QVF was not consistently better in the real mixtures | yes, caption and story |
| Figure 4A: other color for "not explained" than for simulated noise; headings that name what is measured | yes |
| Softer wording, "Putative technical" corner | yes |
| Correspondence analysis, panel C: approximation sign | **no**; the caption already says when the equation is exact |

## Checks

- Baseline: all copies of your six figures are unchanged (checksums).
- No new fits. New tumor panel: `artifact/20261224_fig5_tcga_hnsc/sums_measurements.csv` and `sums_corners.csv`.
- The final version was **not** judged by another agent; you asked for two in total.

## What both rounds agree on

- Figures 1 → 2 and 3 → 4A work.
- Correspondence analysis interrupts the story. It got "weak" or "breaks" on both sides in both positions tested.
- The tumor figure needs Uniform against Expression inside it.
- The strongest objection is the missing rule for choosing sums. The best answer is understanding, plus the advice to check sensitivity to scaling and filtering.

The second verdict is better than the first, but the editors were different models. This does not prove that the changes caused it.

## My recommendation

Take the final order. It has the clearest line: problem, theory, simulations, real mixtures, tumors. The price is real: the household example, the easiest introduction to the map, leaves the main text. If you want to keep it there, the place before the tumors (round 1) had the better reason.

## Your decisions

1. Correspondence analysis: supplement, or main figure before the tumors?
2. Homoskedastic and QVF in the main simulation figure? This reverses your decisions of 2026-12-21 and 2026-12-23.
3. Which layout changes should go into the real figures? The copies are drafts, not final artwork.

## Files

- Final version: `out/20261227_editor_rounds/final/` (`story.md`, `figures/`)
- Judged version: `out/20261227_editor_rounds/round2/`
- Your six figures as baseline: `out/20261227_editor_rounds/baseline/`
- Brief: `artifact/handoff/20261227-0534_astra_editor-round2.md`
