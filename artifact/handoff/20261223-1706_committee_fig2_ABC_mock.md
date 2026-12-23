# Committee: do the redesigned Panels 2A–2C work as one story, and is the mathematics right?

You are a critical reviewer for a computational biology methods journal. You skim figures before reading any text.

Images are in `out/20261223_fig2ABC_mock/` (repository `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`). For Steps 1 and 2 open only the files named, in the order given, and no README, manuscript text, decision log or other handoff note. This overrides the usual instruction to read `README.md` first. Declare any prior knowledge of the project.

## Step 1. Cold read

Open `figure1.png`, then `ABC_v1.png` (mock-up of the top of Figure 2 at print layout, 180 mm wide). There is no caption yet. Write these answers before going on.

1. State the message of each of Panels A, B and C in one sentence, with your confidence (high, medium or low).
2. What does Panel B take from A, and what does it hand to C? Name the marks or symbols that carry each link, and any link you had to supply yourself.
3. List every symbol that is used but not defined in the artwork. For each: does it block understanding, or can the caption carry it?

## Step 2. Whole figure

Open `figure2_ABC_v1.png`. Panels D and E are the old versions and will be revised later.

4. Do the A–C terms, colours and left/right order agree with D and E? List each mismatch.
5. Is anything crowded, too small or visually misleading at 180 mm width?

## Step 3. Mathematics

Now you may read `text/method/method.md` (Prescribed marginal scaling, Subspace estimation), `text/result/figure2.md` and `README.md` (notation). Derive the results yourself; do not take the statements below on trust.

6. Check every formula in A–C, including `V / Σ_ij V_ij`, `Z`, `Ψ`, `Φ`, `V_ss`, `V_fs`, `Ω M X = Φ Ṽ Ψᵀ = Σ`, `W̃ = D_r Φᵀ Ω`, `H̃ = X Ψ D_c` and `1/√T`.
7. The authors make these claims. Say for each whether it is correct:
   - (a) `SᵀΣR` is the ordinary SVD of `Z`, so B's heading is "SVD of marginal-weighted data (Z)". The name "marginal-weighted SVD" belongs to the decomposition in `Φ` and `Ψ`: `Ṽ = D_r Φᵀ Σ Ψ D_c`, with `Φ D_r Φᵀ = Ψ D_c Ψᵀ = I`. Panel E keeps "Marginal-weighted SVD". Is "marginal-weighted data" a fair name for `Z`, although its formula divides by the square roots of the sums?
   - (b) `ψ₁` and `φ₁` are perpendicular to the simplex planes for any positive sums. The angle mark in C is therefore drawn against a short line in the plane, not against `ψ₂`.
   - (c) With unequal sums, `ψ₂` and `ψ₃` generally leave the plane. C draws them in the plane, and the caption would say that C is drawn for uniform sums. Is a caption note enough, given B's title "for any choice of sums"?
   - (d) B's title is true. Does it need "feasible", as in A?

## Step 4. Decision

8. Verdict on each of A, B and C: ready, minor change or major change.
9. At most five changes, ranked, each with exact wording or marks. Mark each as "must fix" (wrong or misleading) or "optional". Say what each costs in space or added notation.
10. C is the only one of the four upper panels (A–D) without a sentence title. Should it have one? If so, give the wording.
11. The strongest argument against using this version.

Constraints: the authors want few symbols, chose A's wording deliberately, and moved the definitions of `V_ss` and `V_fs` from B to C. Challenge these choices if they fail, but say why. Text must be 5–7 pt. The caption must stay under 300 words.

Be critical, and do not invent problems to fill the list. Keep the answer under 800 words.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
