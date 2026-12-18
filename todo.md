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

- [ ] **Fix clipped normal noise formula (`text/method/method.md:29–31`).** Replace unshifted `ε ~ N(0, σ²)` with the implemented mean-preserving shift before clipping (`ApplyNormalNoise`, `artifact/20261217_figure1_verified_numbers.md` §6) so `E[V_ij] = V*_ij`.
- [ ] **Fix NB variance formula & SNR calibration wording (`text/method/method.md:35–37, 44–48`).** Include the squared depth factor in NB count variance (`d_NB V*_ij + φ_NB (d_NB V*_ij)²`, fixing typos `Poission` / `f_Poission`), and distinguish pooled calibration across features/replicates from single-run realized variance.
- [ ] **Align GDS inputs & scaling routes (`text/method/method.md:52–75`) and `README.md` notation.** Add `rank k` as an explicit input, drop the `sum Ṽ = 1` requirement in Figure 2 / sync `README.md` (`1/√T` constant first coordinate where `T = ∑_{ij} Ṽ_{ij}`, `M` component totals summing to `T`, `Z = (√(mn)/T) Ṽ` under Uniform, `Ṽ = V*` directly under Expression; note `ScaleDSO` still normalizes to unit sum internally), distinguish theoretical arbitrary positive scaling `(a, b)` from the current `ScaleDSO` interface (named methods + feasible prescribed marginals `(r, c)`, `R/dso-scaling.R:173–238`), state connected-support / feasibility conditions, and note the scaling ↔ separable-weight SVD equivalence proof (`artifact/handoff/20261218-1638_committee_fig2_messages_and_a2_review_response.md` §2C).

## Figure 2

Context: `figure/fig2/README.md`, `artifact/20261218_figure2_option_a2_layout.md`,
`artifact/handoff/20261218-1638_committee_fig2_messages_and_a2_review_response.md`,
`artifact/handoff/20261218-2151_committee_fig2_a2_layout_and_fig1_bridge_edits_response.md`.

- [ ] **Build and promote Figure 2 Option A2 (without `sum Ṽ = 1`).** User selected **Option A2** (flat matrices + marginal bars, 4 panels, publisher full-page size budget) and dropped the `sum Ṽ = 1` requirement; prior Figure 2 files backed up in `figure/fig2/backup_20261218/`. Review Panels A–B prototype (`figure/fig2/figure2_AB_draft.{svg,pdf,png}`), extend to full Panels A–D, verify Panel C cross-record `V*` identity with Fig. 1 (`project.R` Expression vs. Fig. 1 Uniform), draft `text/result/figure2.md`, run cross-provider review (required because dropping `sum Ṽ = 1` changes formulas), then promote and update `figure/fig2/README.md` and `artifact/decisions.md`.
- [ ] **Text–figure sync on promotion.** Update stale `"Fig. 3"` references to
  `"Fig. 4"` in `figure/fig2/caption_notes_cone_draft.md` (and `caption_notes.md`
  / `caption_notes_proposed.md` as applicable), and define how hand edits
  survive generator regeneration.
- [ ] **Old panel drafts.** Delete `figure/fig2/panelA/` and `panelB/`
  (2026-11-19 drafts, superseded by `figure2.svg`; kept on branch
  `backup/figure2-2026-11-30`), and superseded `figure2-proposed.*` once no
  longer needed. Ask the user before deleting.

## Figure 3

- [ ] **Define and draft Figure 3.** Reserved slot between Figure 2 and Figure 4
  (`8086faa`); undecided among 3 candidates: (1) CA connection + classical categorical data, (2) real biological data (e.g., TCGA HNSC), or (3) promoting current Figure 4 simulations (recommended first by committee).

## Figure 4 and Supplementary Figures

Context: `figure/fig4/README.md`, `figure/fig2S/README.md`.

- [ ] **Supplement renumbering & missing covariance figure.** Current `figure/fig2S/` is stale and needs renumbering; create the planned covariance supplementary figure/table referenced by `text/result/figure1.md:59`.
- [ ] **Reconcile Figure 1 vs. Figure 4 binning & panel ordering (if Candidate 3 is promoted).** `figure/fig1/figure1_components.Rmd:244–265` uses within-run expression-rank bins (16 paired Normal runs), whereas `figure/fig4/extract_data.R:87–105, 126–146` filters inactive features and uses pooled ranks across runs and scaling series; Fig. 4 also differs in NB/Mul order and swaps `W`/`H` order between D and E.

## Repository and workflow

Context: `artifact/20261218_workflow_improvement_report.md`.

- [ ] **Commit uncommitted notes and handoffs.** Inventory and commit remaining
  untracked files (`artifact/20261202..1218_*`, `artifact/20261206_method.md`,
  committee handoffs, and verify Git recoverability of
  `figure/extra/backup_weighted_center/` before any cleanup).
- [ ] **Optional workflow follow-ups.** Decide on listing Poppler in
  `README.md`, adding P1 `script/verify-svg.py`, revising `artifact/handoff/`
  retention in `AGENTS.md`, archiving duplicate `Tool` workspace, and updating
  old profile names in `../general_dual_simplex/CLAUDE.md`.
- [ ] **Deferred `GeneralDualSimplex` 0.48.0 migration.** Do not upgrade
  manuscript `renv` (`0.38.0`) globally; migrate per figure when its data are
  next regenerated, with before/after numerical diff and cross-provider review
  due to the `(a, b) ↔ (r, c)` meaning swap (`adc58ef`).
