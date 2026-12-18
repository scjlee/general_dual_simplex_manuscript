# Fresh Committee Review Request: Polished Option A2 Layout Blueprint & Figure 1 → Figure 2 Bridge Text Edits

- **Date:** 2026-12-18 21:51 (local)
- **Recipients:** Fresh Committee — `Advisor - Opus 5.5` (Claude Opus 5.5, high) and `Advisor - Astra 6.3` (Codex GPT-6.3-Astra, high)
- **Role:** Reviewer (read-only committee; at most 2 rounds per `AGENTS.md`: Round 1 independent review, Round 2 single reconciliation if material disagreements arise, preserving minority dissent if unresolved)
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (HEAD `edd2468`)
- **Workspace ID:** `wks_abf130d2b9ce4603`
- **Figure 2 versions (explicit status per house rule 2026-12-18):**
  - Active review target: `figure/fig2/figure2-cone-draft.svg` / `.png` (`3621cae`, 5-panel cone-to-simplex draft)
  - Earlier promoted editable master on disk: `figure/fig2/figure2.svg` / `.png` (`434e4b6`, 4-panel master)
  - Candidate redesign blueprint under review here: `artifact/20261218_figure2_option_a2_layout.md` (polished 4-panel Option A2 layout)

---

## 1. Context & User's Higher-Level Framing

The user selected **Option A2** (4-panel, no 3D cones in main Figure 2) as the preferred direction, updated `text/result/figure1.md` (now 71 lines) and started `text/method/method.md`, and shared three undecided candidates for reserved **Figure 3**:

1. **Candidate 1:** Connection to correspondence analysis (CA) — linking Expression marginals to CA and possibly applying Generalized DualSimplex (GDS) to classical categorical CA data.
2. **Candidate 2:** Applying GDS to real biological data (e.g., TCGA head-and-neck cancer, HNSC).
3. **Candidate 3:** Current `figure/fig4/figure4.png` — controlled rank-3 simulation verification comparing Uniform, Expression, and Landa across the four noise models (variance shares, scree / $\sigma_4 / \sigma_3$, projection RMSE, deconvolution RMSE).

The Lead (Antigravity / Gemini 4 Neon) then proposed (A) surgical bridge edits to updated `text/result/figure1.md`, (B) a strategic evaluation of the 3 Figure 3 candidates, and (C) a polished 4-panel **Option A2** layout blueprint (`artifact/20261218_figure2_option_a2_layout.md`). The user asked for a **fresh committee** to critically review both the figure layout proposal and the text edit proposal (no experiments).

---

## 2. Lead's Proposals to Audit Critically

### Proposal A — Surgical Edits to Updated `text/result/figure1.md`

1. **Line 3 (Section heading):** Change `## Sinkhorn scaling upweights noise-dominated low-expression features` to `## Uniform Sinkhorn scaling upweights noise-dominated low-expression features` (and use *"Uniform Sinkhorn scaling"* / *"uniform scaling"* in lines 37–40, 46, 48, 66–67 to prevent clashing with general Sinkhorn–Knopp scaling in Figure 2).
2. **Lines 5–7 (Plant the "why uniform?" proportionality premise):** Replace lines 5–7 with:
   > DualSimplex #ref:Kleverov& scales a non-negative data matrix $V$ to uniform row and column sums using Sinkhorn scaling. Under uniform totals, the row- and column-normalized views of the scaled matrix are proportional, allowing a single singular value decomposition (SVD) to provide coordinates for both feature and sample simplex planes. DualSimplex then fits linked simplex vertices in those planes to recover component expression profiles $\widehat{W}$ and sample mixing proportions $\widehat{H}$ (Fig. 1A).
3. **Line 46 (Noisy SVD phrasing):** Replace *"indicating increased signal–noise separation"* with *"indicating sharper separation between the third and fourth singular values"*.
4. **Line 50 & Line 59 (Consistency catches):** Flag that line 50 dropped the mention of 4 excluded Normal runs with an all-zero clipped feature (still in `figure/fig1/caption.md:38–39`, and relevant to GDS positive-totals / removing empty rows in `text/method/method.md:56`), and line 59 cites `Supplementary Fig. 2` (must stay synchronized with Figure 3 / `figure/fig2S` numbering).
5. **Line 71 (Closing bridge — designed to be Figure-3-agnostic across all 3 candidates):** Replace *"Together, these findings motivate testing whether prescribing alternative row and column sum targets improves recovery in broader noise conditions."* with:
   > Together, these findings point to uniform row and column totals as a key source of noise sensitivity. However, departing from uniform totals breaks the proportionality between row- and column-normalized matrices used in DualSimplex's original derivation, prompting us to ask whether linked dual-simplex geometry and single-SVD plane estimation persist under general positive scalings (Fig. 2).

### Proposal B — Polished Option A2 4-Panel Layout Blueprint (`artifact/20261218_figure2_option_a2_layout.md`)

Please read `artifact/20261218_figure2_option_a2_layout.md` in full. Key design choices to scrutinize:

1. **Panel A (2 conceptual rows, 3 aligned vertical lanes feeding straight into Panel B):**
   - Top row: Parent factorization `V* = W x H --D_a, D_b > 0--> V~ = D_a V* D_b = W~ M H~ (sum = 1)` (compact Fig. 1A-style tiles) + two contrasting miniature `V~` matrices with marginal bar strips: **Uniform totals (Fig. 1)** (`r_i = 1/m, c_j = 1/n`, `V_ss = (m/n) V_fs`) vs. **Expression totals (V*/T)** (`r = V*1/T, c = V*^T1/T`, unequal totals, not proportional).
   - Bottom row (aligned vertically with Panel B):
     - Left (Orange lane): `V_ss = D_r^-1 V~ = B_ss H~` (rows sum 1) + one convex-combination tile strip (`[orange row i] = b1[h~1] + b2[h~2] + b3[h~3]`, blue tags on `h~1..h~3`, labeled *"illustrative scaled shares; shown for Expression totals"*).
     - Center bridge: shared identity `D_r V_ss = V~ = V_fs D_c` (holds for both cases) feeding straight down into `Z_ij = sqrt((V_ss)_ij (V_fs)_ij)`.
     - Right (Blue lane): `V_fs = V~ D_c^-1 = W~ B_fs` (cols sum 1) + one convex-combination tile strip (`[blue col j] = b1[w~1] + b2[w~2] + b3[w~3]`, orange tags on `w~1..w~3`).
2. **Panel B (Paired simplex planes & linked corners):**
   - Center top: `Z = D_r^-1/2 V~ D_c^-1/2 = S^T Sigma R (CA SVD, sigma_1 = 1)`, `Phi = S_{1..k} D_r^-1/2`, `Psi = R_{1..k} D_c^-1/2`, `leading pair => first coord = 1`.
   - Left/Right: equal-sized Orange Feature plane (`V_ss Psi^T`, axes 2..k) and Blue Sample plane (`Phi V_fs`, axes 2..k); solid data dots (+ ringed point from A *only if* A's strips are excerpts from B's actual synthetic factorization), open dashed unknown corners (`X` from `H~ -> H^`; `Omega` from `W~ -> W^`).
   - Center bottom: `Omega M X = Sigma_k` with undirected coupling connectors and `"Given either simplex, the link determines the other"`.
   - Explicit `V_ss` / `V_fs` key; decluttering rule: drop tiny grey `1` matrix insets (`X`, `Omega`) first if space tightens at 180 mm.
3. **Panel C (Noiseless verification — Uniform vs. Expression, 4 full-width scatterplots):**
   - Header: `SVD entry multiplier: Z_ij = a_i b_j V_ij / sqrt(r_i c_j)`.
   - Subtitles: Uniform (`Z = sqrt(mn) V~; a_i ~ 1/(V b)_i`) vs. Expression (`Z_ij = V_ij / sqrt(u_i v_j)`).
   - Solid markers for known simulated pure corners (distinct from Panel B's open dashed unknown corners); independent axes per scaling; bracket *"Two examples; the link holds for every positive scaling"*; Random marginals moved to Supplement; no extra weight-vs-rank strip until Figure 3 is decided.
4. **Panel D (Generalized DualSimplex workflow, mirroring Fig. 1A):**
   - `[V (observed, positive totals)]` + `[Scaling choice: direct (D_a, D_b) with a^T V b = 1 OR feasible (r, c) via Sinkhorn-Knopp]` -> `Scale V -> V~` -> `Form Z & SVD: estimate planes` -> `Fit linked corners (Omega, X)` -> `Recover W~, M, H~` -> `Undo scaling & normalize` -> `[W^ (from Omega) x H^ (from X)]`.
   - Note alignment check with `text/method/method.md:54–61` (which currently frames GDS input only via `(r, c)` and starts with removing empty rows/columns).

### Proposal C — Lead's Assessment of the 3 Figure 3 Candidates

- **Candidate 3 (current Fig. 4 simulations)** recommended as strongest immediate Figure 3 (closes Fig. 1's failure loop directly on the same simulation benchmark).
- **Candidate 1 (CA + categorical data)** viable as Figure 3 *only* if framed as the mechanistic weighted-SVD / $\chi^2$ bridge before controlled noise simulations (risk: delays answering Fig. 1 by a full figure; must show clear value over standard CA biplots).
- **Candidate 2 (TCGA HNSC real data)** better placed *after* controlled simulation validation (Fig. 4 or 5), not immediately after noiseless Figure 2.

---

## 3. Audit Questions for the Fresh Committee

Please inspect `README.md` (lines 90–115), `text/result/figure1.md`, `text/method/method.md`, `artifact/20261218_figure2_option_a2_layout.md`, `figure/fig1/figure1.png`, `figure/fig1/caption.md`, `figure/fig2/figure2-cone-draft.png`, `figure/fig2/figure2.png`, and `figure/fig4/figure4.png`. Then provide critical feedback on:

1. **Critique of Proposal A (`text/result/figure1.md` edits):** Are the proposed edits mathematically accurate, well-evidenced, and properly scoped? Did the Lead introduce any subtle mathematical error (e.g., check the proposed lines 5–7 and line 71 carefully against the ordinary-SVD / proportionality nuances and against what Fig. 1A–F actually show)? Are there any other bridge, terminology, or factual issues in updated `text/result/figure1.md` that the Lead missed?
2. **Critique of Proposal B (`artifact/20261218_figure2_option_a2_layout.md`):** Scrutinize every formula, label, arrow, color cue, and layout assumption across Panels A–D:
   - Is Panel A actually 2 rows or secretly 3–4 stacked bands (and is it truly readable at 180 mm width / 5–8 pt)?
   - Are there any mathematical slips or ambiguities in Panel A's `"not proportional"` / `"shown for Expression totals"` / `"illustrative scaled shares"`, Panel B's `"CA SVD, sigma_1 = 1"` / `"Given either simplex, the link determines the other"` / `S_{1..k}` notation / dropping grey `1` insets, Panel C's `a_i ~ 1/(Vb)_i` / `Z_ij = V_ij/sqrt(u_i v_j)` (undefined `u, v`?), or Panel D's dual entry routes vs. `text/method/method.md`?
   - Does the color cross-mapping (orange feature strip with blue-tagged `h~1..h~3`, blue sample strip with orange-tagged `w~1..w~3`) help or confuse readers?
3. **Critique of Proposal C (Figure 3 candidates & Figure 2 future-proofing):** Do you agree with the Lead's ranking of Candidates 1–3? Does the proposed Figure 2 layout or Figure 1 closing bridge accidentally lock in or undermine any of the three Figure 3 candidates?
4. **Prioritized list of required fixes** before drafting `text/result/figure2.md` or implementing the Option A2 SVG.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
