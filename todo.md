# To do

Open decisions and tasks. Tick when done and record the outcome in
`artifact/decisions.md`.

## Figure 1

Context: `figure/fig1/README.md`, `artifact/20261217_figure1_verified_numbers.md`.

- [ ] **Commit Figure 1 prose and caption.** Review and commit uncommitted
  `text/result/figure1.md` and `figure/fig1/caption.md` (plus any Figure 1 →
  Figure 2 bridge edits selected from `artifact/20261218_figure2_redesign_drafts.md`).
- [ ] **Minor SVG label polish.** Update `Kleverov et al. (2026)` in Panel 1A
  and `i` / `σ_i` axis labeling in Panel 1D left (flagged in session `46c64061`).
- [ ] **Standalone 1D plots.** Decide whether untracked
  `figure/fig1/panelD/standalone/fig1d-{all,perturbed,selected}-models.{png,svg}`
  should be committed or removed.

## Figure 2

Context: `figure/fig2/README.md`, `artifact/20261218_figure2_redesign_drafts.md`,
`artifact/handoff/20261218-0346_committee_figure2_redesign_drafts_response.md`.

- [ ] **Select Figure 2 redesign direction.** Choose Panel A (**Option A1**
  merged dual cones vs. **Option A2** flat matrices + marginal bars) and whether
  to include the Panel C relative row-multiplier strip, then promote the final
  master and update `figure/fig2/README.md` and `artifact/decisions.md`.
- [ ] **Text–figure sync on promotion.** Update stale `"Fig. 3"` references to
  `"Fig. 4"` in `figure/fig2/caption_notes_cone_draft.md` (and `caption_notes.md`
  / `caption_notes_proposed.md` as applicable), and define how hand edits
  survive `make_fig2_cone_draft.py` regeneration.
- [ ] **Old panel drafts.** Delete `figure/fig2/panelA/` and `panelB/`
  (2026-11-19 drafts, superseded by `figure2.svg`; kept on branch
  `backup/figure2-2026-11-30`), and superseded `figure2-proposed.*` once no
  longer needed. Ask the user before deleting.

## Figure 3

- [ ] **Define and draft Figure 3.** Reserved slot between Figure 2 and Figure 4
  (`8086faa`).

## Figure 4 and Supplementary Figure 2S

Context: `figure/fig4/README.md`, `figure/fig2S/README.md`.

- [ ] **Supplement naming.** Decide whether to rename `figure/fig2S/` to align
  with Figure 4 (`8086faa`).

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
