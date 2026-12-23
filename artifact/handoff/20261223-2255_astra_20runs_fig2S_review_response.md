# Review response: 20 runs in Figure 1E–F, and Figure 2S refresh

Reviewer: gpt-6.3-astra (high), fresh context. Brief: `artifact/handoff/20261223-2230_astra_20runs_fig2S_review.md`. Lead's condensed record, not verbatim.

**Verdict: accept with changes.** The reviewer read the affected runs in the simulation archive, checked both archive checksums, recomputed the printed numbers, and opened `figure1.png` (new and old) and `figure2S.png`. Omitting the all-zero features is correct, panels A–D of Figure 1 are unchanged, Figure 2S passes, and both corrected sentences in `text/result/figure3.md` (lines 16 and 23) are right. It did not rerun extraction or rendering.

Applied (wording only, not re-reviewed):

- Bin sizes: four Normal runs have 716 low-expression features, so the last Normal rank has 16 runs. `text/result/figure1.md` now says "nearly equal" bins; the caption gives the detail.
- `artifact/decisions.md`: the 0.15-point bound holds for bin means and totals, not for single ranks in E (at most 0.45).
- Code comment and `todo.md` clarified.

Applied after the user agreed (not re-reviewed): `text/result/figure1.md` lines 51 ("mean share"), 62 and 66–67 (no causal claim for row upweighting alone); `text/result/figure3.md` lines 39 (`V_obs`) and 42 ("close to").

Open: the covariance supplement cited at `text/result/figure1.md:59`; caption D normalization; 8 pt panel letters.
