# Figure 2C–E committee reconciliation

Claude Opus 5.5 (Claude) and Gemini 4 Neon (Antigravity) independently reviewed the user's plan, verbatim brief, both attachments and the referenced figures. The first-round responses are in `20261219-2207_opus_fig2_CDE_response.md` and `20261219-2207_neon_fig2_CDE_response.md`. Codex GPT-6.3-Astra's preliminary review preceded the user's profile selection and is archived separately.

Both reviewers recommend projected coordinates for C and the compact workflow from perturbed data for E. The reconciliation puts the link equation once in D and anchors the corner symbols to the drawings. Both accept the two archived comparisons with a separate prescribed-target arrow in D. Neon prefers a visually distinct nonuniform prescribed example when a computed third case is in scope. Neither the final layout nor print-size legibility has been tested.

The weighted profile space is well-defined in arbitrary ambient dimensions. For the noiseless rank-`k` model its profile subspace has an orthonormal coordinate representation, so the recommendation to label the drawing in projected coordinates is independent of ambient dimension.

## Round 2 prompt

One reconciliation pass for the Figure 2C–E plan. Repo /workspace/dual_simplex_functional/general_dual_simplex_manuscript; PASEO_WORKSPACE_ID=wks_abf130d2b9ce4603. Please assess the other reviewer's two editorial arguments below. The user chose Opus and Neon, key messages only, no experiments. Keep the answer to two short decisions and any remaining dissent. No numerical calculations or new files.

**Sent to Opus.** Neon prefers a central link in C because D's archived plots leave X and Ω unlabelled and E introduces fitted corners. Neon prefers three plotted cases in D when it owns Steps 4–5, because Uniform and Expression alone show no nonuniform Sinkhorn case, while also noting the archived Random example looks very similar to Uniform.

**Sent to Neon.** Opus prefers focusing C on the common first coordinate and displaying the link once in D, where it states what holds across scaling choices. Opus prefers just Uniform and Expression plotted, plus a separate feasible-target → Sinkhorn–Knopp → scaled matrix diagram in D for Step 5. The archived Random example looks too much like Uniform to merit two more plots.

Lead reconciliation to challenge: add discreet X and Ω corner labels to the appropriate C triangles (and caption definitions), with the link equation once in D. Place a compact prescribed-sum arrow apart from the Uniform and Expression charts so D covers Step 5 explicitly without the third plotted example. Distinguish what is required for the argument from what is a display preference.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.

## Claude Opus 5.5

I accept the Lead's reconciliation on both points, with one change to each.

## Decision 1: link equation once in D, corner labels in both C and D

- **Required:** Neon has found a real gap. `Ω M X = Σ` means little if the reader cannot see what `X` and `Ω` are, and E then asks them to fit those corners. The symbols must be tied to the drawn corners, and `M` must be defined.
- **Change to the Lead's plan:** labels in C alone are not enough, because the equation sits in D.
  - Label the corners `x₁–x₃` (features) and `ω₁–ω₃` (samples) in C, and repeat them on at least the Uniform pair in D.
  - Use matching numbers on both sides. `M` is diagonal, so corner `x_j` pairs with corner `ω_j`, and the numbering shows this without extra text.
  - In the caption, define `x_j` as the rows of `X`, `ω_j` as the columns of `Ω`, and `M` as the diagonal matrix of component masses. Add that corner positions generally change with scaling.
- **Display preference:** where the equation goes. I prefer D because C's one message is the shared first coordinate, while the link is D's message across scalings. A central equation in C would be correct, but it would compete with that message.

## Decision 2: two plotted cases plus a separate prescribed-sum arrow

- **Required:** D must say that the link holds for every positive scaling (noiseless), and that feasible target sums `(r, c)` can be reached by Sinkhorn–Knopp. The arrow must not point to or span Expression, which needs no Sinkhorn.
- **Not required:** a plotted nonuniform Sinkhorn case. Neon is right that the two plots do not show one. But Step 4 rests on the algebra, and Step 5 rests on the cited scaling theorem. A third example would prove neither, and the archived Random plots look almost the same as Uniform.
- **Change to the Lead's plan:** end the arrow at the general result, not at `Ṽ` alone: "Any feasible `(r, c)` → Sinkhorn–Knopp → `Ṽ` → same link". Otherwise Step 5 reads as a detached method note.
- **Display preference:** a third plot would be worthwhile if its target sums were structured and visibly changed the triangles. That needs new computation, so it is outside this round.

## Remaining dissent

None on the mathematics. One editorial difference may remain: if Neon still wants a plotted nonuniform Sinkhorn case, the user should choose between the generality arrow now and a structured third case later. I would not restore the Random plots as they are.

## Evidence

I opened no images in this pass. I relied on the six I opened in the first review: both user attachments, `figure2-cone-draft.png`, `fig4_weighted.png`, `figure2_A_simple.png` and `figure2_B_simple.png`. I have not seen Neon's full response, only your summary of it. Label legibility at final print size remains untested. I changed no files and ran no calculations.

## Gemini 4 Neon

### Verdict (Result First)

**Accept both Lead reconciliations** as workable under `"key messages only"` and `"no experiments"`, with **one required framing condition on Decision 2** and **one minor remaining dissent** for the user to weigh.

---

### Decision 1: Keep C Focused on Step 3.5; Anchor `X`/`Ω` in C and Show the Link Once in D

**Decision:** **Concede and accept the Lead's reconciliation.** Placing discreet corner labels (`x₁–x₃` / `X` on the feature triangle; `ω₁–ω₃` / `Ω` on the sample triangle, defined in the caption) in C and showing `Ω M X = Φ Ṽ Ψᵀ = Σ` (or `Ω M X = Σ`, no `_k`) once in D resolves my Round 1 logical objection that `Ω` and `X` would otherwise appear visually unanchored in D and E.

- **Required for the argument:** Draw C in 3D projected coordinates (`V_ss Ψᵀ`, `Φ V_fs`, not raw ambient space or stretched `fig4_weighted` space); anchor `X` and `Ω` to their simplex corners in C; display the link equation once visibly in Figure 2; drop ambient back-transform equations (`W̃ = D_r Φᵀ Ω`, `H̃ = X Ψ D_c`) from artwork; state in D/caption that the *form* `Ω M X = Σ` persists while `Ω, X, M, Σ` and simplex shapes change.
- **Display preference:** Putting that single link equation in D (keeping C visually clean for Step 3.5) versus between the two cones in C is an editorial layout choice. No remaining dissent once `X` and `Ω` are anchored in C.

---

### Decision 2: Plot `Uniform` + `Expression` Only, with a Separate Step-5 Sinkhorn Strip in D

**Decision:** **Accept under the `"no experiments"` constraint**, because the archived `Random` (`Uniform(0.1, 1.1)`) plots in [figure2-cone-draft.png](file:///workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/backup_20261218/figure2-cone-draft.png) (`figure/fig2/backup_20261218/figure2-cone-draft.png`) look too close to `Uniform` to justify shrinking 4 plots into 6, and keeping `Uniform` + `Expression` preserves direct continuity with [figure2_A_simple.png](file:///workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/figure2_A_simple.png) (`figure/fig2/figure2_A_simple.png`).

- **Required for the argument:** Visually and verbally decouple `Expression` from Sinkhorn–Knopp — the separate Step-5 strip (`V + feasible target sums (r, c) → Sinkhorn–Knopp → Ṽ = D_a V D_b`) must read as the route for *prescribed* feasible sums (`Uniform` or any other feasible `(r, c)`), while `Expression` uses observed sums directly (`Ṽ = V/T`, no Sinkhorn). Keep `"feasible"`, `"sums"` terminology, no CA, no `_k`, shared within-space axis scales with `T = 1` in the caption, and wording that distinguishes two examples from a proof.
- **Display preference:** 2 larger plotted pairs + a separate compact Step-5 diagram versus 3 smaller plotted pairs.

---

### Remaining Dissent (For User Awareness)

- **Residual two-option impression in D (non-blocking):** Plotting only `Uniform` and `Expression` leaves **no plotted example of a nonuniform prescribed Sinkhorn scaling**. Even with a separate Step-5 arrow, readers skimming only the scatter plots may misread GDS as a binary `Uniform` vs. `Expression` switch rather than a continuous family over arbitrary feasible `(r, c)`. Explicitly naming `"prescribed feasible (r, c), e.g., Uniform or custom"` on the Step-5 strip mitigates this under `"no experiments"`; if D is ever regenerated later, adding one visibly distinct nonuniform prescribed target would close that gap visually.

---

### Visual Materials Opened & Unavailable Evidence

**Directly opened in this review (high resolution, Round 1; no new files opened in Round 2):**

- [figure2_A_simple.png](file:///workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/figure2_A_simple.png) (`figure/fig2/figure2_A_simple.png`)
- [figure2_B_simple.png](file:///workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/figure2_B_simple.png) (`figure/fig2/figure2_B_simple.png`)
- [fig4_weighted.png](file:///workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/extra/rnaseq_gene_view/fig4_weighted.png) (`figure/extra/rnaseq_gene_view/fig4_weighted.png`)
- [figure2-cone-draft.png](file:///workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/backup_20261218/figure2-cone-draft.png) (`figure/fig2/backup_20261218/figure2-cone-draft.png`)
- [39914a3e…fcc98.png](file:///home/paseo/.paseo/paseo-attachments/39914a3eb491270adc3cb2b178081c9c7090deae2704efdf811e8202020fcc98.png) (`/home/paseo/.paseo/paseo-attachments/39914a3eb491270adc3cb2b178081c9c7090deae2704efdf811e8202020fcc98.png`)
- [b7d8b0ec…7ebd.png](file:///home/paseo/.paseo/paseo-attachments/b7d8b0ec9efc44980c3a84545f3f5730bf4b8656ad7e8ba747608c3d6c8e7ebd.png) (`/home/paseo/.paseo/paseo-attachments/b7d8b0ec9efc44980c3a84545f3f5730bf4b8656ad7e8ba747608c3d6c8e7ebd.png`)

**Unavailable / not opened:** Live `/data/k3_simulation_balanced-population.rds` (no experiments run; on-disk checksum mismatch vs. archived Panel D provenance noted in Round 1), prior superseded drafts (`figure2_AB_proposed.png`, `figure2_AB_draft.png`, `out/20261219_fig2_hand_drawing/drawing.png`), `figure1.png`, and Opus's full Round 1 text (reviewed from the Lead's summary above).
