# Figure 2 Redesign Drafts: Building a Tighter Narrative Bridge from Figure 1

- **Date:** 2026-12-18
- **Role:** Lead (Antigravity / Gemini 4 Neon)
- **Scope:** Conceptual and structural redesign drafts for Figure 2 (`~180 mm` wide, publication-ready hierarchy) plus matching Fig. 1 → Fig. 2 bridge text. No existing figure SVG/PNG or manuscript text has been modified; no experiments were run and no saved numerical objects were checked.
- **Inputs:** `figure/fig1/figure1.png`, `figure/fig1/caption.md`, `text/result/figure1.md`, `figure/fig2/figure2-cone-draft.png`, `figure/fig2/caption_notes_cone_draft.md`, `README.md` (canonical notation), and the converged committee review `artifact/handoff/20261218-0328_committee_fig1_fig2_narrative_bridge_response.md`.

---

## 0. Shared Narrative Bridge Text (Applies Across All Three Drafts)

Every draft below is paired with the same narrative arc so Figure 1 hands off directly to Figure 2, and Figure 2 hands off cleanly to reserved Figure 3 and Figure 4 without prematurely asserting untested noise-model hypotheses.

### A. Surgical edits to `text/result/figure1.md`

1. **Line 5 (P1 — plant the "why uniform?" premise early):**
   > DualSimplex (Kleverov et al., 2026) scales an observed expression matrix $V$ to uniform row and column sums via Sinkhorn scaling—making row- and column-normalized matrices proportional ($V_{\text{ss}} = \frac{m}{n}V_{\text{fs}}$) so a single singular value decomposition (SVD) estimates low-dimensional subspaces for both features and samples—and fits linked simplex vertices within those subspaces to recover component expression profiles $\widehat{W}$ and sample mixing proportions $\widehat{H}$ (Fig. 1A).

2. **Line 11 (P4 — noisy SVD phrasing):** Replace *"separation between signal and remaining components"* with *"separation between the third and fourth singular values"*.

3. **Line 17 (P7 — replace the jump straight to Figure 4 with the intermediate mathematical question for Figure 2):**
   > In these rank-3 simulations, the uniformly scaled pipeline therefore retained high accuracy and sharper third-to-fourth singular-value separation under multiplicative noise, whose standard deviation is proportional to expression. Under clipped normal, Poisson, and NB noise, poorer recovery coincided with narrowed singular-value separation and noise-dominated low-expression variance after uniform scaling. These observations point to uniform row and column totals as a candidate bottleneck; however, relaxing uniform totals breaks the proportionality between row- and column-normalized matrices on which DualSimplex relies, prompting us to ask whether linked dual-simplex geometry and single-SVD plane estimation persist under general positive scalings (Fig. 2).

### B. Draft opening & closing for `text/result/figure2.md`

- **Suggested section heading:** `Positive row and column scaling preserves linked dual simplices via marginal-weighted SVD`
- **Opening paragraph:**
  > Under uniform row and column totals ($r_i = 1/m$, $c_j = 1/n$), normalizing the rows or columns of the unit-sum scaled matrix $\widetilde{V}$ rescales $\widetilde{V}$ by a constant ($V_{\text{ss}} = m\widetilde{V}$, $V_{\text{fs}} = n\widetilde{V}$), so the two normalized views are proportional ($V_{\text{ss}} = \frac{m}{n}V_{\text{fs}}$) and one ordinary SVD of $\widetilde{V}$ yields coordinates for both simplices. With unequal totals, this proportionality generally disappears. We therefore asked whether a single decomposition still recovers both simplex planes—and preserves the algebraic coupling between their unknown vertices—for any positive row and column scaling of a noiseless rank-$k$ signal $V^* = WH$ (Fig. 2).
- **Mid-section anchor (naming & Fig. 1B–D callbacks):**
  - Define once: *Each rank-$k$ linear subspace contains a $(k-1)$-dimensional affine simplex plane at constant first coordinate $1$ (linking Fig. 1C's subspace projection to Fig. 2's 2D simplex planes).*
  - State the cross-mapping once: *Normalized features ($V_{\text{ss}}$, rows summing to 1 in sample space) lie inside the **feature simplex**, whose corners are rows of $\widetilde{H}$ (estimating $\widehat{H}$); normalized samples ($V_{\text{fs}}$, columns summing to 1 in feature space) lie inside the **sample simplex**, whose corners are columns of $\widetilde{W}$ (estimating $\widehat{W}$).*
  - Connect Fig. 1B vs. 1C to Panel B: *SVD of $Z$ recovers the two simplex planes directly from data (corresponding to oracle subspace projection in Fig. 1C), whereas fitting the unknown coupled corners $(\Omega, X)$ inside those planes is a separate inference step (contributing the additional deconvolution error in Fig. 1B); in the noiseless model $\sigma_{k+1} = 0$, whereas noise elevates $\sigma_4/\sigma_3$ (Fig. 1D).*
- **Closing paragraph (forward bridge—agnostic about reserved Fig. 3, ready for Fig. 4):**
  > In noiseless data, every positive scaling—whether chosen directly as positive factors $(D_a, D_b)$ or via feasible target totals $(\mathbf{r}, \mathbf{c})$—preserves the linked dual-simplex structure with its own scaling-specific $(\Omega, M, X, \Sigma_k)$. Substituting $\widetilde{V} = D_a V D_b$ into $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2}$ shows that the matrix entering the SVD is $Z = D_{a/\sqrt{r}}\,V\,D_{b/\sqrt{c}}$ (entrywise division): changing the scaling therefore directly changes the effective weight of each feature and sample in the SVD. Under Uniform totals, row $i$'s factor $a_i/\sqrt{r_i} = 1/(\sqrt{m}\,(V\mathbf{b})_i)$ scales inversely with its column-weighted row total, whereas under Expression totals ($\widetilde{V} = V/T$) it scales inversely with the square root of its raw row total ($1/\sqrt{T r_i}$). Because scaling choice is geometrically free without noise yet governs how noise enters $Z$, we next examine how the choice of scaling affects subspace estimation and deconvolution under noise.

---

## 1. Shared Design Rules Fixed Across All Three Drafts

Before diverging structurally, all three drafts fix every shared defect from the committee audit:

1. **Unambiguous signal symbol:** Write `Noiseless signal V* = WH` in the theoretical panels and `V (observed data)` in the workflow panel.
2. **Uniform-vs-General proportionality front and center:** Explicitly display $V_{\text{ss}} = \frac{m}{n}V_{\text{fs}}$ (uniform) against $D_r V_{\text{ss}} = \widetilde{V} = V_{\text{fs}} D_c$ (general).
3. **Motivated $Z$ and constant first coordinate:** Show $Z_{ij} = \sqrt{(V_{\text{ss}})_{ij}(V_{\text{fs}})_{ij}}$ bridging into $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2} = S^T \Sigma R$, plus $\sigma_1 = 1$, $\Phi_{1,\ast}=\Psi_{1,\ast}=\mathbf{1}^T$ explaining the grey `1` cells in $X$ and $\Omega$.
4. **Clean graph topology:** No floating boxes without incoming arrows; replace outward arrows from `Ω M X = Σ_k` with **bidirectional coupling connectors** directly joining unknown corner matrices `X` and `Ω`.
5. **Plane vs. corners & cross-mapping:** Solid dots + tinted plane = **known from SVD of $Z$** (Fig. 1C callback); dashed triangle + open corner markers = **unknown corners to fit** (Fig. 1B callback). Explicit on-figure key defining `V_ss` (rows sum to 1: features in sample space) and `V_fs` (cols sum to 1: samples in feature space), plus `X → Ĥ` and `Ω → Ŵ` in the workflow (and clear factor-tagged corner markers in the simplex plane).
6. **Dual parameterization:** Show **both** entry routes—direct positive scaling factors $(D_a, D_b)$ and feasible target totals $(\mathbf{r}, \mathbf{c})$ via Sinkhorn–Knopp—converging on $\widetilde{V}$.
7. **Complete workflow:** Mirror Fig. 1A visually; explicitly include `Recover W̃, M, H̃ from (Ω, X)` before `Undo (D_a, D_b)`.
8. **Caption/housekeeping:** Mark noiseless verification panels explicitly as **Noiseless** on the figure; clarify that $\Omega, M, X, \Sigma_k$ vary with scaling; fix stale `Fig. 3` → `Fig. 4`, `"within the cone, strictly below the slice"`, and define `feasible` and `T`.

---

## 2. Draft 1 — "Cleaned Cone-to-Simplex" (4 Panels, ~180 × 172 mm)

**Design bet:** Keep the symmetric dual-cone visual language the user already built, merge the redundant A and B rows into a single cone-plus-cross-section row, and use the freed center to elevate **Uniform vs. General proportionality**. Pure noiseless geometry + workflow (leaves all noise/weighting intuition to text and reserved Figure 3).

### Wireframe Layout

```text
+------------------------------------------------------------------------------+
| A  Positive scaling preserves two cones; unequal totals break proportionality|
|                                                                              |
|  [Feature cone -> simplex]    +-----------------------+   [Sample cone ->    |
|   (orange; features in        | Noiseless V* = WH     |    simplex] (blue;   |
|    sample space)              | V~ = D_a V* D_b       |    samples in        |
|   - rays h~1, h~2, h~3        |    = W~ M H~          |    feature space)    |
|     extend faintly past       | (D_a,D_b>0; sum V~=1; |   - rays w~1,w~2,w~3 |
|     unit-sum triangle         |  row r, col c; diag M)|     extend faintly   |
|   - 4 tracked dots below      +-----------+-----------+     past slice       |
|     slice + radial arrows                 |               - 4 tracked dots   |
|     onto slice (D_r^-1)                   v                 + radial arrows  |
|   - full cloud on slice       +-----------------------+     (D_c^-1)         |
|   V_ss = D_r^-1 V~            | Uniform (Fig. 1):     |   V_fs = V~ D_c^-1   |
|   (corners: rows of H~ -> H^) |  r_i=1/m, c_j=1/n     |   (corners: cols     |
|                               |  V_ss = (m/n) V_fs    |    of W~ -> W^)      |
|                               |  -> 1 ordinary SVD    |                      |
|                               | General (r, c):       |                      |
|                               |  D_r V_ss = V~ = V_fs D_c                    |
|                               |  (not proportional)   |                      |
|                               +-----------+-----------+                      |
|                                           | Z_ij = sqrt((V_ss)_ij (V_fs)_ij) |
+-------------------------------------------|----------------------------------+
| B  One marginal-weighted SVD restores both simplex planes & linked corners   |
|                                           v                                  |
|       | V_ss Psi^T            +-----------------------+       Phi V_fs |     |
|       | (axes 2..k)  <--Psi---| Z = D_r^-1/2 V~ D_c^-1/2 ---Phi--> (2..k)    |
|       v                       |   = S^T Sigma R       |               v      |
|  +-----------------+          | Psi=R_{1..k,*}D_c^-1/2|         +-----------+|
|  | Feature plane   |          | Phi=S_{1..k,*}D_r^-1/2|         | Sample    ||
|  | (known from Z;  |          | sigma_1=1 => 1st row  |         | plane     ||
|  |  Fig. 1C)       |          | of Phi,Psi = 1^T      |         | (from Z;  ||
|  |  * solid dots   |          +-----------------------+         |  Fig. 1C) ||
|  |  o dashed/open  |                                            |  * dots   ||
|  |    corners X    |          +-----------------------+         |  o open   ||
|  |  [X inset: 1s]  |<--couples| Linked dual-simplex   |couples->|  corners  ||
|  +-----------------+   (Fig1B)|  Omega M X = Sigma_k  | (Fig1B) |  [Omega]  ||
|                        [X->H^]| (M=diag, Sigma_k=topk)| [Om->W^]+-----------+|
+------------------------------------------------------------------------------+
| C  Noiseless rank-3 simulation (same V* as Fig. 1): exact link across scaling|
|                                                                              |
|  Two entry routes -> same scaled table V~ (with marginals r, c):             |
|   (1) Direct factors (D_a, D_b) -> V~ = D_a V* D_b / T -> induced (r, c)     |
|   (2) Feasible targets (r, c)   -> Sinkhorn-Knopp      -> D_a V* D_b = V~    |
|                                                                              |
|  [ Uniform marginals (Fig. 1) ]          [ Expression marginals (raw V*/T) ] |
|   r_i = 1/m, c_j = 1/n (Sinkhorn)         D_a=I, D_b=I/T; r=V*1/T, c=V*^T1/T |
|   [Feature plane]  [Sample plane]         [Feature plane]  [Sample plane]    |
|   (dashed = known pure-component corners; sigma_4 = 0 in both)               |
|  [--- Link Omega M X = Sigma_k holds for every positive scaling (entries ---]|
|  [    Omega, M, X, Sigma_k change with scaling; Random example in Supp.) ---]|
+------------------------------------------------------------------------------+
| D  Generalized DualSimplex workflow (mirrors Fig. 1A)                        |
|                                                                              |
| [V] + [Scaling: (D_a,D_b) or feasible (r,c)] -> [Scale V -> V~] ->           |
| [Form Z & SVD: estimate planes (Fig. 1C)] -> [Fit linked corners (Omega,X)   |
| (Fig. 1B)] -> [Recover W~, M, H~ & undo D_a, D_b] -> [W^ (from Omega) x H^   |
| (from X)]                                                                    |
+------------------------------------------------------------------------------+
```

### Strengths & Trade-Offs of Draft 1
- **Strengths:** Least disruptive evolution of the existing cone art; keeps exact visual symmetry between feature and sample sides; saves ~34 mm height by collapsing old A+B into one row while adding tracked radial arrows; fixes every arrow-topology and terminology bug; stays strictly noiseless without preempting reserved Figure 3.
- **Limitations:** Panel A still draws two full 3D cones (tight horizontal budget for the center Uniform-vs-General box); Panel C's two noiseless scatter pairs still visually look quite similar and rely entirely on the Results text to explain *how* switching from Uniform to Expression changes SVD feature weights ($Z = D_{a/\sqrt{r}} V D_{b/\sqrt{c}}$).

---

## 3. Draft 2 — "Uniform-vs-General Cone + Weighting Lever" (4 Panels, ~180 × 176 mm)

**Design bet:** Make **every single visual element** of Figure 2 directly answer a question raised by Figure 1.
1. In **Panel A**, instead of drawing two symmetric general-case cones, use the cone geometry to draw **the exact Uniform-vs-General contrast**: Uniform puts all rows on *one* flat radial shell inside the cone (so $V_{\text{ss}} \propto V_{\text{fs}}$), whereas General scaling puts rows at *varying* radial depths (breaking proportionality when radially projected onto the unit-sum plane).
2. In **Panel C**, pair the noiseless Uniform-vs-Expression verification directly with the **algebraic SVD weighting lever** $Z = D_{a/\sqrt{r}}\,V\,D_{b/\sqrt{c}}$, visually linking Figure 2 straight back to Figure 1E–F without running any noise experiment!

### Wireframe Layout

```text
+------------------------------------------------------------------------------+
| A  Why uniform totals were special — and what breaks when we relax them      |
|    Noiseless V* = WH -> positive scaling V~ = D_a V* D_b = W~ M H~ (sum=1)   |
|                                                                              |
|  +-----------------------------------+  +----------------------------------+ |
|  | UNIFORM TOTALS (Fig. 1)           |  | GENERAL POSITIVE SCALING         | |
|  | r_i = 1/m, c_j = 1/n              |  | unequal totals r = V~1, c = V~^T1| |
|  |                                   |  |                                  | |
|  |   [Cone schematic: ALL dots lie   |  |   [Cone schematic: dots lie at   | |
|  |    on ONE flat slice at depth 1/m |  |    VARYING radial depths r_i     | |
|  |    below the unit-sum triangle]   |  |    inside the cone; 4 tracked    | |
|  |   (same flat-shell property for   |  |    arrows project radially onto  | |
|  |    sample cone at depth 1/n)      |  |    the unit-sum triangle slice]  | |
|  |                                   |  |                                  | |
|  |   V_ss = m V~,  V_fs = n V~       |  |   V_ss = D_r^-1 V~, V_fs=V~D_c^-1| |
|  |   => V_ss = (m/n) V_fs            |  |   => D_r V_ss = V~ = V_fs D_c    | |
|  |   PROPORTIONAL: 1 ordinary SVD    |  |   NOT PROPORTIONAL: breaks       | |
|  |   of V~ recovers both planes      |  |   single ordinary SVD of V~      | |
|  +-----------------------------------+  +-----------------+----------------+ |
|                                                           |                  |
|                 Entrywise geometric mean bridges both:    |                  |
|                 Z_ij = sqrt((V_ss)_ij (V_fs)_ij)          v                  |
+------------------------------------------------------------------------------+
| B  One marginal-weighted SVD of Z restores both simplex planes & their link  |
|                                                                              |
|       | V_ss Psi^T            +-----------------------+       Phi V_fs |     |
|       | (axes 2..k)  <--Psi---| Z = D_r^-1/2 V~ D_c^-1/2 ---Phi--> (2..k)    |
|       v                       |   = S^T Sigma R (CA)  |               v      |
|  +-----------------+          | Psi=R_{1..k,*}D_c^-1/2|         +-----------+|
|  | Feature simplex |          | Phi=S_{1..k,*}D_r^-1/2|         | Sample    ||
|  | (rows of V_ss;  |          | sigma_1=1 => 1st row  |         | simplex   ||
|  |  in sample space|          | of Phi,Psi = 1^T      |         | (cols V_fs||
|  |  * data plane   |          +-----------------------+         |  in feat. ||
|  |    (Fig. 1C)    |                                            |  space)   ||
|  |  o unknown X    |          +-----------------------+         |  * plane  ||
|  |  [X inset: 1s]  |<--couples| Linked dual-simplex   |couples->|  o open   ||
|  +-----------------+   (Fig1B)|  Omega M X = Sigma_k  | (Fig1B) |  [Omega]  ||
|                        [X->H^]| (reduces to sqrt(mn)V~| [Om->W^]+-----------+|
|                               |  when uniform)        |                      |
+------------------------------------------------------------------------------+
| C  Scaling freedom: exact noiseless geometry, distinct SVD entry weights     |
|                                                                              |
|  +----------------------------------+  +-----------------------------------+ |
|  | Effective SVD weighting lever    |  | Noiseless V* (same signal as      | |
|  |   Z = D_{a/sqrt(r)} V D_{b/sqrt(c)} | Fig. 1): exact link in both       | |
|  |                                  |  |                                   | |
|  |  Route / Scaling | Row weight    |  |  Uniform (Fig. 1; Sinkhorn)       | |
|  |  ----------------+-------------- |  |   [Feat. plane] [Samp. plane]     | |
|  |  Uniform         | 1/(sqrt(m) *  |  |                                   | |
|  |  (target r,c ->  |    (V b)_i)   |  |  Expression (direct V*/T)         | |
|  |   Sinkhorn)      | (steep on low |  |   [Feat. plane] [Samp. plane]     | |
|  |                  |  rows; Fig1EF)|  |                                   | |
|  |  Expression      | 1/sqrt(T r_i) |  |  (dashed = known pure corners;    | |
|  |  (direct D_a=I,  | (milder 1/rt  |  |   sigma_4 = 0; Omega,M,X,Sigma_k  | |
|  |   D_b=I/T)       |  raw total)   |  |   adapt per scaling; Random in    | |
|  |  General         | a_i/sqrt(r_i) |  |   Supplement)                     | |
|  |  (direct a,b or  | (tunable via  |  +-----------------------------------+ |
|  |   feasible r,c)  |  scaling)     |                                        |
|  +----------------------------------+                                        |
+------------------------------------------------------------------------------+
| D  Generalized DualSimplex workflow (mirrors Fig. 1A)                        |
|                                                                              |
| [V] + [Scaling choice: (D_a,D_b) or feasible (r,c)] -> [Scale V -> V~] ->    |
| [Form Z & SVD: estimate planes (Fig. 1C)] -> [Fit linked corners (Omega,X)   |
| (Fig. 1B)] -> [Recover W~, M, H~ & undo D_a, D_b] -> [W^ (from Omega) x H^   |
| (from X)]                                                                    |
+------------------------------------------------------------------------------+
```

### Strengths & Trade-Offs of Draft 2
- **Strengths:**
  - **Strongest narrative bridge to Figure 1:** Panel A directly visualizes *why* uniform scaling worked in Kleverov et al. (all dots on one flat depth shell in the cone) and *why* leaving uniform totals creates a nontrivial problem (dots scatter across depths, breaking proportionality).
  - **Strongest bridge between geometry and Fig. 1E–F:** Panel C puts $Z = D_{a/\sqrt{r}} V D_{b/\sqrt{c}}$ right beside the noiseless Uniform-vs-Expression triangles—immediately resolving the reader's *"Wait, if both triangles work noiselessly, why does scaling matter?"* without running any noise experiment or guessing Figure 3's exact content!
  - **Every panel has a single sharp headline:** A = the problem, B = the solution, C = the freedom & weighting lever, D = the algorithm.
- **Limitations / Risks to watch:**
  - Showing only the feature cone in Panel A (with a compact note that the sample cone behaves symmetrically) trades away Panel A's left–right feature/sample symmetry (though Panel B restores full left–right symmetry immediately below).
  - Putting $Z = D_{a/\sqrt{r}} V D_{b/\sqrt{c}}$ inside Panel C's table adds dense algebraic text on the left half while shrinking the four noiseless scatterplots into a 2×2 grid on the right half—must verify font sizes and scatter readability at 180 mm width.
  - If reserved Figure 3 is planned to be *entirely* about the weighting lever $Z = D_{a/\sqrt{r}} V D_{b/\sqrt{c}}$ / CA weighted low-rank approximation, Panel C's left box might slightly preview Figure 3 (could be trimmed to a 2-line algebraic callout if so).

---

## 4. Draft 3 — "No-Cone Matrix-to-Simplex" (4 Panels, ~180 × 152 mm — Radical Minimalist Counterpoint)

**Design bet:** Test whether **dropping 3D cones completely** makes the Fig. 1 → Fig. 2 transition cleaner and faster to grasp for computational-biology readers! Uses Figure 1A's exact flat matrix-tile visual language (`W`, `H`, `V*`, `Ṽ`) plus marginal bar strips to show uniform vs. unequal totals, goes straight to clean 2D simplices (no 3D perspective ambiguity), and defers the ambient-space cone picture to a Supplementary Figure or Methods schematic.

### Wireframe Layout

```text
+------------------------------------------------------------------------------+
| A  Relaxing uniform totals breaks proportionality between normalized views   |
|                                                                              |
|  Noiseless V* = W x H  --->  Positive scaling V~ = D_a V* D_b = W~ M H~      |
|  [orange W][blue H]          (D_a, D_b > 0; sum V~ = 1; marginals r, c)      |
|                                                                              |
|  +----------------------------------+  +-----------------------------------+ |
|  | UNIFORM TOTALS (Fig. 1)          |  | GENERAL POSITIVE SCALING          | |
|  |  [flat equal bar strip for c]    |  |  [unequal bar strip for c]        | |
|  | [flat] [   V~   ]  r_i=1/m       |  | [un- ] [   V~   ]  unequal r, c   | |
|  | [bar ] [ matrix ]  c_j=1/n       |  | [eq r] [ matrix ]                 | |
|  |                                  |  |                                   | |
|  |  V_ss = m V~,  V_fs = n V~       |  |  V_ss = D_r^-1 V~ (rows sum 1)    | |
|  |  => V_ss = (m/n) V_fs            |  |  V_fs = V~ D_c^-1 (cols sum 1)    | |
|  |  PROPORTIONAL -> 1 SVD of V~     |  |  D_r V_ss = V~ = V_fs D_c         | |
|  |  (both views share singular vecs)|  |  NOT PROPORTIONAL -> 1 SVD breaks | |
|  +----------------------------------+  +-----------------+-----------------+ |
|                                                          |                   |
|                 Geometric mean restores symmetry:        |                   |
|                 Z_ij = sqrt((V_ss)_ij (V_fs)_ij)         v                   |
+------------------------------------------------------------------------------+
| B  Marginal-weighted SVD (Z) maps both normalized clouds onto linked planes  |
|                                                                              |
|  [Feature simplex: V_ss Psi^T]   +-------------------+   [Sample simplex:    |
|   rows of V_ss (features in      | Z = D_r^-1/2 V~   |    Phi V_fs]          |
|   sample space)                  |     * D_c^-1/2    |   cols of V_fs        |
|   * solid dots = data plane      |   = S^T Sigma R   |   (samples in         |
|     (Fig. 1C subspace proj.)     | Psi=R_{1..k,*}... |    feature space)     |
|   o dashed/open corners X        | Phi=S_{1..k,*}... |   * solid dots (1C)   |
|   [X inset: col 1 = 1]           | sigma_1=1 => 1st  |   o open corners Om   |
|             ^                    | coord = 1 on both |   [Om inset: row 1=1] |
|             |                    +-------------------+            ^          |
|             |                    +-------------------+            |          |
|             +-----couples------->| Omega M X=Sigma_k |<--couples--+          |
|                   (Fig. 1B)      | X=H~Psi^T (to H^) |   (Fig. 1B)           |
|                                  | Om=PhiW~  (to W^) |                       |
|                                  +-------------------+                       |
+------------------------------------------------------------------------------+
| C  Noiseless invariance (same V* as Fig. 1) & tunable SVD entry weights      |
|                                                                              |
|  Two routes to V~: (1) direct (D_a, D_b) -> (r, c), or (2) feasible (r, c)   |
|  -> Sinkhorn-Knopp. In SVD, Z = D_{a/sqrt(r)} V D_{b/sqrt(c)}.               |
|                                                                              |
|  [ Uniform (Fig. 1; Sinkhorn) ]          [ Expression (direct V*/T) ]        |
|   row weight ~ 1/(sqrt(m)(Vb)_i)          row weight = 1/sqrt(T r_i)         |
|   [Feature plane]  [Sample plane]         [Feature plane]  [Sample plane]    |
|   (dashed = known pure-component corners; sigma_4 = 0 in both;               |
|    Omega, M, X, Sigma_k change with scaling; Random in Supplement)           |
+------------------------------------------------------------------------------+
| D  Generalized DualSimplex workflow (mirrors Fig. 1A)                        |
|                                                                              |
| [V] + [Scaling choice: (D_a,D_b) or feasible (r,c)] -> [Scale V -> V~] ->    |
| [Form Z & SVD: estimate planes (Fig. 1C)] -> [Fit linked corners (Omega,X)   |
| (Fig. 1B)] -> [Recover W~, M, H~ & undo D_a, D_b] -> [W^ (from Omega) x H^   |
| (from X)]                                                                    |
+------------------------------------------------------------------------------+
```

### Strengths & Trade-Offs of Draft 3
- **Strengths:**
  - **Zero 3D perspective clutter** — most compact height (~152 mm), largest readable plots, cleanest visual continuity with Figure 1A's flat matrix tiles.
  - **Immediate bar-strip visual link to Figure 1:** Flat marginal bars vs. unequal marginal bars directly echo Figure 1's theme ("equal row/column totals vs. unequal totals") in 1 second of reading time.
  - **Cleaner Panel C than Draft 2:** Placing $Z = D_{a/\sqrt{r}} V D_{b/\sqrt{c}}$ as a crisp 2-line header + 1-line row-weight subtitle above full-width Uniform vs. Expression scatterplots avoids squeezing the scatterplots into a tiny 2×2 grid!
- **Limitations / Trade-Offs:**
  - Drops the ambient-space cone-to-simplex geometry (which was valuable for explaining *geometrically* why normalizing rows/columns creates $(k-1)$-simplices in $\mathbb{R}_+^n$ and $\mathbb{R}_+^m$ and why uniform scaling gives one-matrix simultaneity). Without cones, Panel A asserts $V_{\text{ss}}$ and $V_{\text{fs}}$ form simplices algebraically rather than showing rays sliced by a hyperplane.

---

## 5. Side-by-Side Comparison Matrix for Committee & User Review

| Dimension | Draft 1 (Merged Dual Cones) | Draft 2 (Uniform-vs-General Cone + Weighting Lever) | Draft 3 (No-Cone Matrix-to-Simplex) |
|---|---|---|---|
| **Visual continuity from Fig. 1A** | Moderate (jumps into 3D cones) | High (Uniform vs. General directly recalls Fig. 1) | **Highest** (flat matrix + marginal bar strips directly mirror Fig. 1A) |
| **Explains *why* normalization creates simplices** | **Highest** (both feature & sample cones → radial projection) | High (shows cone radial shell vs. varying depths, feature side explicit + sample symmetric) | Low–Moderate (algebraic; cones move to Supplement/Methods) |
| **Explains *why* uniform scaling was special** | High (center text/equation box in A) | **Highest** (visual flat-shell vs. varying-depth cone + equations) | High (flat vs. unequal marginal bars + equations) |
| **Connects scaling back to Fig. 1E–F failure knob** | Text only (Panel C is purely noiseless invariance) | **Highest** (dedicated algebraic table of $Z = D_{a/\sqrt{r}} V D_{b/\sqrt{c}}$ beside noiseless plots) | High (compact header + subtitle above full-width noiseless plots) |
| **Space / readability budget at 180 mm** | Good (~172 mm tall; tight center in A) | Moderate–Good (~176 mm; Panel C 2×2 scatter grid is tighter) | **Best** (~152 mm tall; generous plot & font room) |
| **Risk of overlapping reserved Figure 3** | Lowest | Moderate (if Fig. 3 covers SVD entry weights $Z = D_{a/\sqrt{r}} V D_{b/\sqrt{c}}$) | Low–Moderate (header easily trimmed if Fig. 3 covers weighting) |

---

## 6. Hybrid Possibility Note

Notice that **Panel A** and **Panel C** are modular across the three drafts: for example, **Draft 2's Panel A** (Uniform flat-shell cone vs. General varying-depth cone) can pair directly with **Draft 3's cleaner Panel C** (full-width Uniform vs. Expression scatterplots with the compact $Z = D_{a/\sqrt{r}} V D_{b/\sqrt{c}}$ header/subtitles) — or **Draft 3's Panel A** (flat matrices + marginal bars) can pair with **Draft 1's pure-noiseless Panel C** if Figure 3 will own the weighting-lever discussion!
