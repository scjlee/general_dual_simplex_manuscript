# To do

Open decisions and tasks. Tick when done and record the outcome in
`artifact/decisions.md`.

## Figure 1

Context: `figure/fig1/README.md`, `artifact/figures/fig1/20261217_figure1_verified_numbers.md`,
`artifact/handoff/20261218-2151_committee_fig2_a2_layout_and_fig1_bridge_edits_response.md`.

- [ ] **Revise `text/result/figure1.md` (bridge + committee fixes) and commit `figure/fig1/caption.md`.**
  - **Line 3 (heading) & lines 37–40, 46, 48, 66–67:** Prefix with `"Uniform Sinkhorn scaling"` (soften heading to *"Uniform Sinkhorn scaling can concentrate noise in low-expression features"*) so it does not clash with generalized Sinkhorn scaling in Figure 2.
  - **Lines 5–7 (opening):** Define uniform Sinkhorn scaling; state that equal totals make row- and column-normalized views proportional *and* give constant leading singular vectors so one SVD provides `(k - 1)`-D coordinates for both simplex planes within the estimated subspaces; keep `"subspaces"` (needed by lines 26–37 / Fig. 1C) and mention reversing the scaling.
  - **Lines 5–16 (solver provenance):** Distinguish the published DualSimplex solver from the `GeneralDualSimplex` uniform-marginal implementation evaluated in the archive until solver equivalence is verified.
  - **Line 35, 48, 62, 65–67, 70 (evidence precision):** Frame deconvolution vs. projection RMSE gap as *consistent with* extra fitting/post-processing error (not an additive decomposition); note uniform row multipliers depend on column-weighted totals (not strictly raw rank); remove causal `"Because"` at line 62; state Fig. 1F shows aggregate bin dominance (and column scaling also acts); restrict line 70's variance statement to `SNR 10`.
  - **Line 46:** Replace *"indicating increased signal–noise separation"* with either ending after the ratio or *"greater relative separation between the third and fourth singular values"*.
  - ~~**Line 50:** Restore the paired exclusion of 4 clipped Normal runs.~~ Obsolete since 2026-12-23: E–F now use all 20 runs.
  - **Line 59 (covariance citation):** Create the planned covariance supplementary figure/table (currently cited `Supplementary Fig. 2` does not exist yet; `figure/fig2S/` shows a different comparison and will be renumbered), and scope *"every condition"* to *"every noise model at SNR 10, before and after scaling"* (largest mean below `0.19` percentage points with all 20 runs, `figure/fig1/panelF/input_data.rds`).
  - **Line 71 (closing bridge to Fig. 2):** Do **not** claim uniform totals are *"a key source of noise sensitivity"* (Fig. 1 never compares scalings and Uniform beats Expression 80/80 on `H` under Mul) and do **not** claim unequal totals break single-SVD subspace estimation. Instead, motivate asking whether alternative totals could help when low-expression features are noise-dominated, note unequal totals *generally* break proportionality, and ask whether linked dual simplices and simultaneous constant-first-coordinate + diagonal-link SVD coordinates persist under arbitrary positive scalings (Fig. 2).
  - ~~**`figure/fig1/caption.md`:** Restrict the `‖Z‖²_F - 1` equivalence to the scaled curves.~~ Done 2026-12-27; the caption is now under 300 words, and the details moved to a comment for Methods.
- [ ] **Minor SVG label polish.** Update `Kleverov et al. (2026)` in Panel 1A
  and `i` / `σ_i` axis labeling in Panel 1D left (flagged in session `46c64061`).
- [ ] **Standalone 1D plots.** Decide whether untracked
  `figure/fig1/panelD/standalone/fig1d-{all,perturbed,selected}-models.{png,svg}`
  should be committed or removed.

## Methods (`text/method/method.md`)

Context: `text/method/method.md`,
`artifact/handoff/20261218-2151_committee_fig2_a2_layout_and_fig1_bridge_edits_response.md`.

- [ ] **Fix clipped normal noise formula (`text/method/method.md:31–33`).** Replace unshifted `ε ~ N(0, σ²)` with the implemented mean-preserving shift before clipping (`ApplyNormalNoise`, `artifact/figures/fig1/20261217_figure1_verified_numbers.md` §6) so `E[V_obs,ij] = V_ij`.
- [ ] **Fix NB variance formula & SNR calibration wording (`text/method/method.md:37–39, 46–50`).** Include the squared depth factor in NB count variance (`d_NB V_ij + φ_NB (d_NB V_ij)²`, fixing typos `Poission` / `f_Poission`), and distinguish pooled calibration across features/replicates from single-run realized variance.
- [ ] **Align GDS inputs & scaling routes (`text/method/method.md:54–77`).** Add `rank k` as an explicit input; align with the canonical `README.md` convention (`T = 1` table + general-`T` scaling note: `S_{1,*} = (√r)^T / √T`, `R_{1,*} = (√c)^T / √T`, `Φ_{1,*} = T^{-1/2} 1_m^T`, `Ψ_{1,*} = T^{-1/2} 1_n^T`, `∑_j M_{jj} = T`, `Z = (√(mn)/T) Ṽ` under Uniform, `Ṽ = V` directly under Expression; note `ScaleDSO` scales to `T = 1` and `dual_gsvd` returns `r`, `c`, `Φ` and `Ψ` in the `T = 1` convention whatever the input total); distinguish theoretical arbitrary positive scaling `(a, b)` from the current `ScaleDSO` interface (named methods + feasible prescribed marginals `(r, c)`, `R/dso-scaling.R:173–238, 270–304`), state connected-support / feasibility conditions, and note the scaling ↔ separable-weight SVD equivalence proof (`artifact/handoff/20261218-1638_committee_fig2_messages_and_a2_review_response.md` §2C).
- [ ] **Document Figure 3 / Supplement 2S scalings in `text/method/method.md` (flagged by Opus 5.5 review M3).** Add the Landa `Q/σ₁` embedding and its induced Perron–Frobenius marginals `(l², h²)`, the positive rank-1 identity between Expression `Z` and normalized Poisson bi-whitening, and descriptions of Homoskedastic and QVF scaling (`text/result/figure3.md` currently points to `(Methods)` for these).

## Figure 2

- [ ] **Review Panel 2C, then reconvene Opus and Neon on Panel 2D.** Visual draft `figure/fig2/figure2_C_simple.png`, editable master `figure/fig2/figure2_C_simple.svg`. Ask the committee to address the user's rationale for showing the archived Random case. The similarity to Uniform illustrates that the simplex structure remains recognizable under a feasible random scaling. A dramatic change was never the purpose of that example. Wait for the user's 2C review before starting the committee discussion.

Context: `figure/fig2/README.md`, `artifact/figures/fig2/20261218_figure2_option_a2_layout.md`,
`artifact/handoff/20261218-1638_committee_fig2_messages_and_a2_review_response.md`,
`artifact/handoff/20261218-2151_committee_fig2_a2_layout_and_fig1_bridge_edits_response.md`,
`artifact/handoff/20261218-2306_committee_fig2_scope_reduction_and_kleverov_box_response.md`.

- [ ] **Finalize and promote Figure 2 Scope S1 (flat 2D triangles, no unit total).** User selected **Scope S1** (2-panel, flat 2D triangles, no unit-total constraint; prior Figure 2 files backed up in `figure/fig2/backup_20261218/` in `3a434f8`). Review rebuilt `figure/fig2/figure2_AB_draft.{svg,pdf,png}` (180 × 95 mm in working tree; 99 mm at HEAD), keep common-`T` plotting for multi-scaling Supplement (`README.md` notation now synced with `T = 1` table + general-`T` note), draft `text/result/figure2.md` (with entry multiplier `a_i b_j / √(r_i c_j)` in text), run cross-provider review before promoting to `figure/fig2/figure2.svg`, and update `artifact/decisions.md`.
- [ ] **Demoted Figure 2C/2D placement.** Move Uniform vs. Expression noiseless examples (formerly 2C; verify cross-record `V` identity with Fig. 1) to Supplement at a common `T`, and place the GDS workflow (formerly 2D) in Methods or the opening panel of Figure 3.
- [ ] **Protect hand-edited `figure2_AB_draft.svg` before regenerating.** Both `7a8e0c3` and a subsequent uncommitted save hand-edited `figure/fig2/figure2_AB_draft.svg`, while `figure/fig2/make_fig2_AB_draft.py:833` overwrites the entire SVG; commit the current SVG and update the generator to replace only named data groups (per `AGENTS.md`) before re-running it.
- [ ] **Archived Figure 2 drafts cleanup (low priority).** Old `panelA/`, `panelB/`, `figure2-proposed.*` and `caption_notes*.md` are tracked on `main` in `figure/fig2/backup_20261218/` (`panelA/`, `panelB/` and `caption_notes.md` are also on `backup/figure2-2026-11-30`); ask the user before deleting any tracked backup files.

- [ ] **Rename the package option `type = "expression"` to match "Empirical" (user, before submission).** The figures, captions, READMEs and text say "Empirical" since 2026-12-29. Then update the scripts that call the option (`figure/fig3/extract_data.R`, `figure/fig4/extract_data.R`, `figure/fig4A/`, `figure/fig5/source/`) and the figure reports (`figure/*/*.Rmd`), which still say "Expression".
- [ ] **State and prove the Marginal-Weighted Dual Simplex Theorem.** Figure 2C names it, but the text only derives the link. Write it with the text: assumptions (rank `k`, non-negative factorization, positive feasible marginals), `Ω D X = Σ`, the formulas for `H̃` and `W̃`, and that `X` determines `Ω` and `D`, and vice versa. The main statement is similar to the Dual Simplex Theorem of Kleverov et al.

## Figure 3 and Supplementary Figures

Context: `figure/fig3/README.md`, `figure/fig2S/README.md`, `text/result/figure3.md`, `artifact/handoff/20261220-2005_astra_fig3_fig4_narrative_review_response.md`.

- [ ] **Refresh restored Figure 3 artwork before submission (optional polish).** Expose the multiplicative-noise reversal in Panels D–E (e.g., log-ratio or magnified inset; separate noiseless `∅` if using log axes), harmonize `W`/`H` order (currently swapped between D and E; noise-model order and SNR labels done 2026-12-23), and label Panel B explicitly as raw vs. `Z` at SNR 10.
- [ ] **Correct three titles in Figures 3 and 2S.** Lower plot of 3A, 3B, and lower plot of 2S-A: the title says "Marginal-weighted matrix (Z), SNR 10", but the first facet is unscaled data (V_obs). Proposed: "Unscaled (V_obs) and marginal-weighted (Z) matrices, SNR 10". Found by the story review of 2026-12-27; the caption already says it correctly. 2S-A found by GPT-6.3-Astra on 2026-12-29. Change `figure/fig3/render_plots.R` as well.
- [ ] **Correct one sentence in `text/result/figure3.md:9`.** `Z` divides by the square roots of the marginals. Proposed: "...because dividing by the square roots of constant row and column marginals rescales..."; the conclusion stays the same (GPT-6.3-Astra, 2026-12-29, `artifact/handoff/20261229-1900_fig2S-4_marginals_review.md`).
- [ ] **Correct one sentence in `text/result/figure4.md:6`.** The remaining singular components do not "coincide with CA's standardized coordinates". Proposed: "...while the remaining singular components are those of CA's standardized Pearson residuals and give CA's principal coordinates." (same review).
- [ ] **Replace the old Figure 3 stub in `figure/figures.md`** with `figure/fig3/caption.md` once the author approves it.
- [ ] **Test the scalings under more simulation conditions.** Pilot: `artifact/simulation/20261223_expression_landa_unbalanced.md` (Expression and Landa separate when components are unbalanced). Compare Uniform, Expression, Landa, Homoskedastic and QVF with all four noise models, all SNRs, 20 seeds, and both projection and deconvolution error. Decide first which conditions go to a supplementary figure. Simulations belong in `../general_dual_simplex_experiment` (read only here). Conditions:
  - higher `k` (e.g. 5, 8, 12), and a fitted `k` that is too low or too high;
  - unbalanced components: marker number, abundance and RNA content, alone and combined, including combinations that add up instead of cancelling;
  - rare components: low mean abundance (e.g. 5%, 1%, 0.1%) or present in only a few samples, scored per component because the average error hides them;
  - similar components (shared markers, e.g. T-cell subtypes) and weak markers;
  - no pure samples or no pure features;
  - few samples (e.g. 20, 50, 100) and unequal sequencing depth.
- [ ] **Supplement renumbering & missing covariance figure.** Placeholders in use: X4 (`figure/fig4S/`, two asymmetric CA maps, cited in `text/result/figure4_draft.md`), X and X5 (Figure 5; X is `figure/fig5S2/`, all measurements; X5 is `figure/fig5S/`, t-SNE maps). Current `figure/fig2S/` (Homoskedastic and QVF, kept in supplement per 2026-12-21 decision) is stale in numbering and needs renumbering; create the planned covariance supplementary figure/table referenced by `text/result/figure1.md:59`.
- [x] **Resolve `/data/` archive checksum mismatch for Figures 1, 3 and 2S.** Done 2026-12-23: all three use the 0.49.0 archives (`1f68d68d…`, `a624cc24…`) and the affected text numbers are updated. `artifact/figures/fig1/20261217_figure1_verified_numbers.md` still describes the 0.47.0 archive.
- [ ] **Reconcile Figure 1 vs. Figure 3 binning.** Both now use 20 runs. Figure 1 ranks features within each run; Figure 3 pools ranks across runs (`figure/fig3/extract_data.R`). Mean shares differ by less than 0.02 percentage points, so describing both in Methods may be enough.

## Figures 4 and 5

Order since 2026-12-24: Figure 4 is correspondence analysis (`text/result/figure4.md`, `figure/fig4/`), Figure 5 is real data.

- [ ] **Finish Figure 4 (correspondence analysis, housetasks data).** Message chosen 2026-12-23: "CA draws the map; GDS finds its corners" (`artifact/decisions.md`). Six panels (A–F) since 2026-12-29 in `figure/fig4/`, with caption and Lead's draft of the text (`text/result/figure4_draft.md`); keep the figure and text short. Next: the user's review of the caption, and rewrite `text/result/figure4.md` to this message, including the `T = 1`, fixed-weight and `Z_0 = Z − √r √cᵀ` centering/rank bridge. Credit CA and latent budget analysis. Caption: 11.4% of the inertia, mostly Alternating and Official, is not shown at `k = 3`. Check the housetasks counts, and what one count means, in Kroonenberg & Lombardo (1999, the source named by `ade4`) and Thiessen, Rohlinger & Blasius (1994); neither has been opened (`figure/fig4/README.md`).
- [x] **Choose notation for the singular vectors.** Done 2026-12-28: `S` and `R` stay, and their rows are `S_{i·}` and `R_{i·}`, so they no longer look like the row marginal `r_i` (`artifact/decisions.md`). Applied in Figure 4C, its caption, `text/result/figure4_draft.md` and the `README.md` notation; Figure 2B shows only whole matrices and needs no change.
- [x] **Settle `n`.** Done 2026-12-29: the total count in Figure 4 is `N`; `n` stays the number of columns (Figure 2). `text/result/figure4.md` still uses `n` for the total.
- [x] **Decide on Supplementary Figure X4-C.** Done 2026-12-29: removed, because Figure 4E shows the same map.
- [ ] **Cite Greenacre's textbook in `text/result/figure4.md`** for "standardized residuals" only; "standardized Pearson residuals" is our own term. In the same file, check "CA's standardized coordinates" (Figure 4E–F shows principal coordinates) and the title ("recapitulate" → "recapitulates").
- [ ] **Say "marginals" and "proportion" in Supplementary Table 1.** It still says "sums" and "shares"; Figure 5 and its Results text were changed on 2026-12-28.
- [ ] **Finish Figure 5 (TCGA-HNSC).** Layout approved 2026-12-27 (`figure/fig5/`, `artifact/decisions.md`); since 2026-12-28 the fit of tumors + normal tissues with a 99% distance filter, k = 12. The Results draft and Supplementary Figures X (`figure/fig5S2/`, replaces X and Y) and X5 (`figure/fig5S/`) describe this fit. Next: update `figure5_reproduce.Rmd`, which still reproduces the former fit; write the Methods (facts are in the comment of `text/result/figure5_TCGA_draft.md`), number the supplementary figures, then hand edits in `figure/fig5/figure5.svg`. The comparison of Expression and Uniform sums is drafted as Supplementary Table 1 (`text/result/supplementary_table1_draft.md`, stored fits). Not planned: more solver starts, new fits.
- [ ] **Run a half-split test on the Figure 5 fit.** Asked by the user on 2026-12-28. The current fit (546 samples, 99% distance filter, k = 12, steps of 0.001) has only 8 random starts; the half splits in Supplementary Table 1 belong to the former fits. Needs new fits: estimate the time first and ask before running. Earlier design: 5 stratified, balanced splits, corners count as found at r ≥ 0.5; decide how to split the 44 normal tissues and whether to filter genes within each half. Then replace the sentence on untested stability in `text/result/figure5_TCGA_draft.md`.
- [ ] **Decide the name of C5 in Figure 5.** Suggested: "Airway epithelium" (ciliated and secretory genes); C6 would become C5. Postponed by the user on 2026-12-28.
- [ ] **Link the text to Figure 4.** Mention CA once in the Figure 2 text and caption (Panel 2D already does), and say in the Figure 3 text that Expression and Landa nearly coincide here because the simulated components are balanced (`artifact/simulation/20261223_expression_landa_unbalanced.md`).

## Discussion

- [ ] **Say how to choose the sums and k for new data.** Strongest objection of the 2026-12-27 review. Idea, as advice and not a tested rule: choose sums by the expected noise; choose k by split halves and agreement of random starts before looking at clinical data; fit a second choice of sums and report which corners depend on it. Say openly that k = 12 was chosen after inspecting fits and met no full set of preset criteria.

## Repository and workflow

Context: `artifact/workflow/20261218_workflow_improvement_report.md`.

- [ ] **Text-size compliance check (NRJ 5–7 pt limit).** `data/reference/NRJs-guide-to-preparing-final-artwork.pdf` caps text at 5–7 pt with no 8 pt exception. Current SVGs exceed 7 pt in 8 pt (`2.822 mm`) panel letters across Figures 1, 2 draft, 2S and 3 (`figure/fig1/assemble_layout.py:193,201`, `figure/fig3/assemble.py:81`, `figure/fig2/figure2_AB_draft.svg`) plus `figure2_AB_draft.svg` panel titles (7.2 pt) and the `Ω M X = Φ Ṽ Ψᵀ = Σ` equation (7.1 pt). Adjust to <= 7 pt on the next figure edit (or confirm an explicit house exception before submission).
- [ ] **Commit remaining uncommitted work.** Inventory and commit remaining untracked/modified files (`text/method/method.md`, `artifact/figures/fig2/20261218_figure2_scope_s1_handoff.md`, working-tree edits in `figure/fig1/`, `figure/fig2/`, `renv.lock`, and verify Git recoverability of `figure/extra/backup_weighted_center/` before any cleanup).
- [ ] **Optional workflow follow-ups.** Decide on adding P1 `script/verify-svg.py`, revising `artifact/handoff/` retention in `AGENTS.md`, archiving duplicate `Tool` workspace, and updating old profile names in `../general_dual_simplex/CLAUDE.md`.
- [ ] **Verify `GeneralDualSimplex` 0.49.0 `renv.lock` migration.** HEAD `renv.lock` is `0.38.0`, while the working-tree `renv.lock` and installed package are version `0.49.0` (local checkout HEAD `69f2b577`). Confirm whether to commit the `0.49.0` lockfile (with before/after numerical diff and cross-provider review for regenerated figures due to the 0.48.0 `(a, b) ↔ (r, c)` swap `a2074f69` and 0.49.0 generator renumbering `14219aea`) or revert `renv.lock`.
