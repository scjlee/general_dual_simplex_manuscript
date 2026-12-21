# To do

Open decisions and tasks. Tick when done and record the outcome in
`artifact/decisions.md`.

## Figure 1

Context: `figure/fig1/README.md`, `artifact/20261217_figure1_verified_numbers.md`,
`artifact/handoff/20261218-2151_committee_fig2_a2_layout_and_fig1_bridge_edits_response.md`.

- [ ] **Revise `text/result/figure1.md` (bridge + committee fixes) and commit `figure/fig1/caption.md`.**
  - **Line 3 (heading) & lines 37–40, 46, 48, 66–67:** Prefix with `"Uniform Sinkhorn scaling"` (soften heading to *"Uniform Sinkhorn scaling can concentrate noise in low-expression features"*) so it does not clash with generalized Sinkhorn scaling in Figure 2.
  - **Lines 5–7 (opening):** Define uniform Sinkhorn scaling; state that equal totals make row- and column-normalized views proportional *and* give constant leading singular vectors so one SVD provides `(k - 1)`-D coordinates for both simplex planes within the estimated subspaces; keep `"subspaces"` (needed by lines 26–37 / Fig. 1C) and mention reversing the scaling.
  - **Lines 5–16 (solver provenance):** Distinguish the published DualSimplex solver from the `GeneralDualSimplex` uniform-marginal implementation evaluated in the archive until solver equivalence is verified.
  - **Line 35, 48, 62, 65–67, 70 (evidence precision):** Frame deconvolution vs. projection RMSE gap as *consistent with* extra fitting/post-processing error (not an additive decomposition); note uniform row multipliers depend on column-weighted totals (not strictly raw rank); remove causal `"Because"` at line 62; state Fig. 1F shows aggregate bin dominance (and column scaling also acts); restrict line 70's variance statement to `SNR 10`.
  - **Line 46:** Replace *"indicating increased signal–noise separation"* with either ending after the ratio or *"greater relative separation between the third and fourth singular values"*.
  - **Line 50:** Restore the paired exclusion of 4 clipped Normal runs with an all-zero feature in Fig. 1E–F (16 retained runs vs. 20 in Fig. 1B–D).
  - **Line 59 (covariance citation):** Create the planned covariance supplementary figure/table (currently cited `Supplementary Fig. 2` does not exist yet; current `figure/fig2S/` is stale and will be renumbered), and scope *"every condition"* to *"every noise model at SNR 10, before and after scaling"* (max mean `0.18` percentage points in `artifact/20261217_figure1_verified_numbers.md` §4).
  - **Line 71 (closing bridge to Fig. 2):** Do **not** claim uniform totals are *"a key source of noise sensitivity"* (Fig. 1 never compares scalings and Uniform beats Expression 80/80 on `H` under Mul) and do **not** claim unequal totals break single-SVD subspace estimation. Instead, motivate asking whether alternative totals could help when low-expression features are noise-dominated, note unequal totals *generally* break proportionality, and ask whether linked dual simplices and simultaneous constant-first-coordinate + diagonal-link SVD coordinates persist under arbitrary positive scalings (Fig. 2).
  - **`figure/fig1/caption.md:8–11`:** Restrict the `‖Z‖²_F - 1` equivalence strictly to the standardized/scaled curves (not Raw).
- [ ] **Minor SVG label polish.** Update `Kleverov et al. (2026)` in Panel 1A
  and `i` / `σ_i` axis labeling in Panel 1D left (flagged in session `46c64061`).
- [ ] **Standalone 1D plots.** Decide whether untracked
  `figure/fig1/panelD/standalone/fig1d-{all,perturbed,selected}-models.{png,svg}`
  should be committed or removed.

## Methods (`text/method/method.md`)

Context: `text/method/method.md`,
`artifact/handoff/20261218-2151_committee_fig2_a2_layout_and_fig1_bridge_edits_response.md`.

- [ ] **Fix clipped normal noise formula (`text/method/method.md:31–33`).** Replace unshifted `ε ~ N(0, σ²)` with the implemented mean-preserving shift before clipping (`ApplyNormalNoise`, `artifact/20261217_figure1_verified_numbers.md` §6) so `E[V_obs,ij] = V_ij`.
- [ ] **Fix NB variance formula & SNR calibration wording (`text/method/method.md:37–39, 46–50`).** Include the squared depth factor in NB count variance (`d_NB V_ij + φ_NB (d_NB V_ij)²`, fixing typos `Poission` / `f_Poission`), and distinguish pooled calibration across features/replicates from single-run realized variance.
- [ ] **Align GDS inputs & scaling routes (`text/method/method.md:54–77`).** Add `rank k` as an explicit input; align with the canonical `README.md` convention (`T = 1` table + general-`T` scaling note: `S_{1,*} = (√r)^T / √T`, `R_{1,*} = (√c)^T / √T`, `Φ_{1,*} = T^{-1/2} 1_m^T`, `Ψ_{1,*} = T^{-1/2} 1_n^T`, `∑_j M_{jj} = T`, `Z = (√(mn)/T) Ṽ` under Uniform, `Ṽ = V` directly under Expression; note `ScaleDSO` scales to `T = 1` and `dual_gsvd` returns `r`, `c`, `Φ` and `Ψ` in the `T = 1` convention whatever the input total); distinguish theoretical arbitrary positive scaling `(a, b)` from the current `ScaleDSO` interface (named methods + feasible prescribed marginals `(r, c)`, `R/dso-scaling.R:173–238, 270–304`), state connected-support / feasibility conditions, and note the scaling ↔ separable-weight SVD equivalence proof (`artifact/handoff/20261218-1638_committee_fig2_messages_and_a2_review_response.md` §2C).
- [ ] **Document Figure 3 / Supplement 2S scalings in `text/method/method.md` (flagged by Opus 5.5 review M3).** Add the Landa `Q/σ₁` embedding and its induced Perron–Frobenius marginals `(l², h²)`, the positive rank-1 identity between Expression `Z` and normalized Poisson bi-whitening, and descriptions of Homoskedastic and QVF scaling (`text/result/figure3.md` currently points to `(Methods)` for these).

## Figure 2

- [ ] **Review Panel 2C, then reconvene Opus and Neon on Panel 2D.** Visual draft `figure/fig2/figure2_C_simple.png`, editable master `figure/fig2/figure2_C_simple.svg`. Ask the committee to address the user's rationale for showing the archived Random case. The similarity to Uniform illustrates that the simplex structure remains recognizable under a feasible random scaling. A dramatic change was never the purpose of that example. Wait for the user's 2C review before starting the committee discussion.

Context: `figure/fig2/README.md`, `artifact/20261218_figure2_option_a2_layout.md`,
`artifact/handoff/20261218-1638_committee_fig2_messages_and_a2_review_response.md`,
`artifact/handoff/20261218-2151_committee_fig2_a2_layout_and_fig1_bridge_edits_response.md`,
`artifact/handoff/20261218-2306_committee_fig2_scope_reduction_and_kleverov_box_response.md`.

- [ ] **Finalize and promote Figure 2 Scope S1 (flat 2D triangles, no unit total).** User selected **Scope S1** (2-panel, flat 2D triangles, no unit-total constraint; prior Figure 2 files backed up in `figure/fig2/backup_20261218/` in `3a434f8`). Review rebuilt `figure/fig2/figure2_AB_draft.{svg,pdf,png}` (180 × 95 mm in working tree; 99 mm at HEAD), keep common-`T` plotting for multi-scaling Supplement (`README.md` notation now synced with `T = 1` table + general-`T` note), draft `text/result/figure2.md` (with entry multiplier `a_i b_j / √(r_i c_j)` in text), run cross-provider review before promoting to `figure/fig2/figure2.svg`, and update `artifact/decisions.md`.
- [ ] **Demoted Figure 2C/2D placement.** Move Uniform vs. Expression noiseless examples (formerly 2C; verify cross-record `V` identity with Fig. 1) to Supplement at a common `T`, and place the GDS workflow (formerly 2D) in Methods or the opening panel of Figure 3.
- [ ] **Protect hand-edited `figure2_AB_draft.svg` before regenerating.** Both `7a8e0c3` and a subsequent uncommitted save hand-edited `figure/fig2/figure2_AB_draft.svg`, while `figure/fig2/make_fig2_AB_draft.py:833` overwrites the entire SVG; commit the current SVG and update the generator to replace only named data groups (per `AGENTS.md`) before re-running it.
- [ ] **Archived Figure 2 drafts cleanup (low priority).** Old `panelA/`, `panelB/`, `figure2-proposed.*` and `caption_notes*.md` are tracked on `main` in `figure/fig2/backup_20261218/` (`panelA/`, `panelB/` and `caption_notes.md` are also on `backup/figure2-2026-11-30`); ask the user before deleting any tracked backup files.

## Figure 3 and Supplementary Figures

Context: `figure/fig3/README.md`, `figure/fig2S/README.md`, `text/result/figure3.md`, `artifact/handoff/20261220-2005_astra_fig3_fig4_narrative_review_response.md`.

- [ ] **Refresh restored Figure 3 artwork before submission (optional polish).** Expose the multiplicative-noise reversal in Panels D–E (e.g., log-ratio or magnified inset; separate noiseless `∅` if using log axes), harmonize `W`/`H` order (currently swapped between D and E), noise-model order (`Normal, Poisson, NB, Mul`), and SNR labels (`10`, `1`) with Figure 1, and label Panel B explicitly as raw vs. `Z` at SNR 10.
- [ ] **Supplement renumbering & missing covariance figure.** Current `figure/fig2S/` (Homoskedastic and QVF, kept in supplement per 2026-12-21 decision) is stale in numbering and needs renumbering; create the planned covariance supplementary figure/table referenced by `text/result/figure1.md:59`.
- [ ] **Resolve `/data/` archive checksum mismatch for Figures 1, 3 and 2S.** `/data/k3_simulation_balanced-population.rds` (`1f68d68d…` now, recorded as 0.49.0 in working-tree Figure 1 provenance, vs `eea9198b…` recorded in `artifact/20261217_figure1_verified_numbers.md:12` and `figure/fig3/panelA/package_commit.txt:8`) and `/data/k3_simulation_balanced-population_homo_QVF.rds` (`a624cc24…` now vs `8837d476…` recorded in `figure/fig2S/panelA/package_commit.txt:8–9`) have been replaced on disk. Recheck Figure 1 verified numbers against `1f68d68d…`; for Figures 3 and 2S, saved panel inputs still render, so decide whether to stay on saved inputs or re-extract with numerical diff and cross-provider review.
- [ ] **Reconcile Figure 1 vs. Figure 3 binning & Normal run count.** `figure/fig1/figure1_components.Rmd:244–265` uses within-run expression-rank bins (16 paired Normal runs in 1E–F), whereas `figure/fig3/extract_data.R:87–105, 126–146` filters inactive features and uses pooled ranks across runs and scaling series (20 seeds).

## Figures 4 and 5

- [ ] **Design and draft Figure 4 (CA connection + classical contingency education data + Poisson noise link to Fig. 3).** Select an education contingency table with sufficient category diversity and stable, interpretable GDS simplices beyond textbook CA (using normalized profiles, masses `M`, and barycentric coordinates `B_ss, B_fs` rather than deconvolution's sum-to-one `H`), include fair scaling sensitivity checks, and fix the stale CA draft's `T = 1`, fixed-weight, and `Z_0 = Z − √r √cᵀ` centering/rank bridge.
- [ ] **Design and draft Figure 5 (real TCGA data analysis).** Define input scale/estimand (raw counts vs. CPM/depth-normalized vs. TPM; RNA- vs. cell-fraction distinction), compare Uniform vs. Expression (and ideally Homoskedastic/QVF) GDS plus an external deconvolution baseline against independent non-expression validation (e.g., DNA-based tumor purity or pathology), and test gene-filtering robustness.

## Repository and workflow

Context: `artifact/20261218_workflow_improvement_report.md`.

- [ ] **Text-size compliance check (NRJ 5–7 pt limit).** `figure/fig1/reference/artwork-guide.pdf` (byte-identical to `data/NRJs-guide-to-preparing-final-artwork.pdf`) caps text at 5–7 pt with no 8 pt exception. Current SVGs exceed 7 pt in 8 pt (`2.822 mm`) panel letters across Figures 1, 2 draft, 2S and 3 (`figure/fig1/assemble_layout.py:193,201`, `figure/fig3/assemble.py:81`, `figure/fig2/figure2_AB_draft.svg`) plus `figure2_AB_draft.svg` panel titles (7.2 pt) and the `Ω M X = Φ Ṽ Ψᵀ = Σ` equation (7.1 pt). Adjust to <= 7 pt on the next figure edit (or confirm an explicit house exception before submission).
- [ ] **Commit remaining uncommitted work.** Inventory and commit remaining untracked/modified files (`text/method/method.md`, `artifact/20261218_figure2_scope_s1_handoff.md`, working-tree edits in `figure/fig1/`, `figure/fig2/`, `renv.lock`, and verify Git recoverability of `figure/extra/backup_weighted_center/` before any cleanup).
- [ ] **Optional workflow follow-ups.** Decide on adding P1 `script/verify-svg.py`, revising `artifact/handoff/` retention in `AGENTS.md`, archiving duplicate `Tool` workspace, and updating old profile names in `../general_dual_simplex/CLAUDE.md`.
- [ ] **Verify `GeneralDualSimplex` 0.49.0 `renv.lock` migration.** HEAD `renv.lock` is `0.38.0`, while the working-tree `renv.lock` and installed package are version `0.49.0` (local checkout HEAD `69f2b577`). Confirm whether to commit the `0.49.0` lockfile (with before/after numerical diff and cross-provider review for regenerated figures due to the 0.48.0 `(a, b) ↔ (r, c)` swap `a2074f69` and 0.49.0 generator renumbering `14219aea`) or revert `renv.lock`.
