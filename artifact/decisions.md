# Decisions

## 2026-10-09 — Start the manuscript repository with setup only and a new history

Context: the user split `scjlee/dual_simplex_functional` into three
independent repositories: experiments (full history kept), the
`GeneralDualSimplex` R package, and this manuscript repository. The
decisions behind the split are in the experiment repository's
`artifact/decisions.md`, entries from 2026-10-05 and 2026-10-09.

Options: start the manuscript from the old tracked TeX file, or start
empty. The old TeX file is a slide deck, not a paper draft.

Decision (user, 2026-10-05): setup only. This repository starts a new
history with a README, agent rules, this record and local tools. It does
not inherit the slide deck. No manuscript format or scientific content is
chosen yet.

Evidence: at setup, the experiment transition branch is at
`fe436483d4f394d3312d4bf02cd9938ab534fe3b`, and GeneralDualSimplex 0.1.0
is at `aa2717e59b098bcc31995d3dde5ab021aca6d087`. Its 13 standalone
reports were rendered at that experiment commit; the old and new reports
agree on every verdict.

Revisit if: the user chooses a manuscript format, or the experiment
repository is renamed on GitHub (README names it
`scjlee/dual_simplex_functional`).

## 2026-10-25 — One AGENTS.md for Claude and Codex; lead and reviewer roles; package .ai is read-only

Context: the user will not implement code here and now plans to use only
Claude and Codex, for figures, writing discussion and language checks.
Figure work moved here from the package repository (package
`.ai/decisions.md`, entry of 2026-10-25; handover
`.ai/20261025_fig1A-handover.md`). The user may retire the experiment
repository, so the rules do not name it.

Options: keep per-agent files (CLAUDE.md, CODEX.md, GEMINI.md); merge
them into one AGENTS.md.

Decision (user, 2026-10-25): one AGENTS.md. CLAUDE.md only imports it;
CODEX.md and GEMINI.md are deleted. Roles are lead (usually Claude) and
reviewer (usually Codex, read-only). Package `.ai/` is read-only and is
cited by note path and package commit. New Figures and Language-check
sections. Pushes only when the user asks. Second-provider review for
mathematical, evidence or figure-data changes, not for language checks.
Changes were written by the package thinking partner at the user's request.

Evidence: proposal in the package repository,
`.ai/20261025_manuscript-agents-md-proposal.md` (commit
21e061c1affa137fae3abb067ef968e2d3d6fb59), with the experiment-repository mentions removed as the user
asked. README "Working here" now points to AGENTS.md and says the figure R
environment is not set up yet.

Revisit if: the renv for figures is set up (update README), the
experiment repository is retired or kept (README still records it as setup
history and as the source of `script/`), or another agent type joins.

## 2026-10-25 — Manuscript renv with GeneralDualSimplex and legacy DualSimplex; experiment repo marked legacy pilot study

Context: the user asked to clean up this repository, approved the proposed
figure packages, asked to add the legacy DSO package
(`artyomovlab/dualsimplex`), and has not decided whether to retire the
experiment repository.

Options for the experiment repository: drop it from the rules, keep it as
the evidence source, or mark it as a legacy pilot study.

Decision (user, 2026-10-25): mark it as a legacy pilot study, read only, cited
by full commit, not developed further. The renv holds GeneralDualSimplex (local
install), DualSimplex (GitHub), ggplot2, patchwork, scales and svglite. Panel A
moved here as `figure/fig1/panelA/`; the handover note is
`artifact/20261025_fig1A-handover.md`. README rewritten (related repositories,
layout, R environment, tools); AGENTS.md lists the legacy sources.
Written by the package thinking partner at the user's request.

Evidence: R 4.5.3, Bioconductor 3.22, 90 packages in `renv.lock`.
GeneralDualSimplex 0.28.0 is `Source: Local` with no commit, so figure scripts
write `package_commit.txt` (package checkout at
156152b445d9e511e3bcf0080d8344b38fd2122b, no uncommitted `R/` or `src/`
changes; package code unchanged since e73fef4620adf03da7c46cbf2101724194adc329).
DualSimplex 1.2 is pinned at 089c982f8ea41e60365675c8e8013d095c3e5eaf; limma
3.66.0 and Biobase 2.70.0 come from Bioconductor. Rerunning `points.R` here
reproduced `tiles.csv` and `points_frac0.1_seed1.csv` byte for byte (oracle RMSE
uniform 0.0815, expression 0.0634). `fig1A.svg` is the user-edited master
(V* = WH, V); previews re-rendered from it and inspected. The ignored scratch
folder `out/step5c/` (2026-10-09 setup push record) was left in place: its
deletion was blocked by a permission check.

Revisit if: the user retires or revives the pilot study, package commits are
pushed routinely (pin GeneralDualSimplex by GitHub commit), or `make_fig1A.py`
is changed to update data groups by id (needed before it runs again).

## 2026-10-25 — Preserve Figure 1A labels during data refresh; use V* for signal and V for observations

Context: the user requested a generator that updates data groups inside the
hand-edited master and notation aligned between Figure 1A and README.
README used V for ground truth, while the figure used V* for signal and V
for observed data.

Options: change the figure's symbols to README's convention, or retain the
figure's symbols and update README. For SVG updates, serialize the complete
document or replace only the named data-group contents.

Decision (user): retain V* = WH for the true signal and V for observed data.
README now uses that convention and explicitly limits its existing noiseless
formulas to V = V*. The generator replaces only contents of the four heatmap
and two scatter groups by id, preserving their attributes and every byte
outside them. Labels remain part of the hand-edited master; the generator
prints RMSE for separate label checks.

Evidence: `artifact/20261025_fig1A-update-verification.md` records checks
against manuscript commit `cfe53929a7c2a5f891dbcdcd2145af6bb0a062a7`.
All text contents and query boxes are unchanged; the before/after PNGs are
byte-identical and were opened. Figure data and theoretical formulas did not
change.

Revisit if: data change (check the RMSE labels separately), the target group
ids change, or a noisy theoretical model is introduced.

## 2026-10-26 — Figure 1A shows noisy genes, mixed-sample heatmaps and a generic noise step

Context: the user requested upright matrix letters, one Noise box without
model parameters, RMSE labels above the plots, noisy gene projections with
colored markers and grey background, dashed pure simplex outlines, and
heatmaps that show linear mixtures rather than nearly pure samples.

Options: keep the H-oracle point clouds or plot observed gene profiles;
select nearly pure or interior mixture samples for the heatmaps; show a
model-specific or generic observation step.

Decision (user): show noisy gene profiles and a generic Noise step. The
existing illustrative simulation is retained. Each scaling projects every
nonzero observed gene into its estimated GSVD plane; the true component
profiles define the dashed triangle in that same plane. Marker components
use green, pink and gold. Interior samples replace the nearly pure heatmap
selection. Matrix letters are upright. The retained metric is labelled
H oracle RMSE and moved above each plot; the caption explicitly defines its
sample-side target. The SVG is edited by id and remains master.

Evidence: `artifact/20261026_fig1A-gene-simplex.md` gives the derivation,
caption draft, source paths, data roles and validation. Data were generated
with GeneralDualSimplex 0.28.0 at package checkout
`af56ff97da8e38af7c304513c5d26f1c2ff0c910`, no dirty `R/` or `src/`
changes; those directories are unchanged since the installed-package commit
`156152b445d9e511e3bcf0080d8344b38fd2122b`. Data reproduce byte-for-byte,
the generator preserves the edited master on rerun, and refreshed PNG and
PDF previews pass the layout checks. A fresh Advisor - Claude reviewer
approved the math, evidence, data and opened PNG; minor caption and legend
legibility fixes were then applied. These remain illustrative data, not a
benchmark conclusion about scaling methods.

Revisit if: a different observation model is chosen, a gene-side error
metric replaces the H metric, or new data require updated labels.

## 2026-10-26 — Increase illustrative Figure 1A noise and label the nonconstant plane 2/3

Context: the user liked the revised figure and requested more noise to make
the weighting difference clearer, axis numbering 2/3 because dimension 1
is constant, and no further reviewer.

Options: retain the existing sampling fraction 0.1, or lower it to increase
relative sampling noise. Fixed-seed trials used 0.05, 0.04 and 0.02.

Decision: use 0.04 as the generator default. This preserves readable
triangles with more visibly scattered points under uniform weighting; the
0.02 trial nearly erased the geometry. Keep the latent mixture and seed,
all genes, the shared scale rule, and the rigid orientation. Rename the
axes Projection 2 and Projection 3 and update both H oracle RMSE labels.
The labels name the nonconstant plane; the caption records its rotation.
No fresh reviewer was launched, following the user's explicit instruction.

Evidence: `artifact/20261026_fig1A-noise-and-axes.md` records the trial
selection, values, package provenance, current caption addition, and
validation. Sources are the generated `projection_metrics.csv` and RDS
under `figure/fig1/panelA/`, produced by GeneralDualSimplex 0.28.0 at
`af56ff97da8e38af7c304513c5d26f1c2ff0c910` with no dirty R/src changes.
This is an appearance-selected illustrative example, not a new benchmark
conclusion. The final PNG was opened; text and point extents pass the
Inkscape checks.

Revisit if: the user wants unrotated singular axes, a different noise model,
or a representative multi-seed performance comparison.

## 2026-10-26 — Fit Figure 1A projections independently and remove k beside H

Context: the user asked whether triangle sizes were deliberately similar,
wanted the expression projection enlarged to make the comparison clearer,
and requested removal of k to the left of H.

Options: retain one shared display scale or fit each full cloud and its
triangle separately. The earlier renderer did not normalize triangle sizes;
it used one common coordinate range.

Decision: fit each projection independently, retaining equal aspect and all
points. Magnify the entire gene cloud and its triangle together. Add
“Separate plot scales” to the legend and update the caption interpretation.
Remove SVG text object label_H_rows. Data and metric values are unchanged.

Evidence: `artifact/20261026_fig1A-separate-scales.md` records the scope,
caption amendment and checks against manuscript commit
`e37dac1b8714c0d87d7a9148f0ac8f4ede5dd72e`. The six data files retain their
hashes; text and point extents fit. The final PNG was opened and inspected.
No new reviewer was launched for this minor display change.

Revisit if: absolute coordinate sizes need to be compared across panels,
or the user requests shared scales again.

## 2026-10-26 — Define which changes skip second-provider review; exempt illustrative figure data

Context: AGENTS.md required review for "substantive" mathematical,
evidence or figure-data changes but did not define "substantive". The
user asked whether any rule lets an agent skip review for small changes.

Options: keep the undefined term; define exemptions by size; define them
by what the change can affect; also exempt illustrative figure data or not.

Decision (user, 2026-10-26): exemptions depend on what a change can
affect, not on its size. A change skips review only if it cannot alter a
formula, a claim or a cited number. Exempt: wording, typos, layout, colour,
fonts, label position, file moves, README or AGENTS.md edits, and
illustrative figure data that no claim relies on and whose caption draft
says it is illustrative. Any other change to a generator's data or
parameters needs review. A skipped review is recorded as
"No review: <reason>" at the end of the commit message. If unsure, review.
A house rule was added.

Evidence: AGENTS.md, Agents section and House rules (this edit).

Revisit if: an exempt change later turns out to alter a result or claim,
or illustrative figure data becomes backed by a cited result.

## 2026-10-26 — Figure 1 after B: raw noise (C), true vs projected H (D), replicated RMSE (E)

Context: the user rejected panel C measures in `Z` or the reduced space
(bi-whitening is not introduced in the figure; "energy" was unclear), asked
that panels introduce panel A's elements step by step, and asked Figure 1 to
prime that both scaling and noise model matter (proportional noise expected
to reverse the ranking). An independent Advisor - Codex review was obtained.

Options: lead's Option 1 (C overlays per-gene reliability on B's weights),
Option 2 (weight × relative variance table), Option 3 (negative binomial
bridge), or the reviewer's revised Option 1.

Decision (user): adopt the reviewer's sequence as the working direction.
C: typical noise ÷ expected count against expected count, per noise model.
D: true H against oracle-projected H, noise model × scaling. E: paired,
replicated H oracle RMSE against exposure (Poisson) or noise level
(proportional). Work on C first. Add a normal noise model centred at 0,
with the observed matrix floored at 0. Use a wider background range so
low-count genes are present. The reviewer's proposed house rule is dropped.

Evidence: `artifact/20261026_fig1C-narrative-options.md` (sections 3, 6),
exploratory scripts in ignored `out/20261026_fig1C_explore/` and
`out/20261026_fig1C_noise/`, GeneralDualSimplex 0.28.0 at
`af56ff97da8e38af7c304513c5d26f1c2ff0c910`. The ranking reversal was seen
on one signal (10 paired draws per setting) and is not yet a result.

Revisit if: the replicated experiment does not show the reversal, or C's
mock fails to carry the "why" without the weights overlay.

## 2026-10-26 — Figure 1 introduces bi-whitening (A) and shows per-gene squared-noise shares in Z (C)

Context: computing gene noise variance in raw `V` or scaled `Ṽ` cannot show
the scaling effect (raw is identical for both scalings; `Ṽ` under expression
scaling equals raw and points the wrong way). Only `Z` shows it. This
supersedes the previous entry's panel C (raw relative noise against
expected count).

Options: keep `Z` out of the figure, or introduce bi-whitening in A and show
noise in `Z` in C; quartile bars or per-gene rank plots; fixed or independent
replicates; panel A's settings or a wider background range.

Decision (user): add a Bi-whitening step between scaling and projection in
panel A. Panel C: per gene, share of squared noise in `Z` against gene rank by
observed total, as in B; Poisson, proportional and floored normal noise; each
plot its own log y-scale; five independent replicates (signal and noise from
seeds 1–5) with panel A's settings; dots = mean of the i-th ranked gene,
bands = range. Equations go in the figure legend, not the panels. Panel C is a
layout draft; the user will rerun analyses at the end.

Evidence: `artifact/20261026_fig1C-noise-share.md`; `figure/fig1/panelC/`.
GeneralDualSimplex 0.28.0 at `af56ff97da8e38af7c304513c5d26f1c2ff0c910`.
Reviewed by Advisor - Codex (approve with fixes; fixes applied). A and B data
reproduce byte for byte.

Revisit if: the user chooses conditional variance instead of realized
squared perturbations, or a different simulation design for the final run.

## 2026-10-26 — Figure 1C plots each gene's variation in Z (signal and noise), not noise

Context: panel D will bridge C to the projection, and the truncated SVD
minimizes squared reconstruction error, so the user asked for the variance
of genes in `Z` rather than noise. The previous C plotted one draw's squared
noise; a noise-variance version was briefly drafted and withdrawn.

Options: realized squared noise; noise variance `l_g² Σ_i t_i² Var(V_gi)`;
each gene's total variation in `Z`.

Decision (user): y = gene share of `q_g = Σ_i (Z_gi − √(a_g b_i))²`, which sums
to `Σ_{j≥2} σ_j²`. It is weighted variation (inertia), defined in the legend.
Title "Where the variance sits after bi-whitening". Bands and dots share a
colour; dots larger. The discussion note was rewritten around the current
designs (A–E).

Evidence: `artifact/20261026_fig1C-noise-share.md`,
`artifact/20261026_figure1_discussion.md`, `figure/fig1/panelC/`
(`noise_share.R`, `signal_noise_split.R`). Advisor - Codex review approved with
two fixes, both applied. GeneralDualSimplex 0.28.0 at
`af56ff97da8e38af7c304513c5d26f1c2ff0c910`.

Revisit if: the label "variance" misleads readers (use "variation"), or D
shows that the allocation in C does not track the projection error.

## 2026-10-26 — Prototype D with gene simplices and E with five paired oracle errors, PNG only

Context: the user asked to generate D and E from the Figure 1 discussion,
specifying a representative gene simplex for every noise/scaling pair in
D and five draws per pair for E. Output is PNG for layout prototyping.

Options: the discussion's true-versus-oracle H overlays in D and larger
noise-level experiment in E, or the user's simpler layout request.

Decision: follow the user's request. D uses draw 1, selected in advance,
with three noise columns and two scaling rows, in A's gene projection
style. E shows five paired H oracle RMSEs and their arithmetic means per
noise model. Use C's settings and seeds 1–5: each draw has a fresh signal
and noise; both scalings share its observed matrix. This pairing convention
is the lead's implementation choice, stated to the user. D and E remain
illustrative layout prototypes; no benchmark or general ranking is claimed.
Keep equations in the caption note and create no SVGs.

Evidence: `artifact/20261026_fig1DE-png-mock.md`, caption drafts and
“Values and verification”; `figure/fig1/panelD/`, `figure/fig1/panelE/`,
`figure/fig1/fig1DE_mock.png`. GeneralDualSimplex 0.28.0 at
`af56ff97da8e38af7c304513c5d26f1c2ff0c910`. The Poisson draw-1 matrix and
gene coordinates reproduce A; H RMSEs were recalculated from saved H
entries. Existing A–C content is preserved.

Advisor - Claude approved the mathematics, data and plotting; minor
caption and figure-text clarifications were applied without changing data
(`artifact/handoff/20261026-0526_claude_fig1DE-png-review.md`).

Revisit if: the user wants noise-only repeats of one fixed signal, a
different representative draw, D insets, or the full final experiment.

## 2026-10-26 — Narrow E, put W oracle error in E and H oracle error in F, skip review at user request

Context: the user approved the paired-draw plot, then requested no
highlighting of D's draws, a narrower panel, W-side oracle RMSE in E,
H-side RMSE in F, and y-axis text “oracle RMSE”.

Options: keep H in E, combine both factors on one scale, or split them.

Decision: follow the requested split. E and F are 100 mm wide instead of
134 mm, retain five paired draws per noise model, and have no draw-1 rings.
Use the original known W in expression units and H in fraction units,
with separate y-ranges. Both are unconstrained Euclidean oracle
projections into the corresponding recovered subspaces. D is unchanged.
The new note records the W derivation and current captions.

Evidence: `artifact/20261026_fig1EF-oracle-png.md`, “Oracle W derivation”
and “Values and checks”; `figure/fig1/panelE/`, `figure/fig1/panelF/`,
`figure/fig1/fig1EF_mock.png`. GeneralDualSimplex 0.28.0 at
`af56ff97da8e38af7c304513c5d26f1c2ff0c910`. H data and D PNG/data are
byte-identical to their prior versions; saved W entries reproduce its
RMSEs. All outputs remain illustrative PNG layout drafts.

Review: the user explicitly said “Skip the review; finish the fixes”.
The fresh Claude review was cancelled before a verdict and archived;
local checks were completed. This overrides review for this revision only.

Revisit if: the user requests another width or normalization of W, or
these illustrative values are used for a manuscript claim.

## 2026-10-26 — Match gene labels to W and sample labels to H; make representative D and E/F SVGs

Context: the user approved D's layout after requesting shorter error
labels, rotated scaling labels closer to the plots, “Representative” in
the title, a companion sample simplex, and E/F SVGs. They then asked why
D's values differed from E and requested matching gene plots to W error,
sample plots to H error, including A.

Options: retain the original ambient-profile-space assignment, or assign
oracle targets by the plotted entities for consistency with E/F.

Decision: gene projections A/D report W oracle RMSE; the sample companion
reports H oracle RMSE. Preserve each representative draw and all plotted
coordinates. A/D values match one E point, whereas E's labels are means;
the sample companion similarly matches one F point. Simplify D's labels
to “oracle RMSE: <value>”, rotate scaling text 90°, and move the first
plot column left. Keep D/sample as PNG drafts. Create E/F SVG masters
with editable text/layers and data-only refresh groups. All data remain
illustrative, with no manuscript claim relying on them.

Evidence: `artifact/20261026_fig1D-samples-and-EF-svg.md`, “Provenance and
checks”; `figure/fig1/panelA/`, `panelD/`, `panelD_samples/`, `panelE/`,
`panelF/`. GeneralDualSimplex 0.28.0 at
`af56ff97da8e38af7c304513c5d26f1c2ff0c910`. A's SVG differs only in the
two error labels. Its simulation and point/triangle data are unchanged,
as are D coordinates and all E/F data. Sample projection identities and
text bounds were checked, and final PNGs opened. No fresh review under
the illustrative-data/layout exemption and the user's skip-review request.

Revisit if: the user wants normalized rather than native-unit W error,
estimated rather than known vertices, or these drafts support a claim.

## 2026-10-26 — Finalize D/S SVGs, remove panel footers and obtain fresh review before commit

Context: the user asked to remove the “Draw 1…” footer from D and S,
generate their SVGs, remove bottom notes from E/F, and send the completed
work to a reviewer before committing.

Options: retain PNG-only D/S drafts, or make all four projections/error
panels editable SVG masters with the requested text reduction.

Decision: create D/S masters at 119 × 107 mm, keep their legends and
separate-scale note, and remove the draw footer. Remove all three
explanatory bottom notes from E/F and trim their canvases to 100 × 54 mm.
Preserve axes, data and W/H assignments. Put replicate, pairing and
illustrative-data information in the captions. Generators update named
data groups only; preview rendering uses the masters. The latest review
request supersedes the earlier skip-review instruction.

Evidence: `artifact/20261026_fig1_svg-final.md`, current captions and
validation; handoff
`artifact/handoff/20261026-0603_claude_fig1-ADS-EF-final-review.md`.
GeneralDualSimplex 0.28.0 at
`af56ff97da8e38af7c304513c5d26f1c2ff0c910`. Input CSVs are unchanged;
all four PNGs were opened, all text/point bounds fit, and SVG data refresh
leaves the masters byte-identical.

Revisit if: supplementary placement changes, the user edits SVG layout,
or the final analyses replace the illustrative data.

Fresh review outcome: Advisor - Claude approved for commit with no
blocking findings (`out/20261026_fig1_final_review/review.md`). It checked
the W/H oracle spaces independently, all saved RMSEs and displayed values,
SVG refresh preservation, renders and bounds. Optional caption unit/vertex
clarifications and a stale generator header were fixed; data and SVGs did
not change after review. The reviewer's final message was read and the
agent archived before committing.


## 2026-10-26 — Name the whitening step “bi-marginal whitening” in panels A and C

Context: the user requested a clearer name for first-time readers and a
term that may distinguish the step from regular bi-whitening terminology.

Options: retain “bi-whitening”, or use “bi-marginal whitening”.

Decision (user): use “bi-marginal whitening” in both branches of A and in
C's title, including the illustrative Ṽ alternative. Update the C draft
renderer strings and generator comments. Fit A's two-line labels at 5 pt
inside their existing boxes. This is a terminology change only; it makes
no claim that the term is unique in the literature.

Evidence: `figure/fig1/panelA/fig1A.svg`,
`figure/fig1/panelC/fig1C.svg`, and
`figure/fig1/panelC_vtilde/fig1C_vtilde.svg`. Numbered pre-edit SVG backups
are in ignored `out/20261026_bimarginal_whitening/`. All three 600-dpi PNGs
were opened; Inkscape query boxes confirm that the text fits the canvases
and A's labels fit their boxes. Plot data groups are unchanged. A's PDF
was refreshed. No review required: wording and label typography only.

Revisit if: the user chooses a different term or revises the panel layout.

## 2026-10-26 — Collect Figure 1 data and plotting in one editable R Markdown notebook

Context: the user wants to explore Figure 1 parameters independently and
does not require the SVG layouts or colours to be reproduced.

Options: run the existing generators in sequence, or collect their data
calculations and redraw their plot content in one notebook.

Decision: add `figure/fig1/fig1_playground.Rmd`, with all simulation and
plotting code inline. Cover A–F, the sample simplex companion, the Vtilde
alternative, cumulative B and the signal/perturbation diagnostic. Preserve
source defaults and oracle definitions. Expose simulation, noise, seed,
heatmap and display settings; document the three-component geometry and
fixed scaling/model comparisons. Do not refresh existing figure files.
All notebook figures remain illustrative and support no manuscript claim.

Evidence: the notebook's source table identifies the eight R generators at
manuscript base `85af3ab076de2a0fe9c4e9c71fc6ec88036b37b3`.
GeneralDualSimplex 0.28.0 at
`af56ff97da8e38af7c304513c5d26f1c2ff0c910`.
Default render and saved-data comparisons pass, including B's complete
summary; a changed-parameter render also passes. Logs and opened previews
are under `out/fig1_playground/`; the HTML preview is
`out/fig1_playground/fig1_playground.html`.

Review: fresh Advisor - Claude approved after correction of ambiguous
variance wording, legend labels and documentation, and restoration of the
full B summary. It independently rendered the final notebook and reran
the data comparisons. Handoff:
`artifact/handoff/20261026-1344_claude_fig1-playground-review.md`;
report: `out/fig1_playground_review/review.md`. Its last message was read
and the agent archived. No commit or push was requested.

House-rule proposal, not applied to AGENTS.md:
2026-10-26: Name the matrix and weighting whenever comparing variance definitions.

Revisit if: the notebook becomes the canonical figure generator, component
count or model/scaling choices must vary, or these illustrative data are
used to support a manuscript claim.

## 2026-10-28 — Plot saved scaled-matrix gene variances across noise parameters

Context: the user supplied `/data/simulation_runs_k3.rds` and the accompanying
experiment HTML report, asking for a panel like C colored by noise parameter.
They then identified the saved `scaled_var` and `scaled_total` fields computed
from `GetData(dso, "scaled")`.

Options: retain old C's bi-whitened Z metric, or use the user's saved
across-sample variances in Vtilde and identify the changed matrix explicitly.

Decision: make a separate illustrative draft in `figure/fig1/panelC_sweep/`
using saved row `scaled_var` divided by its sum across genes, in percent.
Label the y-axis “Gene share of variance in scaled matrix (%)”. Only uniform
scaling is present. Show all four saved noise models; colors identify library
fraction, log SD or additive SD as appropriate, with negative-binomial
line styles for dispersion. Order genes by observed total, low to high,
within each run. For readability, average adjacent groups of 30 ranks per
seed, then show the mean and min–max across ten seeds. Preserve unbinned
rank summaries. Keep the previous panel C master unchanged.

Evidence: `artifact/20261028_panelC_noise_sweep.md`, “Metric and display”,
“Input and provenance”, “Extraction checks” and “Caption draft”; run index,
checks, plotted input CSV and available package provenance are in the new
figure folder. Supplied report: `/data/261027_experiment_script_check.html`,
“load” and “evaluation”. Archive records GeneralDualSimplex 0.29.0 but no
generating commit. The current source commit is
`bfd5ce69987c17e5a1253a477e9b73e965afc1aa`; it is context, not verified
archive-generation provenance. Both supplied files have recorded SHA-256
checksums. Independent review is recorded in the accompanying artifact note.

Revisit if: the user wants Z instead, expression scaling is supplied,
binning or panel arrangement changes, or these illustrative data support
a manuscript claim. Establish the generating package commit before relying
on implementation provenance for such a claim.

Review correction for this draft: Advisor - Claude accepted after two fixes,
both completed. Under uniform scaling, the saved-variance percentages
equal the old Z-based shares (q_g = mn(n-1) v_g, so normalization cancels
the constant). The definitions can differ for other scalings; the earlier
explanation to the user was corrected. PNG export now uses opaque white
and the bands have opacity 0.15. No numerical data changed after review.
The user requested PNG only for now; SVG/PDF remain internal supporting
artifacts. Review: `out/panelC_sweep_review/review.md`.

## 2026-10-28 — Match noise sweeps on mean noise variance; Normal before clipping

Context: the user found additive Normal noise milder than expected in the
pilot sweep (`/data/261027_experiment_script_check.html`, “evaluation”).
The Normal SDs (5–25) reached a mean noise variance of only 625, against
about 4000 for Poisson at fraction 0.01. The user asked for a better sweep
and a helper that finds the grid for any base simulation.

Options: match models on mean per-entry noise variance in units of
V* = W H, on variance relative to each gene's level, or on the measured
spectral ratio (an outcome, not an input).

Decision: match Poisson, multiplicative and unclipped Normal noise on mean
per-entry noise variance, 7 doubling targets 100–6400. NB reuses the
Poisson fractions with dispersion 0.01 and 0.1 (14 points). Normal SD is
matched before the package's clipping (user approved); runs should save the
measured noise error. Values are rounded to the coarsest decimal step within
a 3% preference tolerance, not a hard limit (user approved). Helper:
`artifact/20261028_noise_grid.R`, `find_grid_points()`.

Evidence: `artifact/20261028_noise_grid.md`, “Matched quantity” and
“Validation”; GeneralDualSimplex 0.29.0 at
`bfd5ce69987c17e5a1253a477e9b73e965afc1aa`. For K = 3, fold 5, seeds 1–10,
largest implied errors are 1.1% (Poisson), 2.0% (Normal), 2.5% (Mul);
one Monte Carlo draw agrees within 0.5% except multiplicative at the two
highest levels. Equal mean variance does not give equal recovery error: in
the pilot, Normal SD 20 had about twice the W error of Poisson fraction 0.1
at variance 400. A 3-seed check at target 3200 was consistent with expression
marginals beating uniform for Poisson and uniform beating expression for
multiplicative noise (scratch output `out/20261028_marginal_check/`,
not tracked).

Review: Advisor - Codex approved with changes
(`artifact/handoff/20261028-0342_codex_noise-grid-review.md`,
`out/20261028_noise_grid_review/review.md`). A single-target crash and three
note statements were fixed as specified; the fixes were not re-reviewed.

Revisit if: clipped Normal error should be matched instead, the simulation
moments change by more than the tolerance, or a full sweep shows another
axis predicts recovery error better.

## 2026-10-29 — Review the proposed noise-level formulation before changing the grid

Context: the user discussed alternative definitions of noise level for comparing
marginal choices, proposed expressing noise relative to the variance across
noiseless matrix entries, and requested an independent Claude review plus a
comparison with the current settings.

Options: relabel the existing settings, choose new dimensionless targets and
rerun, or change additional conventions such as NB matching or Normal clipping.

Decision: record the reviewed formulation and quantitative alternatives without
changing the current helper or adopting a replacement grid. The illustrative
replacement levels in the comparison are not approved defaults. The existing
pre-clipping Normal convention remains the baseline for this comparison.

Evidence: `artifact/20261029_noise_level_comparison.md` and its companion R
script; independent report `artifact/20261029_noise_formulation_review.md`;
handoff `artifact/handoff/20261029-0204_claude_noise-formulation-review.md`.
Analysis base: manuscript `29cb5265b0ad7795666f17ab26fbd317c39ff21b`.
The comparison records the supplied ground-truth checksum, calculation-script
checksum and implementation provenance; archive-generation provenance remains
unestablished. No recovery experiments were rerun.

Review: fresh Advisor - Claude independently recomputed the numerical results,
initially accepted with explanatory changes, then accepted the revised note.
The review distinguishes paired experimental design from the choice of
calibration denominator. Its last message was read and the reviewer archived.

Revisit if: the user selects a replacement grid or changes the denominator,
pooling convention, NB matching or clipping convention. The proposed house rule
in the comparison note has not been applied to AGENTS.md.

## 2026-10-29 — Retain the current grid and treat NB as overdispersed Poisson

Context: continuing the simulation design discussion, the user clarified when
the proposed noise-level calibration would be used and how NB should relate
to Poisson. They also asked whether Normal could target a level after clipping.

Options: change the current grid or defer calibration changes to the next
round; match NB by total noise level or retain Poisson exposure; accept and
report NB's excess variance or impose a cap. Normal could remain calibrated
before clipping, or prospectively target conditional variance or MSE after
clipping, which are distinct when clipping introduces bias.

Decision (user): retain the current grid for now; the proposed calibration
modification is for the next round. Treat NB as overdispersed Poisson at shared
exposure. The user explicitly chose "Accept and report higher level" rather
than a cap on excess variance. No new target levels, pooled/shared grid or
after-clipping Normal convention have been adopted. Pre-clipping Normal
remains the baseline. Do not modify the helper or launch recovery experiments
at this design stage.

Evidence: the user's messages in this session;
`artifact/20261029_noise_level_comparison.md`, "Mapping to the current helper"
and "Separate NB and clipping consequences", with accepted independent review
in `artifact/20261029_noise_formulation_review.md`. Calculation base:
manuscript `29cb5265b0ad7795666f17ab26fbd317c39ff21b`; implementation context:
GeneralDualSimplex 0.29.0 at
`bfd5ce69987c17e5a1253a477e9b73e965afc1aa`. New feasibility explanation,
`artifact/20261029_normal_after_clipping.md`, distinguishes variance from
MSE matching and does not itself select either convention.

Review: fresh Advisor - Claude independently verified the new Normal moment
and inversion derivation, initially accepted with minor clarifications, then
accepted the revised note. Report:
`artifact/20261029_normal_after_clipping_review.md`. Its final message was
read and the reviewer archived. The helper and existing grid are unchanged;
no noise draws or recovery runs were made.

Revisit if: the user selects next-round targets or pooling, explicitly changes
the Normal matching convention, or requests a cap on NB overdispersion.

## 2026-11-08 — Restart Figure 1 from an empty folder and keep the old work on a branch

Context: the user wants to re-do Figure 1 and asked to back up current progress
and clean up `main`.

Options: remove only `figure/fig1/`; also remove the Figure 1 notes and handoffs
in `artifact/`; keep only the R Markdown playground; or review a file list first.

Decision (user): remove only the tracked files in `figure/fig1/` from `main`, in
an ordinary commit with no history rewrite. Keep all of `artifact/`. Old notes
that cite `figure/fig1/` paths now refer to files on branch `261029-figure1`.
The backup branch is pushed to origin.

Evidence: branch `261029-figure1` and `main` before removal are both at
`dc1ebda8a40da9c55dd09b6deddede69dbc66fd0`; `git ls-remote` shows the same commit
on origin. Ignored `out/` is on no branch and stays on disk.

Revisit if: any old panel, data file or generator is needed for the new figure;
restore it from `261029-figure1`.

## 2026-11-10 — Redraw Figure 1A as a pipeline row over two perspective simplex planes

Context: over one session the user redesigned Figure 1A from hand drawings,
asking for the style of Figure 1B and comparing designs side by side.

Options: flat rectangles with thick axes beside them (v3), or trapezoid planes in
perspective with thin axes underneath (v4 onwards); straight zigzag paths, spirals,
or curved paths.

Decision (user): a pipeline row (V data, Sinkhorn scaling, Find subspace, Find
solution) above two linked planes ("Feature simplex", "Sample simplex"). Both planes
are level trapezoids (lower corners 66 degrees) with identical thin grey axes
underneath; triangles are turned 8 and 10 degrees clockwise so no dotted origin line
lies within 12 degrees of an arrow. Solutions are #CC79A7, #009E73 and #0072B2
ellipses: one at a corner, one inside and one outside, with the inside/outside
roles swapped between the planes. Every path has 8 steps; matched paths move in
opposite directions (pink and green in on the feature plane and out on the sample
plane; blue the reverse). Spirals were dropped: at 8 steps they looked like
polygons and blurred the direction of travel.

Evidence: `figure/fig1/panelA/fig1A.svg` is the master. It is a schematic: the dots
are illustrative random draws and support no claim. The scratch generators and
numbered backups are in ignored `out/20261108_fig1A_draft/` to
`out/20261110_fig1A_v8/`; the user asked for the SVG only, so no generator or
`package_commit.txt` is tracked for this panel.

Revisit if: the panel should show computed data, a caption draft is written, or the
user wants a tracked generator for this panel.

## 2026-11-13 — Compact Figure 1a and give 1b the freed width

Context: the user's spec (`261113_figure1_modification.pdf`, uploaded in this
session) asked to compact panel a horizontally and give panel b more space. Panel a
axes should read "scaled sample₁ …" and "scaled feature₁ …". Panel b's schematic
should be wider and get its matrix titles back. The "Feature simplices: seed 17;
noise level 0.5" line should go, and the five simplices should fill the space.
The NRJ artwork guide (`data/NRJs-guide-to-preparing-final-artwork.pdf`) sets
180 mm width, 5–7 pt sans-serif text and editable vectors.

Options: compress the two planes horizontally only, or rescale each plane
uniformly; scale the simplex plot groups, or re-export them at the new size.

Decision: each plane is rescaled uniformly by 0.95 (coordinates only, so dot radii,
line widths and fonts are unchanged). The gap between the planes' lower corners
shrinks from 5 to 3 schematic units (about 1.9 mm). A horizontal-only squeeze of
0.93 was tried first and rejected: it moved the sample plane's green origin line
to 11.5 degrees from the vertical axis (rule: at least 12) and changed the 66 degree
corners. Panel a now spans 2.9–81.6 mm; panel b starts at 86 mm. The schematic is
scaled by 0.52 with text kept at 5 pt. The simplices are re-exported through the
README pipeline at 17.9 × 24.6 mm. The example note is removed; its seed and
noise level remain in `figure/fig1/caption_notes.md`.

Evidence: `figure/fig1/figure1.svg` (previous master
`figure/fig1/backups/figure1-005.svg`); one-off edit script and previews in
ignored `out/20261113_fig1_ab/`. The re-render left all panel C–G SVGs, every
`package_commit.txt` and every `input_data.rds` byte-identical
(GeneralDualSimplex 0.38.0 at `09dd30edfd7a65715e6ec0261d3ea12b0cd0ee71`, clean
R/ and src/). `figure/fig1/verify.py` reports no text-box findings for 390 texts.
The minimum origin-line angles are unchanged: 19.61 and 12.34 degrees.

Revisit if: the user wants panel b to align with panel d (at 95 mm), less tall
simplex plots, or a fresh assembly that reproduces this layout.

## 2026-11-13 — Remove Figure 1 panel titles and give the space to the plots

Context: the user's second spec (`261113_figure1_modification.pdf`, pages 3–5,
uploaded in this session) listed six changes. M1: move panel a's axis labels
off their lines, aligned to the arrowheads. M2: remove all panel titles (they go
in the legend) and let content use the label row. M3: make the simplices more
square, bottom-aligned. M4: add "error" to the C and G plot titles. M5: name G's
ratio axis "RMSE ratio (proj. / deconv.)". M6: give G's ratio plot more room so
its W and H rows separate.

Options: keep each label on its own row or let content sit beside it; give the
freed height to the plots or leave it blank.

Decision: as specified. Axis labels start or end 0.2 schematic units inside
the arrow tip, with the baseline 3.2 units below the line (was 1.76, so the
letters crossed the line). Row a/b content starts at y = 0.9 mm. The pipeline
row moves 1.2 mm right to clear the "a"; the "b" moves to x = 84.3 mm,
because B's header starts at its left edge. The simplices are 21.5 mm tall
(was 24.6). With the titles gone, row heights grow by about 12%: C/D 41.5,
E 45, F 44, G 40.4 mm, with 2.5 mm between rows. Panel G widths change from
54/54/62 to 50/50/72 mm, and the ratio plot's gap between its W and H rows
grows from 0.6 to 2 mm. Panel labels are drawn last in their layers, because
the plots' white backgrounds now overlap them.

Evidence: `figure/fig1/figure1.svg` (previous master
`figure/fig1/backups/figure1-006.svg`); edit script in ignored
`out/20261113_fig1_m/`. After the re-render, every `input_data.rds` and
`package_commit.txt` was byte-identical (GeneralDualSimplex 0.38.0 at
`09dd30edfd7a65715e6ec0261d3ea12b0cd0ee71`). `figure/fig1/verify.py` reports no
text-box findings for 385 texts. Wording and layout only; no plotted value changed.

Revisit if: the legend text is drafted (panel titles must appear there), or the
gap between the B schematic and the simplex titles (about 4 mm) looks too large.

## 2026-11-13 — Shorten Figure 1 rows c–f to a 180 × 200 mm page

Context: after tweaking panels a and b by hand (`d33760e`), the user asked to make
the figure more compact without touching a and b. A 15% trial on rows e and f
was legible, then the user chose 20% for e and 30% for f. They asked for rows c/d
to match row g, and then for c/d to shrink until the page is 180 × 200 mm.

Decision (user): row heights are c/d 38.7, e 36, f 30.8 and g 40.4 mm, with
2.5 mm between rows. The page is 180 × 200 mm (was 225). The "f" label moved up
0.8 mm because the shorter spectrum plot's y title came within 0.18 mm of it.
Panels a and b are left exactly as the user saved them. The assembler rewrites
the generated simplex groups in an equivalent form, so the user's copies were
restored from `figure/fig1/backups/figure1-007.svg`.

Evidence: exported PNG inspected at each step; `figure/fig1/verify.py` reports no
text-box findings. Element-by-element hashes of layers A and B equal those of
`d33760e`. Every `input_data.rds` and `package_commit.txt` is unchanged.
Scratch scripts are in ignored `out/20261113_fig1_ef/`.

Revisit if: row f's left plot needs a shorter y title, or the final caption
length changes the height allowance.

## 2026-11-16 — Use ∅ model labels, match RMSE scales and widen Figure 1e bars

Context: the user requested ∅ for the none model, matching RMSE scales between
c and g separately for W and H, and more width for e's leftmost plot taken
from its rightmost plot.

Options: stretch the existing artwork or re-export plots at the new widths;
use independent error scales or compute one range per factor across c and g.

Decision (user): label the noiseless model ∅ throughout (including the former
0 facet strips and Noiseless title); retain the numerical noise-level tick 0.
Set each factor's RMSE limits from zero through the maximum combined plotted
RMSE in c and g. Re-export e's left and right plots at 92 and 35 mm (previously
77 and 50 mm), keeping the middle plot 43 mm and both gaps 3 mm. The symbol
alone uses DejaVu Sans because Liberation Sans lacks ∅; ggtext measures its
width while preserving editable text. Preserve the user's a/b geometry.

Evidence: master `figure/fig1/figure1.svg`; prior master
`figure/fig1/backups/figure1-009.svg`; generator and placement changes in
`figure1_components.Rmd`, `assemble.py` and `verify.py` in that directory.
Scratch checks and rendering log are in ignored `out/20261116_fig1/`.
Input RDS files and package provenance files are byte-identical. These are
labels, axis display limits and layout changes; no formula, claim, plotted
value or cited number changes, so independent scientific review is exempt
under AGENTS.md.

Revisit if: the user wants a different width allocation in e or a different
notation for the noiseless model.

## 2026-11-16 — Keep Before above After in Figure 1d's three-bin legend

Context: the user committed three bins and high/mid/low labels for D/E in
ac60e9c8c2f90c8c7246e026019e149da5b7a2a4 and removed E's bottom legend in
bcc2af21e19a90e43cb4d791d1896e23ec49b691. They requested regeneration and
restoration of the green Before legend above the orange After legend in D.

Options: rely on ggplot's automatic ordering of the independent fill guides,
or specify each guide's order.

Decision (user): explicitly set the Before guide to order 1 and After to order 2
in figure/fig1/figure1_components.Rmd. Regenerate with the user's committed
three-bin settings. Preserve all saved master artwork outside D/E, including
B's hand-edited titles; the previous master is backups/figure1-013.svg.

Evidence: figure/fig1/figure1.svg, figure1.pdf and the 600 dpi figure1.png.
The PNG and standalone D preview were opened. Inkscape's query and verify.py
report no text-box findings. Only D/E input RDS files and their bin plot SVGs
changed; all package provenance files are byte-identical. Independent Claude
review approved the update; report and disposition are in
artifact/20261116_fig1_three_bins_legend_review.md. The reviewer noted the
existing pooled binning can split boundary ranks between bins across runs;
that scientific follow-up was left unchanged. Scratch checks and render logs
are in ignored out/20261116_fig1_legend/.

Revisit if: the user requests consistent per-gene bin assignment across runs,
or changes the bin count again.

## 2026-11-16 — Assign expression bins by fixed rank boundaries in every run

Context: after the independent review identified split boundary ranks in the
pooled three-bin ntile assignment, the user requested that every rank 717 go
to bin 1 and every rank 1434 go to bin 2, then asked to commit the result.

Options: retain pooled assignment, or use the same rank intervals in every run.

Decision (user): assign bin = ceiling(rank / ceiling(max(rank) / 3)). The
inner ceiling sets the bin width to 717 for the 2150 saved ranks, giving
high 1–717, mid 718–1434 and low 1435–2150. Update caption_notes.md to describe
those fixed intervals. Retain the earlier green Before / orange After legend
order. Preserve all master artwork outside D/E.

Evidence: figure/fig1/figure1_components.Rmd, feature-data chunk;
figure/fig1/caption_notes.md, D; regenerated panelD/input_data.rds and
panelE/input_data.rds. The local check in
out/20261116_fig1_fixed_bins/check.R verifies every D rank against explicit
boundaries, a single bin per rank, unchanged non-bin row values in D/E and
preserved D totals. Its output is check.log in that directory. The source
baseline is manuscript commit bcc2af21e19a90e43cb4d791d1896e23ec49b691;
package provenance files are unchanged. The prior master is
figure/fig1/backups/figure1-014.svg. Final PNG opened; verify.py reports no
text-box findings. Independent review is recorded in
artifact/20261116_fig1_fixed_rank_bins_review.md.

Revisit if: the rank count or requested bin count changes.

## 2026-11-16 — Preserve a–h labels and add a separate compact a–g Figure 1

Context: the user combined f/g and relabelled the full master a–h in
4bf4b0131962870067f2e26d6aba2bbc26918f2e and
0c329f715db31da16a9f5fe286c90424bbd4156e. They requested an updated assembler,
a full re-render, and a simplified version. When asked to resolve the wording,
they explicitly chose to remove f's rightmost plot and h entirely.

Options: keep h beside f, or remove h. Decision (user): remove h and the
rightmost f scatter in a separate copy. Place the remaining f and g plots on
one bottom row. Keep the full master at a–h; the simplified copy uses a–g.
The compact width allocation is 40/49/39/39 mm with 3 mm gaps and 40.4 mm height.
Keep text sizes unchanged; shorten only the compact spectrum legend's noiseless
entry to ∅ and narrow its legend keys to fit. The full version remains
180 × 200 mm; the compact copy is 180 × 168 mm. These are layout choices,
not changes to formulas or plotted values.

Evidence: figure/fig1/assemble.py, assemble_simplified.py,
figure1_components.Rmd, verify.py and README.md. The previous master is
figure/fig1/backups/figure1-017.svg. Full and simplified SVG/PDF/600 dpi PNG
outputs are in figure/fig1/ and figure/fig1/simplified/, respectively.
Validation logs and the original data-file hash manifest are in ignored
out/20261116_fig1_ah/. All input RDS files are byte-identical. Both PNGs and the compact f detail
were opened. Full and compact verify.py checks report no text-box findings
or duplicate ids; all checked facet labels fit their strip boxes. The renderer
records the current package checkout d0684556ae4da117259eb8ccde7bbb0fe3c399db,
installed version 0.38.0 and clean R/src; it previously recorded
09dd30edfd7a65715e6ec0261d3ea12b0cd0ee71. No simulations were rerun.
Independent scientific review is exempt: only labels, layout, plot export
sizes and panel selection explicitly requested by the user changed.

Revisit if: the user wants a different compact width allocation or to retain h.

## 2026-11-17 — Give the simplified projection plots more width than f's ratio plot

Context: the user requested narrowing f's right plot to give the neighboring
projection plots at least the same width, referring to them as h. In the
current simplified copy the neighboring projection plots are labelled g.

Options: equal widths, or make the two projection plots slightly wider.
Decision: keep the spectrum at 40 mm; narrow f's ratio from 49 to 41 mm;
widen each projection plot from 39 to 43 mm. Preserve 3 mm gaps and the
180 × 168 mm page. Move the projection plots and g label left accordingly.

Evidence: compact export sizes in figure/fig1/figure1_components.Rmd,
placements in assemble_simplified.py, slots in verify.py, and the simplified
SVG/PDF/PNG outputs. The prior compact master is
figure/fig1/simplified/backups/figure1-simplified-001.svg. The regenerated
plot regions (excluding axes) also satisfy the requested width ordering.
The assembled f/g detail PNGs were opened; verify.py --simplified reports
no text-box findings or duplicate ids. Full master SVG/PDF/PNG, all saved
input RDS files and provenance files are byte-identical to the pre-change
manifest in out/20261117_fig1_widths/before.json. Layout only; independent
scientific review is exempt under AGENTS.md.

Revisit if: equal plot-region widths rather than wider projection plots are wanted.

## 2026-11-17 — Preserve the compact copy and add h in simplified version 2

Context: the user combined g/h in the full master and enabled E-left x text.
They requested rendering E-left and a separate simplified version with h below
f/g, splitting W/H horizontally. They explicitly excluded an update to the
full assembly script.

Options: replace the existing simplified copy or retain it with a new variant.
Decision (user): retain it; add simplified-v2 with a 27 mm h row and a
180 × 197.5 mm page. Use “RMSE ratio” and “(proj. / deconv.)” on two lines
on the left, omit the right y title. Reuse saved h values without recomputing
the ratios. Refresh only E-left in both existing masters; preserve every
other element and the user's placements. Full and simplified backups are
figure1-018.svg and figure1-simplified-002.svg in their backup directories.

Evidence: figure/fig1/figure1_components.Rmd, H-side-by-side chunk;
render_layout.R; assemble_simplified_v2.py; simplified-v2 SVG/PDF/600 dpi PNG.
The final v2 PNG was opened. Inkscape queries and verify.py report no text-box
findings or duplicate ids for all three masters. Semantic XML comparison
confirms no existing master content outside E-left changed. All saved input
RDS and provenance files are byte-identical to manuscript commit
af1a8210ea04f24c465b025de8ad45a2722f0d8c.
No simulations were run. Layout/labels only: independent scientific review
is exempt under AGENTS.md. Existing assembly scripts are unchanged.

Revisit if: the user requests a different h height or width allocation.

## 2026-11-18 — Replace the rightmost plot in full Figure 1g with paired RMSE

Context: the user supplied a new simulation archive, an Rmd and a screenshot.
They requested the Rmd's penultimate W/H scatter in the rightmost slot of g,
styled for the figure, with three equal-width plots.

Options: replace the right plot and widen the existing boxplots, or migrate
the rest of Figure 1 to the updated simulation archive.

Decision: apply the requested right-plot replacement to the full master.
Use 57 × 40.4 mm exports with 2.5 mm gaps. Use the updated archive's
uniform-marginal runs for the scatter and the prior saved values for the
two boxplots. The caption identifies the two sets of runs. Use editable
Liberation Sans text and the shared line, point and colour settings. The
earlier simplified layouts still use their saved plots.

Evidence: figure/fig1/figure1_components.Rmd (G-scatter-data and
G-error-scatter), panelG/input_data.rds, panelG/package_commit.txt and
reference/input-manifest.tsv. Claude's independent review matched the
scatter to the supplied Rmd and identified the difference between the old
and new runs, which the caption now states. The saved-input check in
out/20261118_fig1_g/verify-data.log confirms exact coordinate agreement and
unchanged older G data. The PNG was opened and Inkscape's text-box check
reported no findings or duplicate IDs. The old master is
figure/fig1/backups/figure1-019.svg.

Revisit if: the user requests an archive migration for the rest of Figure 1
or wants the scatter added to a simplified layout.

## 2026-11-18 — Use the updated archive for all Figure 1 plots

Context: the rightmost scatter in full g used the new archive, while the
other plots still used the earlier simulations. The user asked to change the
data for the entire figure after a same-seed comparison of perturbed and
noiseless runs from the new archive.

Decision (user): render all simulation-driven plots from the uniform-marginal
runs in /data/k3_simulation_balanced-population_with-pure_both-marginals.rds,
following the supplied Rmd. Load the archive once and use its saved evaluations
for C, F and G. Refresh both simplified layouts from the same generated plots
and retain the illustrative schematics. Keep the equal-width full g layout.

Evidence: figure/fig1/figure1_components.Rmd, figure1_components.html,
caption_notes.md and per-panel provenance. The archive SHA-256 is in
reference/input-manifest.tsv. The saved-input check in
out/20261118_fig1_archive/verify-data.log matches C, F's ratio and G's boxplots,
scatter and ratio against the independent archive extract. The three-bin
rule yields ranks 1–718, 719–1436 and 1437–2153 under the updated input.
The SNR check in the same directory identifies two missing values, recorded
in the caption. All three previews were opened. Inkscape found no text-box
overflow or duplicate IDs. The XML check verifies that all generated groups
reference the refreshed artwork and that their positions are preserved.
Independent Claude review approved the data migration. The caption ranges
and noiseless tick description reflect the saved plots. Existing marker
and axis styling was retained for this data refresh.

The previous masters are figure1-020.svg, figure1-simplified-003.svg and
figure1-simplified-v2-001.svg in their respective backups directories.

Revisit if: the user selects a different marginal setting or changes the
treatment of runs with missing SNR.

## 2026-11-19 — Draw Figure 2a and 2b as separate SVG schematics in Figure 1's style

Context: the user supplied a Figure 2 draft (261119_figure2_draft.pdf: outline,
layout, hand sketch of a and b, example schema of b) and asked for a and b as
two editable SVGs in Figure 1's style and text-size rules. The dashed box and
zoom lines that tie b to a's Ṽ are deferred to the assembly.

Options: overlay matrix symbols on the cells (page-4 example) or place them
above the matrices (Figure 1b). Draw the matrices as placeholders, or compute
one consistent illustrative example.

Decision: symbols above matrices; Figure 1b colours (W orange, H blue, V on
the blue–green–orange scale, M #CC79A7). One shared illustrative example in
figure/fig2/schematic.py: Figure 1b's W and H (identical draws), noiseless
V = WH, Sinkhorn to Dirichlet(4) prescribed marginals, then Z, W̃, M and H̃
from README.md's definitions, so b's Ṽ is a's Ṽ. Text 6 pt, "=" 8 pt.
"Row marginal = a" follows README.md and the hand sketch, not page 4's "b";
"sum to 1s" reads "sum to 1"; step numbers and the page-4 note on a common
total c are omitted. These choices are listed in figure/fig2/README.md.

Evidence: figure/fig2/panelA/fig2A.svg and panelB/fig2B.svg (176 × 29.2 and
176 × 34.4 mm), their generators, input_data.json, package_commit.txt
(GeneralDualSimplex 0.40.0, df4a86591f9cabd3d66ca3af8db54dcd46552733, no
package code used) and caption_notes.md. Both 600 dpi PNGs were opened.
Inkscape queries show all text inside the page and its box, no duplicate ids.
Generator checks: key-property sums differ from 1 by at most 1.2e-16;
max |Ṽ − W̃MH̃| = 1.4e-17. Codex review (handoff
20261119-1902_codex_fig2ab-review.md, out/20261119_fig2_ab/review.md):
approve, no findings; it cautions that a restored common total c must be
positive.

Revisit if: the user prefers overlaid symbols, other sizes or colours, or
wants the step numbers or the common-total note in the artwork.

## 2026-11-29 — Rebuild Figure 1 around the new A–G outline

Context: the user supplied page 2 of overall_figures_outline_long.pdf and
asked for a backup, a new R Markdown collection, and a figure built from
the coordinate-optimization archive. They requested F's histogram labels
and straight green cutoffs matching the Before variance-share bars.

Options: refresh the earlier master in place, or keep the new assembly and
its plotted inputs together in a revised directory.

Decision: back up the previous Figure 1 on backup/figure1-2026-11-29 at
14e9f5081378d203168e9932a74e0b31be52fb59. Put the new 180 × 200 mm master and
gallery in figure/fig1/revised. Use paired W and H error plots, the draft's
before/after spectral ratio, and its variance-share layout. Colour the pooled
histogram at its two pooled tertiles. Keep the source Rmd's within-run rank
bins for the share plots. For F and G, average the same complete runs in
both stages and list the omissions in the caption notes.

Evidence: figure/fig1/revised/README.md gives the archive checksum, source
paths, formula definitions, missing-run counts and covariance caveat. The
fresh Claude review in artifact/handoff/20261129-1742_claude_figure1_redesign_review.md
checked the saved inputs and artwork. The final 600 dpi render was opened,
and the Inkscape text-box and saved-data checks passed.

Revisit if: the missing scaled shares can be recovered, or the author
wants to show the covariance term or use seed-specific histogram cutoffs.

## 2026-11-29 — Give Figure 1F and 1G separate rows

Context: the user asked to try A–C together, D–E together, and a row each for
F and G. They wanted C and D to share an aspect ratio and A's flowchart and
simplex illustration to balance each other.

Decision: save a separate 180 × 200 mm master in
figure/fig1/revised/row-layout. C and D each use a pair of 36 × 36 mm plots
with a 2 mm gutter. Print W's RMSE ticks in units of 10⁻⁴ for facet label
space. Build A's workflow on an even two-row grid with the linked simplex
artwork directly below it across the panel width.

Evidence: row-layout/plot-slots.csv and the R Markdown re-export use the
same archive checksum and plotting formulas as the first revised figure.
The 600 dpi preview was opened and Inkscape measured all editable text inside
its page and slot, with matching C/D footprints and no duplicate IDs.
Layout and display units only. The former Figure 1 design remains available
one directory above the new master.

Revisit if: the workflow direction or panel proportions change.

## 2026-11-29 — Put the horizontal noise table above Figure 1C

Context: the user asked to place the noise model names and their variance
properties in two horizontal rows and move B above C.

Decision: use four equal columns across C's width. Put the bold model names
above the corresponding variance descriptions and place the B label at left.

Evidence: figure/fig1/revised/row-layout/figure1.svg and its PDF and 600 dpi PNG.
Inkscape measured every table label inside its cell. The rendered crop was
opened. XML comparison against backups/figure1-001.svg found changes only
in the B layer.

Revisit if: the table needs row headers or the available width changes.

## 2026-11-29 — Use noise level 1/16 in the Figure 1 examples

Context: the user asked to widen A, match the widths of B–D, increase the
B-to-C gap, fit the titles and E legends on single lines, and check the
supplied NRJ artwork guide.

Decision: adjust the existing row-layout master after saving backup 002.
Keep C and D matched at 74 mm and align B to C. Use 1/16 for fixed-level
examples in E-left, F and G. Keep the noiseless references and level sweeps.
Give E-left more width and make the F rank points vector. Keep the
180 × 200 mm page with a caption under 150 words.

Evidence: row-layout/caption.md is 111 words. The figure PDF is RGB,
embeds 5–7 pt sans-serif text and contains no bitmap images. The 600 dpi
preview was opened and Inkscape measured the text inside its allotted bounds.
The per-panel inputs and provenance record GeneralDualSimplex 0.38.0, checkout
4a580a0874a99dafd44ce7df832478d8120ddf65. The Claude review
(artifact/handoff/20261129-1818_claude_figure1_one-sixteenth.md) confirmed
the fixed-level selection, sweep inputs and four paired Normal omissions.

Revisit if: the caption reaches 150 words or the missing Normal shares
can be recovered.

## 2026-11-29 — Compact Figure 1A and shorten the F and G rows

Context: the user requested 80% row height for F and G, a shorter workflow
aligned to B and C, and 30° rotation for the already angled x labels.

Decision: reduce the F and G plot heights from 41 to 32.8 mm and tighten
the page to 180 × 183.6 mm. Use four compact workflow boxes, open space
around the matrix groups, and a top-aligned label at the left of V.
Stagger the narrow C, D and E-right ticks at 30° so adjacent fractions fit.

Evidence: the row-layout master, PDF and 600 dpi preview and SVG backup 003.
Inkscape checks the text and alignment. The saved panel input checksums
match the prior 1/16 figure. The edits concern layout and typography.

Revisit if: the label placement or row heights change.

## 2026-11-29 — Restore Figure 1 tick angles and tighten the row spacing

Context: the user asked to restore the earlier x-label angles, frame W and H
with a dashed outline below the Estimate heading, and close the gap above D/E.

Decision: restore 77° in C and D and 60° in the other angled plots. Raise the
estimate group and keep its heading above the dashed frame. Shift D/E, F and G
up 5.5 mm, giving a 180 × 178.1 mm page.

Evidence: figure/fig1/revised/row-layout/figure1.svg, the PDF and the 600 dpi
preview. Backup 004 preserves the previous arrangement. The checks compare
the plot inputs and measure the text, estimate frame and row bounds.

Revisit if: the row spacing changes during figure assembly.

## 2026-11-30 — Promote the approved layout to the main Figure 1

Context: the user approved the last row layout and asked to make it the
main Figure 1 and commit it.

Decision: promote the approved SVG, PDF and PNG to figure/fig1. Keep the
caption, data and plotting sources in revised/row-layout, and direct its
assembler to the main SVG. The pre-redesign master is backup 021.

Evidence: byte comparisons match the approved outputs, and the promoted
assembler reproduces the master. This is a file and workflow change for
already reviewed artwork.

Revisit if: the author chooses another layout.

## 2026-11-30 — Redraw Figure 2 as one five-panel concept figure from the new draft

Context: the user supplied a new five-panel outline (figure2_outline_long.pdf)
and asked to back up the old Figure 2, redraw it in Figure 1's style under the
NRJ artwork guide, and verify all mathematics.

Options: keep separate panel masters (2026-11-19 approach) or draw one
180 mm master. Chosen: one master, figure/fig2/figure2.svg, from
figure/fig2/make_fig2.py. The old drafts stay on backup/figure2-2026-11-30
(1ffd7d8) and in panelA/, panelB/ until the user decides.

Decision: follow the draft's layout and wording. Correct the A indices,
replace E's C formula by C_ij = (row sum i)(column sum j) of V with a constant κ,
and state that E is exact for Expression and Homoskedastic, and for Uniform and
Landa when V has rank one. C and E designs remain open.

Evidence: artifact/20261130_figure2_math_check.md (GeneralDualSimplex 0.44.0,
18a2f2151b6d3601e033c3d10f96765259b34394). The Codex review
(artifact/handoff/20261130-0445_codex_figure2_math_review.md) found the A, C and D
formulas and the E exponents correct. Its scope and label fixes were applied.
The PDF embeds only Liberation Sans and holds no bitmaps; text is 5–7 pt and
lies inside the canvas and its boxes.

Revisit if: the user picks a new design for C or E, or labels A as Ṽ.

## 2026-11-30 — Keep unscaled V in Figure 2A and draw alternative C and E

Context: the user chose the unscaled V for A, asked for drawn alternatives
of C and E, put the deletion of panelA/ and panelB/ on todo.md, declined
the proposed house rule and asked not to commit yet.

Decision: A keeps V (r = c = 1). The alternative
figure/fig2/alternative/figure2-alt.svg draws C as the block SVD of Z
(leading triplet, components 2..k, zero components k+1..n, first rows of
ones in Φ and Ψ). E adds the marginal exponent α, the rule p = α/2 − 1 and a
"Schematic slopes" sketch. Both figures stay uncommitted until the user
chooses.

Evidence: artifact/20261130_figure2_math_check.md, "Alternative C and E";
exponent.R (GeneralDualSimplex 0.44.0, 18a2f2151b6d3601e033c3d10f96765259b34394)
gives α = β = 0, 1, 1, 2 for rank-1 V. The Codex review
(artifact/handoff/20261130-0503_codex_figure2_alternative_review.md) found C
correct and E's exponents correct for the rank-one model. All requested changes
were applied: footnote wording, staggered crossings, ρ/γ for the sums and
defined constants. They change wording and illustrative offsets only, so no
second review was run. The refactored make_fig2.py reproduces figure2.svg
byte for byte.

Revisit if: the user picks parts of either version, or E should claim an
approximation for a class of higher-rank matrices; that needs measured errors.

## 2026-11-30 — Merge the alternative C and E into Figure 2 and drop the E sketch

Context: the user approved the alternative and asked to make A's key
properties concise, give C more space with √a and (√b)ᵀ drawn as labelled
lines in the matrices, remove σ₁ = 1, remove E's sketch and α row (real
trends belong in Figure 3 or the supplement), and fix misalignments.

Decision: one generator again. figure/fig2/make_fig2.py draws the block-SVD
C and an E table with p only. Text is centred by one baseline rule. The D
vertex labels sit outside the triangles and inside the planes, and the
projection arrows drop from the 3D origins. Uncommitted, as the user asked.

Evidence: figure/fig2/figure2.svg, its PDF and 600 dpi PNG (180 × 140.9 mm).
The verify script found all 109 text objects inside the page, sizes 5–7 pt,
embedded Liberation Sans only and no bitmaps. The PNG was opened. No review:
layout changes and removal of reviewed content only.

Revisit if: E needs measured trends; those belong in Figure 3 or the
supplement.

## 2026-11-30 — Label Ṽ as scaled and give Z its own colour scale in Figure 2C

Context: the user asked to write "Ṽ (scaled)" in C and found Ṽ and Z too
similar; both used the same log-scaled blue–green–orange palette.

Decision: label Ṽ "Ṽ (scaled)" and colour Z on a separate violet scale
(#efe8f6–#9f86c4–#4a2c80, log rule unchanged). At the user's request, all
text inside matrices (C strips and Σ entries, the 1s of X and Ω in D) is bold.
The Σ entries go from 5 to 6 pt.

Evidence: figure/fig2/figure2.svg and its 600 dpi PNG, which was opened; the
verify script passes. No review: label and colour only.

Revisit if: the violet is confused with the pink accent in print.

## 2026-11-30 — Reuse the Figure 1A dots in Figure 2D

Context: the user asked that the points in both simplices of Figure 2D match
Figure 1A.

Decision: make_fig2.py reads the 300 feature dots, 200 sample dots and both
true-simplex triangles from figure/fig1/figure1.svg (1ffd7d8). The 3D views
reproduce Figure 1A, including its distinct sample triangle and the up axis
above the plane. The GSVD plots place each dot at its barycentric coordinates.
The Dirichlet draws are removed.

Evidence: figure/fig2/figure2.svg and its 600 dpi PNG, opened beside Figure 1A.
The generator reports 0 dots outside their triangles, and the verify script
passes. No review: illustrative dot positions that no claim relies on, and
the caption notes say they are illustrative.

Revisit if: Figure 1A's schematic changes; rerun the generator.

## 2026-11-30 — Restructure Figure 2 to the second draft (workflow A, scaling B, three-marginal E)

Context: the user's revised outline swaps A and B. A becomes a one-row
workflow with "Marginal choice (a, b)" as an input. B shows the scaling of V
to Ṽ (Sinkhorn arrow, marginal bars) and Ṽ = W̃MH̃ with five key properties.
C's arrow reads "1..k components". E drops Homoskedastic and adds a marginal
row.

Decision: implement the draft and correct its maths. Uniform targets are
1/m and 1/n, not 1/n and 1/m. Expression is written ρ_i/T, γ_j/T, because
Liberation Sans lacks ∝. Landa's empty cell becomes l_i², h_j² with a footnote.
The row is labelled "Target a, b". μ is defined as the diagonal of M. The ‡
footnote ("Ṽ = V/T: no Sinkhorn iterations") is a proposal awaiting the user.

Evidence: artifact/20261130_figure2_math_check.md, "Second draft"; the Codex
review artifact/handoff/20261130-1642_codex_figure2_second_draft_review.md.
It found B, C and E correct and asked for the target label and caption scope,
both applied. figure/fig2/figure2.svg (180 × 167.6 mm) passes the verify
script, and the PNG was opened.

Revisit if: the user changes ‡ or the "H (proportions)" label in A.

## 2026-11-30 — Trim B key properties to four and name CA and bi-whitening in E

Context: user review of the second draft. Requests: move "Marginal choice"
next to (a, b) in A; shorter marginal bars in B; B properties reduced to four
with a = Ṽ1_n, b = Ṽᵀ1_m first and "Diagonal of M sums to 1"; a smaller box;
E footnotes saying Expression is correspondence analysis of Ṽ with the
trivial dimension kept and Landa reproduces Landa's bi-whitening.

Options: state the two equivalences in a new table row or in the existing ‡
and † footnotes. Chosen: footnotes, so the Uniform column needs no entry.

Decision: implemented as requested; a = W̃μ and b = H̃ᵀμ removed from the
figure (still in the caption draft as (a, b) = (Ṽ1, Ṽᵀ1) only). Bi-whitening
stated "up to a constant" because Z = Q/σ₁(Q).

Evidence: derivations and check in `artifact/20261130_figure2_math_check.md`,
section "Third revision"; package GeneralDualSimplex 0.44.0, 18a2f21.

Revisit if: the package changes the Landa construction or the Expression
scaling.

## 2026-11-30 — Footnote that Uniform reproduces Figure 1's Sinkhorn scaling

Context: the user asked for a 2E note that the Uniform marginal reproduces the
Sinkhorn scaling used in Figure 1.

Decision: footnote § on Uniform: "Ṽ reproduces the Sinkhorn scaling used in
Figure 1." Same sentence in the caption draft. A first version said "up to a
constant"; review found the factor is 1 for the current Figure 1 archive
(GeneralDualSimplex 0.42.0 Uniform), n only against legacy DualSimplex.

Evidence: `artifact/20261130_figure2_math_check.md`, "Third revision",
paragraph "Uniform"; legacy DualSimplex 089c982 / Uniform Ṽ = n entrywise.

Revisit if: Figure 1 switches to another scaling.

## 2026-11-30 — Distinguish Figure 1E boxplots by fill

Context: the user wanted black outlines for both stages and a lighter
version of the After colour as its fill.

Decision: use white for Before and pale orange (#F7D7BF) for After, with
black outlines and matching legend swatches. Keep the point colours for
visibility against the fills.

Evidence: the main SVG, PDF and 600 dpi preview, and the ratio chunk in
figure/fig1/revised/figure1_components.Rmd. The render uses the saved ratio
data. Box and point geometry match backup 005. Inkscape measured the text
inside the panel, and the rendered crop was opened.

Revisit if: the scaling palette changes.

## 2026-12-01 — Use percentages in Figure 1F and compare the GM3 archive

Context: the user requested new histogram labels and a second Figure 1
using the supplied BK coordinate-optimization archive.

Decision: report the percent of pooled noiseless features per histogram
bin and keep the existing base-10 transform. Keep the main fixed-level
example at 1/16. Use the shared level 1/4 for the comparison copies since
the BK archive lacks 1/16. Each copy displays its own sweep and uses its
complete variance-share pairs. Save both vector figures and a side-by-side
PNG under figure/fig1/comparison.

Evidence: figure/fig1/comparison/README-gm3.md lists checksums, sample
coverage and limits of the comparison. The histogram percentages sum to
100 before dividing the bars at the colour cutoffs. Opening the rendered
previews and checking the Inkscape text bounds confirmed all three layouts.
The fresh Claude review is recorded in
artifact/handoff/20261201-1543_claude_fig1_gm3.md.

Revisit if: the archive or the fixed-level example changes.

## 2026-12-01 — Add an empirical trend to Figure 2E and adopt the user's E wording

Context: the user sent a new E draft (title Z_ij/V_ij ≈ κ(ρ_iγ_j)^p, ρ and γ
as row and column means, new footnotes) and asked for the right-hand trend
plot from `261201_figure2.Rmd`, in Figure 2's style, with a fitted-equation
inset.

Options: draw with ggplot and import; or extract the data in R and draw in the
Figure 2 generator. Chosen: R writes binned means, 5–95% bands and OLS fits
(`figure/fig2/panelE/`); `make_fig2.py` draws them, so fonts and lines match.

Decision: follow the draft wording. Kept two verified details that differ from
the draft: Uniform targets a_i = 1/m, b_j = 1/n; Expression written a_i = ρ_i/Σρ
(no ∝ glyph in Liberation Sans). The figure's § and † say "reproduces" without
"up to a constant" as drawn by the user; the caption draft keeps the constant.

Evidence: fitted p −0.99924, −0.500000, −0.499998 (Uniform, Expression,
Landa); `artifact/20261130_figure2_math_check.md`, "Fourth revision".

Revisit if: the archives change or the user wants "up to a constant" back.

## 2026-12-01 — Label the nominal variance relation in Figure 1B

Context: the user requested a variance-relation heading, the row labels
model and f type, and two notes styled like Figure 2E.

Decision: close the variance bracket after the observed entry and retain
the four existing variance classes. Define V* as the pure (noiseless)
signal and place the pre-clipping Normal caveat below the table in gray.
State the conditional interpretation and post-clipping dependence in the
caption.

Evidence: the main Figure 1 SVG, PDF and 600 dpi PNG. Inkscape measured
the title, labels and notes inside the allocated area. An XML comparison
with backup 007 verified the edit is confined to the B artwork. The
Normal qualification follows artifact/20261029_normal_after_clipping.md,
section “Two after-clipping targets”. Claude's review is recorded in
artifact/handoff/20261201-1939_claude_fig1b_variance.md.

Revisit if: the table is expanded to include the clipped variance function.

## 2026-12-01 — Align the Figure 1B table with the variance operator

Context: the user asked to narrow 1B, align the start of “model” with “Var”,
and apply the same layout to the GM3 figure.

Decision: narrow the table to 54.6 mm and keep it right-aligned to C. Align
its notes to its left edge. Use the same table in the main figure and both
copies in the archive comparison.

Evidence: Inkscape measured the “m” and “V” within 0.02 mm of one another.
The 600 dpi main crop and side-by-side preview were opened. XML checks
match the B artwork across all three figures and verify the other artwork
against the prior masters. Backup 008 holds the previous main SVG.

Revisit if: model labels or column widths change.

## 2026-12-01 — Align the model label with the start of the variance heading

Context: the user clarified that “model” should align with the V in
“Variance relation” and requested a commit.

Decision: keep the table 54.6 mm wide and shift it and its notes left.
Apply this placement to the main SVG, the GM3 figure and the matched
current-archive copy.

Evidence: the Inkscape glyph boxes for “model” and “Variance relation”
agree horizontally within 0.02 mm in all three figures. Backup 009
records the previous placement. The table wording and formula were
reviewed in artifact/handoff/20261201-1939_claude_fig1b_variance.md.

Revisit if: the heading or first-column typography changes.

## 2026-12-03 — Keep only the active Figure 1 versions in the working directory

Context: the user asked to commit the pending Figure 1 files and remove
superseded artwork while keeping the current archive comparison.

Decision: checkpoint the two legacy generated plots and existing simplified
layout deletions in `456a870`. Keep that commit on
`backup/figure1-pre-cleanup-2026-12-03` and the simplified artwork in its
parent. On main, keep the current 1/16 figure, the two 1/4 comparison
copies, their plot sources and inputs, the caption, and the design references.
Move the active rendering files to `figure/fig1/` and retain an editable
template for the side-by-side preview.

Evidence: all three SVG masters and plotted input files match the checkpoint.
The relocated R runner produces the same plot code apart from file paths,
and the old and new assemblers produce identical SVGs from the saved panels.
Re-exported the main and GM3 PDFs after finding that they preceded the panel
C adjustment, and rebuilt the side-by-side preview from the saved PNGs.

Revisit if: an old layout needs to be restored or a new comparison is added.

## 2026-12-07 — Redraw Figure 1 in two layouts from the revised outline

Context: the user supplied a six-panel outline and requested the current
coord-optimization archive, a unified workflow, and a second arrangement
with D and E together.

Decision: checkpoint the complete earlier figure tree on
`backup/figure1-pre-revision-2026-12-07` at
`aa77b18bf00aeadec9a1335700362f6c72491e8b`. Build both revised masters in
`figure/fig1/revision/`. Group the errors by metric and show the RMSE scale for
each factor in both panels. Place the workflow across the full width and use
hats on its estimated factors. Draw the compact plots at their final widths
and use a shorter title and two-line spectrum legend for compact D. Keep the
figure title and descriptive caption outside the artboard.

Evidence: the uploaded outline in `figure/fig1/revision/reference/`, the
archive checksum in that revision's README, and a column-by-column comparison
against the plotted inputs at the backup commit. Every plotted column
matched, including the factor labels and levels. The 600 dpi proofs and
Inkscape text bounds passed after the compact spectrum was adjusted. See
`artifact/handoff/20261207-1753_claude_figure1_revised_response.md`.

Revisit if: one of the two layouts is selected for the manuscript or the
simulation archive changes.

## 2026-12-07 — Use r and c for target totals in Figure 2

Context: the user assigned r and c to the target row and column totals and
D_a and D_b to the scaling matrices found by Sinkhorn–Knopp.

Decision: apply the notation to the active Figure 2 master, generator and
caption. Use D_r and D_c for marginal standardization and the GSVD
coordinates. Document the symbol mapping for the earlier derivations.

Evidence: the generator reproduced all stored numerical inputs. The
Inkscape bounds and 600 dpi render passed, and the pixels outside the
edited labels matched the previous master. Claude reviewed the formulas
and inputs in `artifact/handoff/20261207-1848_claude_figure2_notation_response.md`.

Revisit if: the manuscript notation and Methods are updated to match Figure 2.

## 2026-12-07 — Match Figure 3 to the PDF's noise-level slice

Context. The user supplied a PDF outline, an Rmd and two simulation archives.
The PDF and the Rmd select different noise levels for the variance plots and
the spectra. The user also requested a layout with A and B on one row.

Options. Use the 1/4 filters in the Rmd, use one level throughout, or match
the levels in the PDF.

Decision. Use 1/4 in A's scaled-matrix plot and 1/16 in A's standardized
plot, B and the two spectra in C. Label the levels in the artwork and keep
the noiseless control where the draft shows it. Retain the full series for
the ratio and error plots. Keep two 180 mm SVG masters. Stack the subplots within each
column in the one-row A/B layout, and use the Figure 2E colours for Uniform,
Expression and Landa.

Evidence. The reviewer independently recomputed A and B and compared the
results with the bar heights in the PDF. The review identified the mixed
levels in A. See `artifact/handoff/20261207-1925_claude_figure3_review_response.md`.
The archived data and source build are identified in each panel's `package_commit.txt`. Uniform RMSE
matches the Figure 1B and 1C input data at
`380adacc9c631a9f33e447f6803c4bf78e59629e`. The Inkscape text bounds check
and visual inspection of the 600 dpi renders passed for both layouts.

Revisit if. The user selects a layout, changes the source archives, or asks
to show a different noise level in A, B and the spectra in C.

## 2026-12-07 — Use noise level 1/16 throughout the Figure 3 representation plots

Context. The two plots in A used different noise levels to match the
PDF outline. The user asked for one level across the representation plots.

Options. Keep the outline's mixed levels or use a common level.

Decision. Use 1/16 in both plots in A, in B, and in the two spectra in C.
Keep the noiseless controls where shown. The ratio in C and the RMSE
plots in D retain the full noise-level series.

Evidence. The rerun from the two archives gave identical Before bars in
A's two plots and reproduced the previous noiseless values. Against
`ab694f4`, only A's scaled-matrix artwork changed in either SVG and in
the 600 dpi renders. The rendered text passed Inkscape bounds checks.
See `artifact/handoff/20261207-1933_claude_figure3_noise_level_response.md`
for the independent review.

Revisit if. The user changes the noise level for the representation plots.

## 2026-12-07 — Split the Figure 3 error panel by metric

Context. The user asked to remove the A–C headings and to arrange the two
error metrics as separate panels, following Figure 1.

Decision. Keep the A–C letters and subplot labels. Put the noise level
beside B's legend. In both layouts, put projection error in D with H
followed by W, and deconvolution error in E with W followed by H. Keep the
same RMSE scale for a given factor across the two panels.

Evidence. The A–C plot groups match `61800d7`. The four error plot
sources match after accounting for the factor titles. The input files
match byte for byte. The 600 dpi proofs and Inkscape text bounds passed
for both layouts.

Revisit if. The factor order or the two-panel comparison changes.

## 2026-12-07 — Simplify the Figure 3B and 3C labels

Context. The user asked to remove both subplot titles in B and the ratio
plot title in C, and to put B's legend beside the total variance plot.

Decision. Keep the 1/16 annotation beneath B's total plot. Place the two
colour keys to its right. Narrow the total plot in the long layout to
make room for the legend.

Evidence. Both 600 dpi renders and the Inkscape bounds passed. The plot
inputs match the previous commit.

Revisit if. The widths of the B plots change.

## 2026-12-09 — Refresh Figure 1 from the five-level simulation archive

Context. The user asked to render both Figure 1 layouts with
`/data/k3_simulation_balanced-population.rds` and keep all five perturbed
levels readable.

Options. Keep the fractions or write them as powers of ten. For the
fixed-level panels, keep a single comparable example or change the
panel layout to show the sweep.

Decision. Retain uniform marginals and show all five perturbed levels
and the noiseless control in B, C and D-right. Set the fraction labels
vertically at the existing type size. Keep Normal, Poisson, Gamma and NB
in that order, and use 1/10 in D-left, E and F because it is the closest
available level to the earlier 1/16 on a log scale. Record the level in
the saved plot inputs. Keep W followed by H in C.

Evidence. The archive checksum and package versions are in
`figure/fig1/revision/README.md`. The B and C inputs match the archived
evaluation values. The D ratios are complete, and the two layouts use
identical inputs. Both 600 dpi proofs and the Inkscape text bounds
passed, including the tick labels in all five sweep plots per layout.
Claude passed the final artwork and inputs in
`artifact/handoff/20261209-1208_claude_figure1_archive_response.md`.

Revisit if. The simulation archive or the fixed-level comparison changes.

## 2026-12-09 — Use the row layout and powers of ten for Figure 1

Context. The user selected the row layout and asked for scientific notation
on the noise levels.

Options. Keep the fractions or label the perturbed levels as powers of ten.

Decision. Use powers of ten in the row layout, including the example level
in D-left. Keep 0 for the noiseless control and list levels in increasing
order from left to right.

Evidence. The labels correspond one-to-one to the sweep levels in the
saved inputs. The row layout retains the plot positions and data from the
five-level refresh.

Revisit if. A new archive uses noise levels between powers of ten.

## 2026-12-09 — Promote the row layout to the main Figure 1

Context. The user selected the row layout with slanted scientific-notation
ticks and asked to clean up the earlier versions.

Options. Keep multiple versions in the active directory or archive the
alternates and retain a single master.

Decision. Use `figure/fig1/figure1.svg` as the master and place its caption,
exports and panel inputs beside it. Preserve the superseded layouts and
comparison on `backup/figure1-pre-promotion-2026-12-09` at
`2430ea30948b98da90d8d2197e72ba126c3def9e`. Keep only the earlier schematic
coordinates required by the Figure 2 renderer in a non-rendering definition
group in the Figure 1 master.

Evidence. The promoted artwork uses the selected row layout. Figure 2's
existing generator produces the same SVG bytes with no Figure 2 edits.

Revisit if. The earlier comparison or the long layout is requested again.

## 2026-12-09 — Refresh the Figure 3 row layout and group scree plots by noise model

Context. The user supplied a five-level archive and a revised Figure 3 Rmd.
They selected the row layout and requested scientific notation as in
Figure 1, with scree plots for NB and Gamma only.

Options. Retain the old grouping by marginal or follow the Rmd's grouping
by noise model. Extend the fixed-level plots to the sweep or use the Rmd's
fixed level and show the sweep in the ratio and error plots.

Decision. Render the row master with the supplied balanced-population
archive. Use 10⁻¹ in A, B and both scree plots. Keep the noiseless control
in A and throughout the sweep. Plot Raw, Uniform, Expression and Landa in
C, with the existing marginal colours and a dashed Landa scree curve to
make its near overlap with Expression visible. Keep all five perturbed
levels in the C ratio and both RMSE panels.

Evidence. The archive checksum, recorded version and full reader commit
are in `figure/fig3/panelC/package_commit.txt`. Saved ratios and errors
match the corresponding archived evaluations. A fresh singular value
decomposition checks the saved scree values for one seed per displayed
model and marginal. The 600 dpi proof and Inkscape text bounds pass,
including the five tick labels in each noise-model facet of the sweep plots.
Claude approved the data and artwork in
`artifact/handoff/20261209-1308_claude_figure3_archive_response.md`.

Revisit if. The archive, the fixed comparison level or the selected
noise models change.

## 2026-12-09 — Frame Figures 2 and 3 around scaling-invariant dual simplices and noise-matched scaling

Context. The literature reviews show that the tri-factorization, the
CA–latent class link and bi-whitening are known. The user asked what is new
and how Figure 2 should show it.

Options. Claim the combination of known parts, or claim that any positive
scaling keeps the linked dual simplex and that the scaling should match the
noise.

Decision. Adopt the second framing as the working direction. Drop the current
Figure 2E and discuss the exponents in the text. The proposed Figure 2 and 3
layouts, the Figure 2C data and the new baselines are not yet decided.

Evidence. Figure 3 inputs at `ab694f465d800b744468457443a97028b454a892`:
Expression has lower H RMSE than Uniform in 240 of 240 same-seed Normal,
Poisson and NB comparisons, and Uniform is lower in 80 of 80 multiplicative
ones. Exploratory, unreviewed simulations and the full discussion are in
`artifact/20261209_novelty_and_figure2_3_redesign.md`.

Revisit if. An unscaled or KL-NMF baseline matches Expression, or a primary
source already shows linked simplices under general scaling.

## 2026-12-10 — Standardize manuscript notation on (r, c) marginals and (a, b) scaling factors

Context. `README.md` previously used `r, c` for diagonal scaling weights and
`a, b` for row and column marginals, whereas the `(r, c)`-scaling literature
and Figure 2's working drafts use `r, c` for row and column marginals and
`a, b` for scaling factors.

Options. Keep `README.md`'s old convention and rewrite Figure 2, or swap the
manuscript-wide notation table in `README.md` to match `(r, c)`-scaling.

Decision. Adopt `(r, c)` for row and column marginals (`r = Ṽ1`, `c = Ṽᵀ1`)
and `(a, b)` for positive scaling factors (`Ṽ = D_a V D_b`) as the canonical
manuscript notation in `README.md`. Update `Z` to "marginal-weighted matrix"
and `Φ, Ψ` to "projection matrices" in the same table to match the Figure 2
redesign terminology. Earlier drafts such as `artifact/20261206_method.md`
still reflect the pre-swap symbols until revised.

Evidence. User confirmation on 2026-12-10; `README.md` lines 94–114 checked
for every algebraic identity after the symbol swap.

Revisit if. A journal or co-author requests reverting to `(a, b)` marginals.

## 2026-12-10 — Redraw Figure 2 around the linked simplices and prescribed marginals

Context. The user supplied an A–D draft and asked for plotted noiseless
examples in C, the manuscript marginal notation throughout, and a merged
standardization and subspace-estimation step in D.

Options. Preserve the earlier formulation on the active figure or keep it
on a backup branch and use the supplied A–D layout.

Decision. Use the supplied layout. Preserve the previous figure on
`backup/figure2-pre-redesign-2026-12-10` at
`da16c76fbb667d6393fb069df6d2061dd5eaa376`. In C, use the same noiseless
seed-1 run for all three marginal choices. Use independent CA projections,
shared plot limits within each simplex type, and axis signs oriented to the
expression solution. Draw and separately normalize r then c from one
`set.seed(1)` stream of uniform draws on [0.1, 1.1]. Keep the caption separate.

Evidence. The simulation source, archive checksum and scaling build are
recorded in `figure/fig2/panelC/package_commit.txt`. The generator
`figure/fig2/panelC/project.R` reports the marginal sums and linked equation
residual and compares the expression vertices to the stored ground truth.
Claude independently reproduced the projections and checked the formulas
and plotted data in `artifact/handoff/20261210-1733_claude_figure2_redesign_response.md`.
The final A heading states the noiseless factorization assumed by the draft
caption and retains the sum-to-one formula. The C heading retains (r, c).
The final 600 dpi render, Inkscape text bounds and plotted coordinates were
checked.

Revisit if. The single noiseless example or the scaling choices in C change.

## 2026-12-14 — Add Homoskedastic and QVF comparisons in Figure 2S

Context. The user supplied the Homoskedastic and QVF balanced-population
archive and asked for a supplement in the Figure 3 layout, with NB and
Normal in panel C.

Options. Use the archived marginal schemes in the same five-panel layout,
or add the earlier Figure 3 marginal schemes to the supplemental plots.

Decision. Figure 2S uses both schemes in the supplied archive, with Raw or
Before where the corresponding Figure 3 panel uses it. The scree plots show
NB and Normal, and the ratio plot includes those models and the noiseless
control. Panels A, B and the scree plots use the same perturbed SNR as
Figure 3. Remove the standalone bottom SNR label from both B panels.

Evidence. The source archive, version, checksum and reader build are in
`figure/fig2S/panelC/package_commit.txt`. Raw ratios agree with the
corresponding saved Figure 3 ratios within plotting precision. Both 600 dpi
exports were opened and their editable text passed the Inkscape bounds
checks. Removing the bottom label was the sole change to the Figure 3 SVG
relative to the start of this task. Claude approved the data selection and
panel mapping and verified the archived QVF fits in
`artifact/handoff/20261214-0434_claude_figure2S_review_response.md`.

Revisit if. The set of marginal schemes or noise models changes.

## 2026-12-14 — Add Expression as the reference in Figure 2S

Context. The user requested Expression as the reference scaling and taller
lower B plots in Figures 3 and 2S with their lower edges aligned to A.

Options. Add the matched Expression runs from the Figure 3 archive, or
rerun the simulation for the reference.

Decision. Use the archived Expression runs and retain the Figure 3
Expression colour. Keep the NB and Normal comparisons in 2S-C. Use open
points and a dotted line for QVF so the nearby Expression curve remains
visible. Extend the lower B plots upward by 2 mm while retaining the common
lower axis position.

Evidence. The run grid and raw feature statistics agree between archives.
The Expression ratios and RMSE match the corresponding Figure 3 inputs.
Both archives are identified by checksum in
`figure/fig2S/panelC/package_commit.txt`. Claude verified the reference and
documented how the existing pooled bins can split tied boundary ranks in
`artifact/handoff/20261214-0445_claude_figure2S_expression_review_response.md`.

Revisit if. The reference archive or the panel layout changes.

## 2026-12-14 — Show every noise model in the Figure 2S ratio plot

Context. The user clarified that the rightmost plot in 2S-C should cover
every noise model in the archive.

Options. Apply the scree-plot model selection to all of C, or use the full
sweep for the ratio plot.

Decision. Show the noiseless control, Normal, Poisson, Mul and NB in the
ratio plot. Keep NB and Normal in the scree plots and let the ratio plot
use its data range.

Evidence. The archived runs and the two source checksums are recorded in
`figure/fig2S/panelC/package_commit.txt`. Claude checked the expanded ratio
inputs and verified the previously plotted values in
`artifact/handoff/20261214-1808_claude_figure2S_all_noise_review_response.md`.

Revisit if. The archived noise models or the sweep change.

## 2026-12-17 — Renumber the marginal-scaling simulation figure as Figure 4

Context. The user plans to insert a new Figure 3 after Figure 2.

Options. Reserve Figure 3 now or renumber when the new artwork is ready.

Decision. Reserve Figure 3 now. Move the former Figure 3 files to
`figure/fig4/`, rename the standalone Panel 4E image, and update active
references. Keep the numbering in archived reviews and source contents.

Evidence. The user's 2026-12-17 request sets the figure order. The old and new
SVG masters render to identical 600 dpi PNGs.

Revisit if. The planned insertion changes position.

## 2026-12-14 — Convert noise displays to nominal SNR, promote Figure 1 scree overlay, and label multiplicative noise as Mul (recorded 2026-12-18)

Context. On 2026-12-14, the user requested converting displayed noise levels across Figures 1 and 3 to nominal SNR, promoting the Figure 1D raw-vs.-scaled scree overlay to the main Figure 1, and replacing "Gamma" labels with "Mul" / "Multiplicative".

Options. Retain archived noise-to-signal ratios and separate scree-overlay files, or display reciprocal nominal SNR across figures and consolidate on the scree-overlay Figure 1.

Decision. Display nominal SNR (reciprocal of archived noise-to-signal variance ratio; ∞ for noiseless, 10⁴ to 10⁰ for perturbed runs) across Figures 1 and 3 (`836133266df13d6faf2771f9b9ff569aae2fd861`), add uniform-totals context to Panel 1A and lighten its citation while promoting the scree-overlay layout to `figure/fig1/figure1.{svg,pdf,png}` (`f31417552de4ed59932a7d7e734a12391318f8a8`), and standardize "Gamma" labels to "Mul" / "Multiplicative" across figures (`f498af31514def11c890d1402d2e473ddccce9ba`).

Evidence. Nominal SNR conversion was reviewed by Claude Opus 5.5 (`artifact/handoff/20261214-0350_claude_figure_snr_review.md`; session `e341dd42`); scree promotion and multiplicative relabeling altered no plotted values.

Revisit if. The simulation archive calibration or panel layout changes.

## 2026-12-15 — Promote Figure 2 layout and add realizable cone-to-simplex draft (recorded 2026-12-18)

Context. After promoting the seed-1000 `figure2-proposed` layout to `figure/fig2/figure2.*` and creating a coupled Panel 2B comparison draft (`434e4b6969ce8e761b23cacc332d9b406100a862`), review found the comparison draft's Panel B triangles were not nonnegatively realizable (`x₁ x₃ᵀ = -0.166 < 0`). The user asked for a 5-panel cone-to-simplex design built from an explicit nonnegative rank-3 factorization, and on 2026-12-18 identified that cone draft as the active Figure 2 review target while redesigning the Figure 1 → Figure 2 narrative bridge.

Options. Keep the promoted 4-panel `figure2.svg` as the active review target, or review and iterate on the 5-panel cone-to-simplex draft until a final redesign (Option A1/A2) is chosen.

Decision. Preserve the promoted 4-panel master `figure/fig2/figure2.{svg,pdf,png}` on disk (`434e4b6969ce8e761b23cacc332d9b406100a862`), mark `figure2-proposed.*` superseded (`c7101d0ee0fc4d28ea1abd7f844429716e649d68`), and designate `figure/fig2/figure2-cone-draft.{svg,pdf,png}` (`c7101d0ee0fc4d28ea1abd7f844429716e649d68`, center boxes aligned in `3621cae4e6a611c7bb368d9f1c52640e9ca18b76`) as the active Figure 2 review target in `figure/fig2/README.md`.

Evidence. Promotion and coupled draft reviewed by Codex GPT-6.2-Sol (`artifact/handoff/20261215-0240_codex_figure2_promotion_and_draft_review_response.md`); cone-to-simplex draft reviewed by committee (Claude Opus 5.5 + Codex GPT-6.3-Astra, `artifact/handoff/20261215-0343_committee_figure2_cone_draft_response.md`) and Codex GPT-6.2-Sol (`artifact/handoff/20261215-0410_codex_figure2_cone_draft_review_response.md`); user selected the cone draft as active review target in session `604cca99` (`artifact/handoff/20261218-0328_committee_fig1_fig2_narrative_bridge_response.md`).

Revisit if. The user selects and promotes a final Figure 2 redesign (Option A1/A2 in `artifact/20261218_figure2_redesign_drafts.md`).

## 2026-12-16 — Use "center of mass" wording in CA geometry presentation figures (recorded 2026-12-18)

Context. While preparing the lab work-in-progress presentation schematics (`figure/extra/ca_geometry/` and `figure/extra/rnaseq_gene_view/`), the user noted colleagues commonly say "center of mass" rather than "weighted center".

Options. Retain "weighted center" across presentation SVGs and slide text, or adopt "center of mass" after verifying mathematical accuracy.

Decision. Replace "weighted center" with "center of mass" across `figure/extra/ca_geometry/` and `figure/extra/rnaseq_gene_view/`, add column-view `fig4_weighted_col.{svg,png}` and simplified `panel3E_simplified.png` (later renamed `panel4E_simplified.png` in `8086faa`), and commit in `ff0f5c89b1c444e374aa9e85ec1fd50cbc99ddcd`.

Evidence. Claude Opus 5.5 verified the center-of-mass claims and updated figures (`artifact/handoff/20261216-0523_claude_verify_center_of_mass_claims_response.md`) and simplified Panel 3E (`artifact/handoff/20261216-0415_claude_panel3E_snr100_1_review_response.md`).

Revisit if. Presentation schematics are adapted into manuscript Figure 3.

## 2026-12-18 — Refresh AGENTS.md and Paseo workflow after 10-day audit

Context. A 10-day audit of active Paseo chat histories (2026-12-08 to 2026-12-18; 29 manuscript sessions and 3 package sessions) found outdated provider examples in `AGENTS.md`, an uninstalled bundled `paseo` skill, outdated `Advisor - Codex` profile pointing to `gpt-6.2-sol`, unrecorded figure promotion status, and recurring prompt boilerplate.

Options. Build broad new scripts, custom skills, and directory restructurings, or adopt a lean P0/P1 core focused on Paseo profiles, bundled `paseo` skill installation, targeted `AGENTS.md` edits, and active promotion records.

Decision. Adopt the committee-converged lean core (`artifact/20261218_workflow_improvement_report.md`): update Paseo profiles (`Advisor - Opus 5.5`, `Advisor - Neon`, `Advisor - Astra 6.3` with cross-repo-safe read-only + visual-disclosure `systemPrompt`; `Implementer - Hydrogen`, `Implementer - Sol 6.2`, `Implementer - Sonnet 5.5`), install Paseo's bundled `paseo/SKILL.md` across all three provider skill directories while leaving `paseo-committee` unmodified, refresh `AGENTS.md` (provider-neutral roles, exact `create_agent` syntax, reviewing-model attribution, manuscript no-experiments suffix, 1-reconciliation committee cap preserving dissent, shared-checkout precaution, and the `2026-12-18` multi-version figure house rule), record active targets on line 1 of figure READMEs, backfill missing December decisions, and refresh `todo.md`. Defer any global `renv` upgrade of `GeneralDualSimplex` (`0.38.0` → `0.48.0`) due to the silent `(a, b) ↔ (r, c)` swap risk (`../general_dual_simplex/.ai/decisions.md`, `adc58ef59e44e4179b69f9d824b82913eb16ac2a`).

Evidence. Full audit and 2-round converged committee review by Claude Opus 5.5 (high) and Codex GPT-6.3-Astra (high) in `artifact/20261218_workflow_improvement_report.md`. Three-provider smoke tests (`d522d415`, `6ecd4c7f`, `4678c37f`) verified `paseo` skill discovery (`YES` on Claude, Antigravity, Codex), same-host workspace inheritance, verbatim `systemPrompt` delivery on Claude and Antigravity, and `supportsAppendSystemPrompt: true` plus behavioral compliance on Codex.

Revisit if. The user adopts Poppler in `README.md`, revises `artifact/handoff/` retention, or approves `script/verify-svg.py`.

## 2026-12-19 — Write V = WH for factorizable data and V_obs for perturbed data

Context. `README.md`, Methods and Figure 1 use `V* = WH` for the noiseless signal and `V` for observed data. The user does not want readers to think that the method works only in ideal conditions.

Options. (1) Keep `V*` and `V`, and start Panel 2A from observed `V` (preferred by Codex GPT-6.3-Astra and Claude Opus 5.5). (2) Define `V = WH` as factorizable nonnegative data and give perturbed data its own symbol (`V_ε` or `V_obs`).

Decision. Option 2 with `V_obs`, for all figures and text. The main text may stay informal, as is usual in the target journals; Methods or Supplementary Notes state the exact conditions (number of components `k`, noiseless geometry, feasibility of uniform scaling). Applied on 2026-12-19 to `README.md`, `text/method/method.md` (conditions stated under "Mathematical setup"), `text/result/figure1.md`, Figure 1 (SVG, exports, caption, `assemble_layout.py`) and `figure/fig2/figure2_A_simple.*`. Earlier records and the superseded Figure 2 `_draft` and `_proposed` files keep the old symbols.

Evidence. `artifact/handoff/20261219-1945_astra_fig2A_notation_review.md` and its `_response.md`.

Revisit if. A reviewer or co-author reads `V = WH` as a claim that real data factorize exactly.

## 2026-12-19 — Assess the Random case in Figure 2D by recognizability

Context. Claude Opus 5.5 and Gemini 4 Neon recommended two plotted comparisons plus a prescribed-sums diagram for the Figure 2D draft. They observed that the archived Random example looked similar to Uniform.

Options. Plot the archived Random case alongside Uniform and Expression, or illustrate prescribed feasible sums with the diagram and two plotted cases.

Decision. Evaluate the Random case by whether both simplex structures are still recognizable under feasible random scaling. The user sees the visual similarity to Uniform as serving that purpose. The user asked for a visual draft of 2C first, with the Opus and Neon discussion of 2D to follow their review of 2C. The choice of 2D layout remains open.

Evidence. The existing examples are in `figure/fig2/backup_20261218/figure2-cone-draft.png`, Panel D, commit `3a434f8eba7fca2a5d2e31ce939b04efd6a75ea5`. The earlier review is in `artifact/handoff/20261219-2207_committee_fig2_CDE_reconciliation.md`. The user's rationale is about the visual example. The general link is justified by the noiseless identity.

Revisit if. The user has reviewed `figure/fig2/figure2_C_simple.png` and the committee can weigh the visual example against the space needed for it.

## 2026-12-20 — Assemble the full five-panel Figure 2 for review

Context. The user accepted the Panel C drawing and requested the full figure.

Options. Compare two scalings or include Random alongside Uniform and Expression.

Decision. Use `figure/fig2/figure2.png` for review and `figure/fig2/figure2.svg` for edits. Keep the archived Random pair. Its resemblance to Uniform illustrates recognizable simplex structure after scaling to randomly prescribed feasible sums. Explain the uniform-sums geometry of C in the caption.

Evidence. Claude Opus 5.5 and Gemini 4 Neon supported retaining Random. See the initial composite at `7e1f065ad81d29a28667f6c9e92229dff4e4dc1f`, Panel D and `figure/fig2/figure2_sources.md` for archive provenance and limitations.

Revisit if. The original simulation archive is verified or the user requests a different comparison.

## 2026-12-21 — Restore marginal-scaling simulations as Figure 3 and set the five-figure plan

Context. After completing the five-panel Figure 2 draft and reviewing the stale Figure 3–4 text (`fig3-4.pdf`) alongside `figure/fig4/figure4.png`, the user set the manuscript's five-figure structure: (1) Figure 1 uniform-scaling noise vulnerability, (2) Figure 2 positive diagonal scaling and linked dual simplices, (3) restore the marginal-scaling simulation benchmark as Figure 3, (4) dedicate Figure 4 to the correspondence analysis (CA) connection with classical contingency education data (touching on Poisson noise and referencing Figure 3), and (5) dedicate Figure 5 to real TCGA data analysis.

Options. (a) Keep Figure 3 reserved for CA or TCGA and leave the simulations at Figure 4; (b) restore the simulations as Figure 3 with Homoskedastic promoted to main Figure 3 and an early CA pointer in Figure 2 prose; (c) restore the simulations as Figure 3 with Uniform, Expression and Landa (keeping Homoskedastic and QVF in the supplement), leave `text/result/figure2.md` without an early CA pointer, and place CA/education at Figure 4 and TCGA at Figure 5.

Decision. Adopt option (c). Move `figure/fig4/` back to `figure/fig3/` (active review target `figure/fig3/figure3.png`, editable master `figure/fig3/figure3.svg`) and update active script/README references without regenerating artwork yet. Keep Homoskedastic and QVF in the supplementary figure (`figure/fig2S/`, to be renumbered) and cite them in `text/result/figure3.md`. Leave `text/result/figure2.md` unchanged (introduce CA in Figure 4). Draft revised `text/result/figure3.md` around the noise-dependent scaling reversal and submit it for fresh cross-provider review.

Evidence. Both Lead (`artifact/handoff/20261220-2005_lead_fig3_fig4_narrative_feedback.md`) and independent Codex GPT-6.3-Astra review (`artifact/handoff/20261220-2005_astra_fig3_fig4_narrative_review_response.md`) confirmed that `text/result/figure2.md` hands off directly to the simulation comparison, that the stale Figure 3 draft inverted the multiplicative-noise result (Uniform beats Expression and Landa in 100/100 matched `H` runs in `figure/fig3/panelD/input_data.rds`), and that the five-figure sequence is coherent provided Figure 4 demonstrates a clear GDS contribution beyond classical CA.

Revisit if. The chosen education contingency table fails to yield stable, interpretable GDS simplices beyond classical CA, or if Figure 3 artwork is refreshed to expose the multiplicative-noise reversal and reconcile archive/binning differences with Figure 1.

## 2026-12-23 — Redesign Figure 2A–C around the choice of row and column sums

Context. A figure-only reader could take the old Panel 2A to mean that Uniform and Expression are the only two choices, and could not see why the sums are changed. Panel 2C drew geometry that holds only for uniform sums, and its central box did not define `M`, `Ω` or `X`.

Options. (1) Add a motivation panel to Figure 1 or 2, or merge the motivation into 2A. (2) In 2C, note that the arrows are drawn for uniform sums, or rescale the ambient axes. (3) In 2C, show `Ṽ = W̃ M H̃`, derive it from `V = WH`, or only define `M`.

Decision. The user selected `figure/fig2/figure2.png` (review target) and `figure/fig2/figure2.svg` (editable master) with: 2A "Row and column sums need not be uniform", with three examples and original sums as dashed outlines; 2B "One SVD serves both simplices for any feasible sums"; 2C "Geometry of generalized DualSimplex" with axes scaled by `1/√c_j` and `1/√r_i`, and `M` defined as the component totals in `Ṽ`. `D_a`, `D_b`, `V_ss = c V_fs` and `T` leave the artwork; the factorization stays in the caption and text. "Marginal-weighted SVD" names `Ṽ = D_r Φᵀ Σ Ψ D_c`, not the ordinary SVD of `Z`. In Figure 1A, `W` is now blue and `H` orange to match the simplex colours in 2C.

Evidence. `artifact/handoff/20261223-1445_committee_fig2A_what_vs_why_response.md`, `artifact/handoff/20261223-1530_committee_new_motivation_panel_response.md` and `artifact/handoff/20261223-1720_committee_fig2_ABC_mock_response.md` (Codex GPT-6.3-Astra and Gemini 4 Neon). The committee did not see the rescaled axes or the final wording for `M`.

Revisit if. A new reader still cannot say why the sums are changed, or takes "scaled" axes to mean the scaled data `Ṽ`.

## 2026-12-23 — Make the three scalings in Figure 2D distinguishable

Context. The user could not tell the three 2D examples apart. Independent random sums average out and give nearly the Uniform simplices, so the 2026-12-19 test ("both simplices still recognizable") did not show what the sums change.

Options. (1) Keep Random. (2) Use Landa scaling. (3) Use sums that differ between groups of features.

Decision. Option 3: 10-fold larger row sums for the 50 markers of component 3 and equal column sums, with numbered vertices. A first version also raised the sums of every feature and sample dominated by component 3; the user found "10× for component 3" unclear, because the algorithm sees rows and columns, not components. The title stays "Both simplices remain recognizable under different scalings". Strips showing the sums were tried and dropped because the user found them unclear. An outline of the Expression simplex over the other plots was also dropped: each scaling has its own `Φ` and `Ψ`, so the overlay compared different coordinate systems. The headers now point to Figure 1 (Uniform is the original DualSimplex) and to correspondence analysis (reproduced by Expression), without citing Figure 4 by number. This adds an early CA pointer to the Figure 2 artwork, which the 2026-12-21 entry had left out of the text. Noisy data were also considered and not used. This replaces the archived Random pair. Landa stays in Figure 3. The third example keeps the user's name "Arbitrary feasible sums", with the line "For example, 10× row sums for markers of component 3", because both reviewers found "Arbitrary" alone misleading.

Evidence. On the 2D data the largest difference in coordinate values from Expression was 0.015 for Landa, 0.069 for Uniform and 0.065 for Random; each scaling has its own axes, so this only measures how similar the plots look (`out/20261223_fig2D_redesign/explore.R`, scratch). In one negative binomial draw, Uniform and Expression looked the same as without noise at SNR 10^4 and 100, and nearly so at SNR 10 (`explore_noise.R`, same folder). Plotted data: `figure/fig2/panelD/project_arbitrary.R`. Committee: `artifact/handoff/20261223-1955_committee_fig2_story_response.md` (Codex GPT-6.3-Astra and Gemini 4 Neon).

Revisit if. Readers take the marker-weighted example for a recommended scaling.

## 2026-12-23 — Refresh Figure 3 from the Figure 1 archive and match its SNR labels

Context. Figure 3 used the 0.47.0 version of `/data/k3_simulation_balanced-population.rds` (SHA-256 `eea9198b…`), whereas Figure 1 uses the 0.49.0 version (`1f68d68d…`). The two figures also labelled SNR differently.

Options. Keep the saved Figure 3 inputs, or extract them again from the archive used for Figure 1.

Decision. The user asked to re-render Figure 3 with the Figure 1 data and SNR format. SNR now reads ∞, 10⁴, 10³, 10², 10 and 1. At the user's request, noise models follow Figure 1's order (Normal, Poisson, NB, Mul) and "Before" and "Raw" became "Unscaled". Layout, colours and expression bins are unchanged; Figure 3 still ranks features across all runs, Figure 1 within each run.

Evidence. Panels A–D match the previous inputs to rounding. In panel E, only the Uniform fits changed, by at most 7.5e-4 in RMSE for `H` and 3.7e-7 for `W`. Expression now has lower `W` deconvolution RMSE than Uniform in 270 of 300 matched runs (Normal, Poisson and NB, five SNRs, 20 seeds), previously 269. The affected numbers in `text/result/figure1.md` and `text/result/figure3.md` were updated. Review: `artifact/handoff/20261223-2150_astra_fig3_refresh_review_response.md` (Codex GPT-6.3-Astra). Data: `figure/fig3/panel{A,B,C,D}/input_data.rds`; comparison scripts: `out/20261223_fig3_refresh/` (scratch).

Revisit if. The simulation archive is replaced again. (`figure/fig2S/` was refreshed later the same day; see the next entry.)

## 2026-12-23 — Use all 20 runs in Figure 1E–F and refresh Figure 2S

Context. Figure 1E–F dropped four Normal runs (seeds 2, 16, 19 and 20) because clipping set one feature to zero in every sample, and the script turned that feature's missing scaled variance into a missing total. Figure 3 and `text/method/method.md` keep every run and omit only such features. Figure 2S still used the 0.47.0 archives.

Options. Keep 16 paired runs in Figure 1E–F, or keep all 20 and omit the four all-zero features.

Decision. The user asked for 20 runs everywhere and for Figure 2S to be refreshed. Figure 1E–F now uses all runs. Figure 2S uses the 0.49.0 archives and follows Figure 1's SNR labels, noise-model order and "Unscaled" label. Figure 1 still ranks features within each run and Figure 3 pools ranks across runs.

Evidence. In Figure 1, only Normal in E and F changed: mean bin shares and totals by at most 0.15 percentage points, and mean shares at single ranks in E by at most 0.45. The four added runs also widen the range at some ranks. One number in the text changed (1.45% to 1.44%, `text/result/figure1.md`). At SNR 10 and in the noiseless control, the mean shares under the two ranking rules differ by less than 0.02 percentage points (`figure/fig1/panel{E,F}/input_data.rds` against `figure/fig3/panel{A,B}/input_data.rds`). All plotted Figure 2S values are identical to the previous ones. Comparison: `cmp.R` and `verify_review.R` in `out/20261223_fig1_fig2S_20runs/` (scratch). Review: `artifact/handoff/20261223-2255_astra_20runs_fig2S_review_response.md` (Codex GPT-6.3-Astra).

Revisit if. A noise setting sets many features to zero, so that omitting them changes the bins.

## 2026-12-23 — Fix the story outline and align Figures 1 and 3

Context. The Lead's figure-only review proposed rebuilding Figure 3 around matching the scaling to the noise model and replacing Landa with Homoskedastic. Figures 1 and 3 also used different colours and labels for the same things.

Options. (1) Rebuild Figure 3 as proposed. (2) Keep the outline and align only colours and wording.

Decision. Option 2. The user's outline is: problem; solution and concept; validation; why Expression and Landa look the same (correspondence analysis, Poisson noise of count data); real data; optionally a single-cell case with another optimization algorithm. The main message is the generalized DualSimplex workflow. Landa stays in Figure 3 as a hint towards Figure 4. The link between noise and scaling goes to the Discussion as a future direction.

Colours: Unscaled is grey in both figures, Landa is purple (#4B2E83) instead of the Signal blue, and the noise models in 1D have their own colours. Wording: "W (profiles)", "H (proportions)", "Subspace projection error", "Normalized singular value σᵢ" against i, and High, Middle, Low. "Uniformly scaled" (and "Scaled" in the narrow 1F strips) stays in Figure 1 by the user's choice, because row and column sums are not introduced until Figure 2; Figure 3 keeps "Uniform".

Evidence. No plotted mark moved, and all Figure 1 panel data are identical after a full re-render (`out/review_20261223/verify.R`, scratch). Committee on the story: `artifact/handoff/20261223-2219_committee_fig1-3_story_response.md` (Codex GPT-6.3-Astra and Gemini 4 Neon). The user then accepted its proposals for 2A (third choice of sums now reads "Tailor to a goal, e.g. Poisson bi-whitening (Landa)"), 3A–B (Z is the "Marginal-weighted matrix", as in 2B), 3C (open Landa points), 3D (W before H) and SNR 10 labels in 1E, 1F and 3B. The user declined a heading saying that Expression and Landa give similar errors. The marker example stays in 2D. How to show the subspace step in 1A is open; the user wants few words (mock-ups: `out/20261223_edits2/mock1A_sheet.png`, scratch).

Revisit if. Figure 4 does not explain the Expression–Landa similarity, or the Discussion needs the noise comparison in a main figure.

## 2026-12-23 — Put real data in Figure 4 and correspondence analysis in Figure 5

Context. The outline fixed earlier the same day placed correspondence analysis (CA) at Figure 4 and real data at Figure 5.

Options. Keep that order, or finish the method's story with real data before explaining the CA link.

Decision. The user swapped them. Figure 4 is the real-data test. Figure 5 is the CA link and why Expression and Landa scaling look the same, told as a side story. Figure 5 is worked on first, because it is largely independent and the user already has an idea for it. The CA draft text moved from `text/result/figure4.md` to `text/result/figure5.md`. Entries before this one use the old numbers. Figure 1 also has an alternative Panel A, `figure/fig1/figure1_alt1A.svg`; `figure1.svg` stays the review target until the user chooses.

Evidence. In the figure-only review, both committee members expected real data after Figure 3 (`artifact/handoff/20261223-2219_committee_fig1-3_story_response.md`).

Revisit if. Readers of Figure 3 need the Expression–Landa explanation before they can follow the real-data figure.

## 2026-12-23 — Limit the Expression–Landa similarity to balanced simulations

Context. Figure 3 shows Expression and Landa performing almost the same. The Lead predicted that stronger markers would separate them; the user recalled that they do not, and asked for a small simulation.

Options. (1) Treat the two as interchangeable for count data. (2) State the similarity only for the simulations shown and test more conditions.

Decision. The user asked to record the finding and to add further conditions to `todo.md` (higher `k`, unbalanced and rare components, and others). Until those are tested, the Lead recommends option 2, and Expression as the default for count data. The manuscript text is unchanged.

Evidence. `artifact/20261223_expression_landa_unbalanced.md`, with script and CSV of the same name (exploratory, no independent review). With balanced components the scalings stay nearly identical at every marker strength, so the Lead's prediction failed there. With unbalanced marker number, abundance or RNA content they separate, at most by a median 7.6% in H and 5.7% in W projection error (Poisson, SNR 1, 5 seeds), with Expression usually the better. Uniform was worse than Expression in all 120 unbalanced runs.

Revisit if. The wider simulations change the ranking, or show a condition where Landa is clearly better.

## 2026-12-23 — Make "CA draws the map; GDS finds its corners" the message of Figure 5

Context. Figure 5 exists to acknowledge correspondence analysis (CA). The data and the first two panels (counts; expected counts and Pearson residuals) were planned, but not the message.

Options. (1) CA draws the map; GDS finds its corners. (2) The independence part that CA removes is the constant coordinate that GDS keeps. (3) Every choice of sums is CA of a rebalanced table.

Decision. The user chose option 1 and the `housetasks` table, which replaces the planned education table: Bourdieu's table has no extreme rows or columns, and the user found its fits changed with the starting point. Options 2 and 3 can support the text. Mixtures in CA space are not claimed as new; latent budget analysis is the closest precedent (`artifact/20261210_correspondence_analysis_simplex_literature.md`).

Evidence. On housetasks, GDS coordinates under Expression equal CA standard coordinates to 4e-15, as the algebra requires. At `k = 3`, the positivity solver (used for the simulations) gave the same solution from 50 random starts, with corners at Wife, Husband and Jointly. The alignment solver gave similar corners; coordinate descent did not agree across all of 20 starts (`solvers.R`). Some tasks lie slightly outside the fitted triangle (Repairs has a share of −0.11). The tasks nearest the corners were Laundry, Repairs and Holidays in 189 of 200 multinomial resamples; Main meal replaced Laundry in the other 11. Limits: the third CA axis (11.4% of inertia) is not shown and holds 89% of the squared distance of Alternating and 88% of that of Official; Expression and Landa differ visibly on this table, so it cannot illustrate their similarity. Scripts: `out/20261223_fig5_ca/housetasks.R` and `check.R` (scratch, no independent review).

Revisit if. Readers see the corners as only restating the column names, or a reviewer sees the figure as claiming CA geometry as new.

## 2026-12-24 — Return correspondence analysis to Figure 4, with four panels

Context. On 2026-12-23 real data became Figure 4 and correspondence analysis (CA) Figure 5. After the unbalanced-data finding, the user considered moving CA back and using it, with Poisson noise, to support Expression as the default for real data.

Options. (1) Real data, then CA. (2) CA, then real data, with a new Poisson panel. (3) As 2, with panels A–D only and no argument for a default. (4) CA in the supplement and a sentence in the Figure 2 text.

Decision. The user chose option 3 and wants the figure short: counts; expected counts and residuals; CA map; GDS corners. Figure 4 says what Expression sums mean, not that they are best. Poisson noise appears as one line in Panel B. Figure 5 uses Expression as a starting point and compares it with other sums. This replaces the order in the entry "Put real data in Figure 4 and correspondence analysis in Figure 5". The draft text is again `text/result/figure4.md`. The first draft is `figure/fig4/figure4.png` (review target) and `figure/fig4/figure4.svg` (editable master).

Evidence. `artifact/handoff/20261224-0025_committee_story_order_response.md`. Codex GPT-6.3-Astra preferred CA before real data with a narrower Figure 4; Gemini 4 Neon preferred option 4. Both rejected the Poisson panel, which repeats Figure 3B, and the use of CA to justify a default.

Revisit if. The real-data result follows directly from Figure 3 or favours other sums; the same figure can then move to the supplement.

## 2026-12-24 — Promote the subspace version of Figure 1A and revise Figure 4

Context. A committee read Figures 1–4 before any text. It found the story mostly linear, with a break from Figure 3 to Figure 4, and could not see the subspace step behind Figure 1C–D.

Options. Figure 1: keep the DualSimplex text box, or use the pictures of the scaled matrix and the subspace. Figure 4: (1) name the CA weighting in A; (2) link the residuals to `Z` in B; (3) add a note in D that the fit is approximate.

Decision. The user promoted the picture version: it is now `figure/fig1/figure1.svg` (master) and `figure1.png` (review target). The former main figure is `figure/fig1/figure1_alt1A.svg`; the two swapped names, so earlier entries that mention `figure1_alt1A` mean the current main figure. In Figure 4 the user accepted (1) and (2) and declined (3), because real data are noisy and points outside the triangle are acceptable. A uses row and column masses instead of sums. C no longer draws CA points, which coincide with the GDS points; a line of text says so. D has smaller corner circles below the data points.

Evidence. `artifact/handoff/20261224-0300_committee_fig1-4_flow_response.md` (Codex GPT-6.3-Astra and Gemini 4 Neon). The committee saw the text-box version of Figure 1A and the first draft of Figure 4.

Revisit if. Readers take points outside the triangle in 4D for an error, or Alternating for a true mixture.

## 2026-12-24 — Link Figure 3 to Figure 4 through labels

Context. Two committees found the step from Figure 3 to Figure 4 the weakest in the story. The user asked whether the figures alone could make the link.

Options. (1) A correspondence analysis (CA) title in 4A plus linking sentences in the text. (2) Expression in the 4A title, with matching labels in 4B and 2D. (3) A closing panel in Figure 3, or the simulated data of Figure 3 in Figure 4.

Decision. The user chose option 2. 4A is titled "Expression sums in a textbook CA example"; its two lines give the question, N and the citation, then define CA by the masses drawn below. The 4B subtitle names "Marginal-weighted matrix (Z)", as in Figure 3B. The 2D subtitle for Expression is "Classical correspondence analysis (Fig. 4)", which reverses the 2026-12-23 choice not to cite Figure 4 there. The user also liked linking sentences in the text; they are not written yet. Also approved earlier the same day: "Subspace (SVD)" in 1A, "Generalized DualSimplex (GDS) workflow" in 2E, "Unscaled (V_obs)" in 3A–B, and the citation in 4A.

Evidence. `artifact/handoff/20261224-0520_committee_step34_brainstorm_response.md`. Both advisers preferred a CA-first title, together with a bridge in the text. The new labels have not been tested on fresh readers.

Revisit if. Fresh readers of the figures alone still see a break, or Figure 4 is renumbered. The figures cannot explain why Expression rather than Landa is followed.

## 2026-12-25 — Add an equation panel to Figure 4 and remove two notes

Context. A figures-only committee checked Figure 4 and still found a small jump or break from Figure 3. The user then revised Figure 4.

Options. (1) Only reword the notes in 4A–C. (2) Remove the unclear notes and show the decomposition of `Z` in its own panel.

Decision. The user chose option 2. New Panel C shows `Z = SᵀΣR = √r √cᵀ + Σ_{i=2}^{k} σ_i s_i r_iᵀ` and reads the first term as independence and the sum as association; the maps become D and E, so Figure 4 has five panels. The Poisson note under 4B and the note on linked corners were removed as unclear. 4A now says "House task vs. performer, 1,744 responses; Kroonenberg & Lombardo (1999)" and "Expression sums (Fig. 3) are the masses of correspondence analysis (CA)". The sentences on why the paper follows Expression and not Landa open the Figure 4 text (`text/result/figure4_draft.md`).

Evidence. `artifact/handoff/20261224-0600_committee_fig1-4_flow3_response.md`. Both reviewers verified `Z = √r √cᵀ + P/√N` and the CA match; the form with the sum has not been reviewed. It is exact when `k` is the rank of `Z`; this table has rank 4 and is fitted with `k = 3`.

Revisit if. Readers take `r_i` in the sum for a row mass, or the original publication shows that the counts are not responses.

## 2026-12-25 — Use n, P and "performer" in Figure 4 and plan new SVD notation

Context. In Figure 4, `r` meant both row masses and right singular vectors, N was no longer defined, 4B repeated the equation of 4C, and the columns had two names.

Options. For the SVD: keep `S, R`; use `U, V`; or choose new letters. For the total count: `N` or `n`.

Decision. The user rejected `U, V` because `V` is the data matrix, and deferred new SVD letters to `todo.md`. The total count is `n`, because capitals are for matrices. The 4B subtitle is "CA analyzes standardized residuals: (P − expectation) / √expectation, where P = counts / n" (user's wording; the Lead added the definition of P). The columns are "performers" in all panels.

Evidence. With `P = V/n`, these residuals are the Pearson residuals divided by `√n`, which 4C now says.

Revisit if. The SVD notation is chosen: `n` is also the number of samples in Figure 2.

## 2026-12-27 — Approve Figure 5 and stop promising a comparison of sums

Context. Figure 5 (TCGA-HNSC) went through 13 drafts and two committee reviews. The last sentence of the Figure 4 draft promised a comparison of row and column sums on biological data, which Figure 5 does not show.

Options. For the figure: keep the layout of version 13, or make the diamonds in 5A smaller. For the text: add a comparison to Figure 5, or change the ending of Figure 4.

Decision. The user approved version 13. It is now `figure/fig5/figure5.svg` (editable master) with `figure5.png` as review target. Expression sums, k = 12, 502 primary tumors; five panels: UMAPs, corners with TCGA measurements, single cells, HPV status, and reference-based deconvolution of CPTAC. The Figure 4 draft now ends: "Because of this link, we used Expression sums for the tumor data that follow; it does not show that they are the best choice for every dataset."

Evidence. `artifact/handoff/20261227-0230_committee_fig5_review2_response.md` (GPT-6.3-Astra and Gemini 4 Neon: minor changes, no wrong numbers) and `20261227-0251_astra_hpv_proliferation_review_response.md` (GPT-6.3-Astra). Limits: no k passed every criterion set beforehand, 3 of 8 starts agree with the best fit, and the gland/airway corner was not found in the half splits. Uniform sums at k = 9 on the published genes separate HPV status slightly better (AUC 0.95 against 0.90).

Revisit if. A comparison of sums on real data is added, or reviewers ask for refits without the ERBB2-amplified CPTAC tumor.

## 2026-12-27 — Name the method in Figure 5 and report the comparison of sums

Context. Two new reviewers read Figures 1–5 from the images first. Both rated the step from Figure 4 to Figure 5 a break, because Figure 5 named neither GDS nor Expression sums. Both raised as main objection that no result shows a benefit of other sums than Uniform on real tumors.

Options. For the objection: leave it open, scope Figure 5 as one example, or report the stored fits of both sums. No new fits.

Decision. The user approved all proposed changes: labels in 5A, 5B and 5E, a corrected sentence on the HPV row of 5C, captions for Figures 3 and 4, and a supplementary table that compares Expression and Uniform sums. This replaces the decision of the same day not to compare sums. The text presents Expression sums as one informative choice, not as the best one.

Evidence. `artifact/handoff/20261227-0320_committee_fig1-5_story_response.md`; `artifact/20261224_fig5_tcga_hnsc/47_sums_comparison.R` with `sums_*.csv` (stored fits on 13,934 common genes, k = 12). Uniform follows 6 of 15 tumor measurements more closely, Expression 1; HPV in single cells is clearer with Expression (AUC 0.96 against 0.78, 6 HPV+ patients); only Expression resolves a reproducible mucosal corner, only Uniform an NR5A1 corner tied to NSD1 mutations and hypomethylation.

Review. gpt-6.3-astra and gemini-4-neon, same day (`artifact/handoff/20261227-0345_committee_fig1-5_story_round2_response.md`): story works, minor changes, no error in the comparison. The text now also names the corner found only with Uniform sums; the omitted CPTAC test of NSD1 mutations was added (AUC 0.64 Expression, 0.72 Uniform).

The user then approved a sentence in the Figure 5 text that the failure of Uniform scaling in the simulations was not apparent in these tumors, and a caption for Figure 1 under 300 words; the titles in Figure 3A and 3B wait in `todo.md`.

Revisit if. Reviewers ask why the main figure does not use Uniform sums, or the intervals change with refits.

## 2026-12-27 — Keep the current figure order after four editor rounds

Context. The user asked for a trial in which a fresh agent judges the figures as a journal editor, the Lead changes order and story on copies, and a fresh agent of another provider judges the result. Four rounds were run, with the DREAM mock (Figure 4A) included. No new fits; no change to the real figures.

Options. Numbers are the current figure names; 4 is correspondence analysis.

| Round | Editor | Order judged | Order proposed |
|---|---|---|---|
| 1 | Claude Opus 5.6 | 1, 2, 4, 3, 4A, 5 | 1, 2, 3, 4A, 4, 5 |
| 2 | GPT-6.3-Astra | 1, 2, 3, 4A, 4, 5 | 1, 2, 3, 4A, 5; 4 to the supplement |
| 3 | Claude Opus 5.6 (another agent) | 1, 2, 3, 4A, 5, 4 | 1, 2, 4, 3, 4A, 5 |
| 4 | Gemini 4 Neon | 1, 2, 4, 3, 4A, 5 | 1, 2, 3, 4A, 5; 4 to the supplement |

The Lead recommended the order of rounds 2 and 4.

Decision. The user keeps the baseline order for now: Figures 1, 2, 3, 4 (correspondence analysis), 5. Figure 4A stays a candidate outside this order. None of the changes made on the copies is adopted, including Homoskedastic and QVF in the main simulation figure, so the decisions of 2026-12-21 and 2026-12-23 stand.

Evidence. `artifact/20261227_editor_round1.md` to `artifact/20261227_editor_round4.md` (the last compares all rounds); briefs in `artifact/handoff/20261227-0530…0547_*_editor-round*.md`; copies in `out/20261227_editor_rounds/` (not tracked by Git; `baseline/` holds the six figures at the start). In every main-text place tested, at least one step next to Figure 4 was rated "weak" or "breaks"; no editor accepted it as the ending. The recurring objection: after gene filtering, the benefit of sums other than Uniform is unclear. Limits: these are opinions of language models, one per round, on versions that also differed in content. The baseline order itself was not judged in these rounds, and neither was the last version (`final4/`).

Revisit if. The user decides whether Figure 4A enters the main text, or a co-author or reviewer finds that correspondence analysis interrupts the story.

## 2026-12-27 — Use coordinate descent in all main figures

Context. Figure 4E was fitted with the positivity solver, described in `figure/fig4/extract_data.R` and in the entry of 2026-12-23 as the solver of the simulations. That was wrong: all 2,100 stored fits in `/data/k3_simulation_balanced-population.rds` and `/data/k3_simulation_balanced-population_homo_QVF.rds` (Figures 1, 3 and 2S) used `coordinate_descent`, and so did Figure 5 (`artifact/20261224_fig5_tcga_hnsc/hnsc_functions.R`).

Options. Keep the positivity solver in Figure 4, or use coordinate descent everywhere.

Decision. The user asked for coordinate descent in Figure 4 and no positivity solver in any main figure. Figure 4E was the only place to change. The Lead raised the update limit from 10,000 to 100,000 for this figure, because no start reaches the stopping rule at the default.

Evidence. GeneralDualSimplex 0.49.0, `69f2b577787720e0595f7cd17d2318c22e84a67e`; `figure/fig4/figure4_components.Rmd`. Seed 1 stops after 35,570 updates; 49 of 50 starts give the same corners in both maps (within 0.001); the other has a loss of 1.90 against 0.0056. Corners move by at most 0.04 (tasks) and 0.14 (performers) from the former ones, and keep their order and meaning. New: Wife and Husband lie slightly outside the performer triangle, and the link `Omega M X = Sigma` holds only approximately (largest error 0.056). The simulations keep the default limit: none of the 2,100 fits reached the stopping rule. Reviewed by gpt-6.3-astra, which found the refit correct; its corrections (a rounded share, the scope of the start check) are applied (`artifact/handoff/20261227-1847_astra_fig4_coordinate-descent_review_response.md`).

Revisit if. Figure 4A enters the main text: its Panel D uses stored positivity fits (`artifact/20261225_fig5_dream/fun.R`) and would need new ones.

## 2026-12-27 — Show the scaling of CA maps in a supplementary figure

Context. The user noticed that Holidays and Jointly lie apart in the symmetric map of correspondence analysis (CA), although GDS places both at corner 3, and asked whether this shows that overlaid principal coordinates mismatch related components.

Options. (1) Overlay the two maps in Figure 4D. (2) A supplementary figure with both asymmetric maps and the symmetric map.

Decision. The user chose option 2, because the comparison is too complicated for a main figure. Message: positions in CA depend on the scaling, while GDS finds shared components that link both sets. The draft is `figure/fig4S/figure4S.png` (review target) and `figure/fig4S/figure4S.svg` (editable master). It is called Supplementary Figure X4 until all supplementary figures are decided, and the Figure 4 text refers to it. In Figure 4A the user also chose "1,744 counts" instead of "responses", because what one count means has not been checked in the original publication.

Evidence. `figure/fig4S/figure4S_components.Rmd`: the task nearest to Wife is Laundry, Dinner or Main meal, depending on the map; the corner weights of the single GDS fit are the same in all maps, as the algebra requires. The wording "CA mismatches components" was dropped, because the asymmetric map with performers in standard coordinates places Holidays next to Jointly (`artifact/handoff/20261227-1847_astra_fig4_coordinate-descent_review_response.md`).

Revisit if. Readers take the figure as a claim that CA is wrong.

## 2026-12-28 — Show the Sinkhorn–Knopp steps in Figure 2B and use descriptive titles for 2A and 2B

Context. The user's supervisor suggested explaining the Sinkhorn–Knopp procedure in Figure 2, where it was only an arrow label in 2A.

Options. (1) A new panel between A and B. (2) A line of formulas at the top of 2B, as in Kleverov et al. For the titles: a claim that gives the reason for leaving uniform marginals, or a description.

Decision. The user chose option 2: `V → D_a^(1) V → D_a^(1) V D_b^(1) → … → Ṽ = D_a V D_b`. This brings `D_a` and `D_b`, removed on 2026-12-23, back into the artwork. Titles (user's wording): 2A "From uniform scaling to any feasible marginals"; 2B "Prescribed marginal scaling & finding projection bases". The user also asked for "marginals" instead of "sums" in the artwork, only `Ṽ` in the "Scale data" box of 2E, and no panel references in 2E. The reason for leaving uniform marginals stays in the grey note under Uniform. The review target remains `figure/fig2/figure2.png` and the editable master `figure/fig2/figure2.svg`.

Evidence. gpt-6.3-astra found the steps mathematically correct for feasible positive marginals of equal total and consistent with the update order in `../general_dual_simplex/R/dso-scaling.R` (0.49.0, `69f2b577787720e0595f7cd17d2318c22e84a67e`); its point on convergence is applied in the artwork. Gemini 4 Neon checked the final figure, caption and text; its four wording corrections are applied (both reviews: `artifact/handoff/20261228_fig2_sinkhorn_reviews.md`). Titles: `artifact/handoff/20261228-0512_committee_fig2A_title_response.md` and `artifact/handoff/20261228-0530_committee_fig2AB_titles_response.md` (GPT-6.3-Astra and Gemini 4 Neon). The committees did not see the final 2B title. They preferred a descriptive title for 2D as well; it is unchanged.

Revisit if. A reader takes the steps as the way every scaling is computed, or cannot say why uniform marginals are not always used.

## 2026-12-28 — Use marginals, standardized Pearson residuals and row notation in Figure 4

Context. Figure 4 still said "sums" and "masses" where Figure 2 now says "marginals". It used two names for the residuals of correspondence analysis (CA), and the singular vector `r_i` in 4C looked like an entry of the row marginals `r`.

Options. For the notation: new letters for the singular vectors, or rows of `S` and `R`. For the residuals: "Pearson residuals", "standardized Pearson residuals", or "scaled Pearson residuals" (preferred by the Lead and gpt-6.3-astra, because R's `chisq.test()$stdres` uses "standardized" for another quantity).

Decision. The user chose the rows `S_{i·}` and `R_{i·}`, so 4C reads `Z = SᵀΣR = √r √cᵀ + Σ_{i=2}^{k} σ_i S_{i·}ᵀ R_{i·}`, and "standardized Pearson residual" = Pearson residual / `√n`, defined in the grey note of 4B. "Standardized" follows Greenacre's textbook, which the user will cite; according to the user the book never says "Pearson residuals", so the combined term is presented as ours. "Marginals" replaces "sums" (4A keeps one sentence that links them to the masses of CA). Titles: 4B "CA analyzes standardized Pearson residuals", 4C "Marginal-weighted Z separates independence from association". The user also asked for a larger equation (10 pt, above the 7 pt maximum of the artwork guide), a black independence term, and shared row names between the matrices of 4B. The review target remains `figure/fig4/figure4.png` and the editable master `figure/fig4/figure4.svg`.

Evidence. Recalculated from `figure/fig4/data/counts.csv`: with all four components the equation reproduces `Z`, and the sum equals the Pearson residuals / `√n` (differences below 1e-15). gpt-6.3-astra found no mathematical errors in the figure and caption (two reviews on 2026-12-28; not saved as handoff files). The Results text and the `README.md` notation were checked by the Lead only. Committed in `18ccaf5550638321baaff3506dc6993ed25c28f0`.

Revisit if. A reviewer confuses the residuals with R's `stdres`, or the journal rejects the size of the equation.

## 2026-12-28 — Fit Figure 5 to tumors and normal tissues with a 99% distance filter

Context. Figure 5 used 502 TCGA-HNSC tumors and a 99.9% distance filter (k = 12). The user compared further fits: stricter filters, tumors with and without the 44 normal tissues, and k = 9–14, 16 and 18, all with steps of 0.001 and 8 random starts.

Options. (1) Keep the former fit. (2) Tumors only, 99% filter. (3) Tumors and normal tissues, 99% filter.

Decision. The user chose option 3 at k = 12. Only Immune, Fibroblast, Muscle, HPV-associated, NRF2 and Technical keep names; the other six corners are C1–C6 without gaps. The user also asked for technical metadata in 5B, so that readers see why a corner is called Technical: RIN and read depth (correlations) and plate (adjusted R², because plates have no order). All panels were rebuilt. The review target remains `figure/fig5/figure5.png` and the editable master `figure/fig5/figure5.svg`; the former master had no hand edits.

Evidence. GeneralDualSimplex 0.49.0, `69f2b577787720e0595f7cd17d2318c22e84a67e`; fit `out/20261228_TCGA-HNSC_tumor-normal_q99_small-steps/fits/`; tables from `figure/fig5/source/tables_tumor_normal.R`. At k = 12, 7 of 8 starts match every corner of the start with the lowest loss (Spearman ρ > 0.95) (tumors only: 2 of 8 at k = 12, 8 of 8 at k = 11). Technical corner: RIN ρ = −0.44, read depth ρ = −0.31, plate R² = 0.28 (other corners at most 0.06). Weaker than before: the HPV AUC of the single-cell samples is 0.86 (was 0.93), and SOX2 amplification misses the limit of 0.3 for Panels B and F (NRF2 corner: 0.28 in TCGA, 0.32 in CPTAC). The user kept it as a borderline case; the caption says so. It was added after the first review. No split tests were run for this fit. Later on 2026-12-28 the user split Panel C: the heatmap stays (C), malignant cells get their own panel (D: HPV status and all corners highest in malignant cells except Technical), all t-SNE maps move to Supplementary Figure X5 (`figure/fig5S/figure5S.png`, master `figure5S.svg`), and the former D and E are now E and F. gpt-6.3-astra found no error in corner mapping or numbers from code and stored results (nothing was recomputed); its corrections are applied, except an offset for the overlapping C6 symbols in 5F (`artifact/handoff/20261228-1431_astra_fig5_tumor-normal_review_response.md`). Its second review, of the SOX2 column and the split, found no error in numbers or corner mapping either; its corrections are applied (`artifact/handoff/20261228-1502_astra_fig5_split_review_response.md`).

Later the same day the Results draft was rewritten for this fit and Supplementary Figure X built (`figure/fig5S2/`; it also replaces the planned Figure Y). The text makes no claim on split halves. Third review by gpt-6.3-astra: numbers correct; its changes to wording and captions are applied, except one (`artifact/handoff/20261228-1513_astra_fig5_results_review_response.md`).

Revisit if. The Results text needs a claim that this fit does not support, or a reviewer asks for the stability of the corners.

## 2026-12-28 — Reduce Figure 4 to four panels and give the CA coordinates in Panel C

Context. The map without corners (4D) nearly repeated the map with corners (4E), and only its subtitle said that CA and GDS share coordinates. The user wanted readers to see that coordinates 2 to `k` of GDS are the principal coordinates of CA.

Options. (1) Replace 4D with the equations and a table of GDS and CA coordinates side by side; drawn as a mock, and rejected by the user because it repeats 4C. (2) Drop 4D, add the coordinates to 4C and name both methods on the map axes. (3) A new message for 4D: a 3D sketch of the constant coordinate, or a comparison with Uniform marginals, where the match fails.

Decision. The user chose option 2 after seeing the mock. 4C now lists the coordinates of tasks and performers: 1 for the independent part, `σ_i D_r^{-1/2} S_i·ᵀ` and `σ_i D_c^{-1/2} R_i·ᵀ` for the association. The map with corners becomes 4D, "GDS finds the corners of the CA map", with axes such as "GDS coordinate 2 = CA axis 1" and all tasks labelled. The figure is 180 × 174 mm, so the caption has to stay under 300 words. The review target remains `figure/fig4/figure4.png` and the editable master `figure/fig4/figure4.svg`. This replaces the five panels of 2026-12-25; data and fitted corners are unchanged.

Evidence. Coordinates recalculated from `figure/fig4/data/counts.csv` with the two formulas match the stored GDS and CA coordinates within 5e-15, ignoring signs. It is an identity under Expression marginals, not a test. gpt-6.3-astra found no mathematical or plotting errors (`artifact/handoff/20261228-1745_astra_fig4_four-panel_review_response.md`). The CA formula has not been compared with Greenacre's textbook.

Revisit if. Readers find 4C too dense, or take the sum to `k` in 4C as exact for `k = 3`.

## 2026-12-29 — Use general wording, Ω D X and a named theorem in Figure 2

Context. The user discussed Figure 2 with their supervisor, who wanted the gray notes in 2A to have a physical meaning and found "Expression" confusing as the name of a scaling. The framework is not limited to expression data.

Options. Name of the scaling that keeps the marginals of `V`: Empirical, Observed (clashes with `V_obs`), Original (clashes with "Original DualSimplex" in 2D) or Data-derived (also true of Landa). Theorem in 2C: "General", "Marginal" or "Marginal-Weighted Dual Simplex Theorem". Example of a free choice in 2A: variance, or informative features and reliable samples.

Decision. (User) The changes to `figure/fig2/figure2.svg` are:

- 2A: `V = WH` above the matrix and "m rows, n columns" below it; "Empirical marginals" and "Any feasible choice tailored to goal"; notes "Row sums = 1/m; column sums = 1/n", "Row sums ∝ feature mean; column sums ∝ sample total" and "E.g. row (column) sums ∝ feature (sample) variance", with bars computed from the drawn matrix; "high mean" and "low mean" beside it.
- 2B: no panel title, and the label B sits left of the diagram to give it more height; the first box is "Prescribed marginal Sinkhorn–Knopp scaling".
- 2C and 2D: `Ω D X = Σ` replaces `Ω M X = Σ`, without the line that explained `M`; the box in 2C is "Marginal-Weighted Dual Simplex Theorem", in line with "Marginal-weighted SVD" in 2E.
- Marginal matrices in the artwork are `diag(r)`, `diag(c)`, `diag(√r)` and `diag(√c)`; `D_a` and `D_b` stay, and the text keeps `D_r` and `D_c`. `README.md` and `text/result/figure2.md` now write `D` for the component totals.
- Figure PDFs are exported only on request (`AGENTS.md`).

These replace the 2B title and the notes in 2A of 2026-12-28. The review target remains `figure/fig2/figure2.png` and the editable master `figure/fig2/figure2.svg`.

Evidence. GPT-6.3-Astra found every rewritten formula equal to the old one (`artifact/handoff/20261229-0440_fig2_supervisor_changes_review.md`). GPT-6.3-Astra and Gemini 4 Neon found the notes, variance bars and `D` notation correct (`artifact/handoff/20261229-1700_committee_fig2_wording_and_variance_bars_response.md`). In the drawn matrix the variance bars resemble the empirical ones; this is not a general property.

Later the same day the user extended "Empirical" to Figures 2S, 3, 4, 4A and 5, all captions, the text and Methods. "Expression bin" and other uses that mean gene expression stay, and saved data keep the old label, which `figure/fig3/render_plots.R` converts.

The user also chose "marginals" instead of "sums" everywhere except for literal sums, "Marginal-weighted matrix (Z)" and `σᵢ` in Figure 2S as in Figure 3, and `diag(√r)⁻¹` in the artwork of Figure 4C as in Figure 2. The conventions for new work are in `AGENTS.md`, "Terms and notation". GPT-6.3-Astra checked the renames, Figure 2S and the formulas in 4C without finding an error in them (`artifact/handoff/20261229-1900_fig2S-4_marginals_review.md`).

Open (`todo.md`): the user will rename the package option `"expression"` before submission; write the theorem and its proof with the text. The user expects the main statement to be similar to the Dual Simplex Theorem of Kleverov et al.

Revisit if. Readers confuse `D` with `D_a`, `D_b` or `D_r`, take the variance example for a recommendation, or cannot say why uniform marginals are not always used.

## 2026-12-29 — Expand Figure 4 to six panels: Empirical scaling as division by the total, and overlaid CA maps

Context. The user wanted Figure 4 to show that Empirical marginals only need division by the total, which is a special case of prescribed marginal Sinkhorn–Knopp scaling, and that tasks and performers that belong together, such as Holidays and Jointly, lie apart when both sets are drawn in principal coordinates.

Options. (1) Place the scaling strip first, as 4A, or as 4B, or after the explanation of CA, as 4C. (2) Keep the overlaid map in Supplementary Figure X4 (decided 2026-12-27) or move it to the main figure. (3) In the overlaid map, mark the two pairs with lines, with dashed ellipses and a note, or not at all.

Decision. (User, after mocks.) Six panels:

- A and B explain CA. A introduces the correspondence matrix `V / N`, calls its row and column sums "masses" and gives the sums of counts, as in "34% (600)". This is an exception to "marginals", for 4A and 4B only (`AGENTS.md`).
- C connects the masses to Empirical marginals and shows the single round of scaling, `V → V / N → Ṽ = V / N`.
- D is the equation panel without the coordinate formulas, which are now in `figure/fig4/README.md`.
- E is the overlaid map; a dashed ellipse marks Holidays and Jointly, without a note. This reverses the decision of 2026-12-27 to keep the overlay out of the main figure.
- F is the map with fitted corners; thin dashed lines join the two corners of each component, as visual aids.
- The axes of E and F no longer give the inertia; the caption does.
- Supplementary Figure X4 loses its panel C, which 4E repeats; it keeps the two asymmetric maps.
- The total count is `N`, because `n` is the number of columns in Figure 2.

The review target is `figure/fig4/figure4.png` and the editable master `figure/fig4/figure4.svg` (180 × 181 mm). The SVG contains the user's hand edits and cannot be regenerated by `make_figure4.py`. This replaces the four panels of 2026-12-28; data and fitted corners are unchanged.

Evidence. All plotted points, corners, counts, expected counts, residuals and percentages in the SVG match `figure/fig4/data/`. `figure/fig4/figure4_components.Rmd` confirms the single round of scaling. gpt-6.3-astra found no numerical or mathematical error in the figure (`artifact/handoff/20261229-1957_astra_fig4_six-panel_review_response.md`). It found two titles misleading, because CA does not promise that pairs lie together and has no corners of its own. The user adopted its proposals: "Associated tasks and performers can lie apart" (E) and "GDS fits paired corners to the CA maps" (F).

Later the same day the committee on Figures 1–5 proposed Driving and Repairs as the example in 4E, because Driving is slightly closer to Husband (0.42, 54% of its counts) than Repairs (0.45, 97%). The user kept Holidays and Jointly: both lie next to the corners of component 3 (0.06 and 0.01), whereas Repairs is 0.26 from corner 2 (`artifact/handoff/20261229-2012_committee_fig1-5_story_response.md`).

Revisit if. Readers take 4E as a claim that CA is wrong, read the lines in 4F as distances or a fit, or the editor finds six panels too many.

## 2027-01-01 — One rule per top-level folder, and self-contained figures

Context: `out/` had more than 60 dated folders at its top level, analysis
code and its tables were kept in `artifact/`, and public data were in
`~/data`, so the user could not find data. Figure 5 depended on scripts
and fits of the exploratory analyses.

Options: (a) re-organize `out/` only; (b) give `analysis/`, `out/` and
`artifact/` one rule each; (c) as (b), with everything from outside in
`data/` and everything generated by code in `out/`.

Decision (user): (c). `data/` holds what came from outside, `analysis/`
code, `out/` everything generated by code, `artifact/` notes and
decisions. `data/` and `out/` stay ignored as whole folders; `.gitignore`
is unchanged. `figure/` is the exception: it keeps its plotted data, and
all code that makes a figure is in `figure/`, which may read `data/` and
`out/figures/` but not `analysis/` or `artifact/`. Details:
`README.md`, "Layout"; old and new paths:
`artifact/workflow/20270101_moves.tsv`; contents of `out/`:
`out/INDEX.md`. Older notes keep their old paths.

Evidence: nothing was refitted. The 204 files copied from `~/data` had
the same SHA-256; the original folder was then replaced by a link, and
nothing else was deleted. In two copies of the repository, before
and after the change, the tables and plotted data of Figures 4A and 5 and
Supplementary Figures X and X5, and the assembled SVGs of Figures 1, 3
and 5, were byte-identical. After a review by gemini-4-neon
(`artifact/handoff/20270101-0626_neon_figure-code-extraction_review_response.md`:
no calculation changed; missing output folders fixed), Figures 4A, 4S, 5
and Supplementary Figures X and X5 were rebuilt from an empty `out/` with
only the stored fits added: same data and same SVGs. Thirteen analysis
scripts that build folder names from pieces broke in the move; they were
repaired, and every table they write equals the stored one.

Limits: `figure/fig5/source/fit_tcga.R` and `fit_cptac.R` were checked up
to the gene filter and against the stored fits, but not run from an empty
folder. Most analysis scripts and reports were checked only for valid
paths and syntax.

Revisit if: a refit with these scripts does not reproduce the stored
fits, or the figure code is to be published without `data/`.
