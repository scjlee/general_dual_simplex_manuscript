# Committee Consensus Response: Figure 2 (Cone Design) & Narrative Bridge from Figure 1

- **Request file:** `artifact/handoff/20261218-0328_committee_fig1_fig2_narrative_bridge.md`
- **Materials inspected directly (read-only; no scripts run, no saved numerical objects inspected):**
  - `figure/fig1/figure1.png`, `figure/fig1/caption.md`, `text/result/figure1.md`
  - `figure/fig2/figure2-cone-draft.png` (confirmed by user as current main Figure 2), `figure/fig2/caption_notes_cone_draft.md`
  - `README.md` (lines 90–115), `AGENTS.md`, `artifact/decisions.md` (2026-12-17 renumbering entry)
- **Committee members (both read-only, blind to Lead critique in Round 1, cross-reviewed with each other + Lead critique in Round 2, final activity read and both archived):**
  - **Claude Opus 5.5** (`high`, `profile=Advisor - Claude`, agent `d4e71de4-1072-4b89-af1a-38ba9dd27c7b`)
  - **Codex GPT-6.3-Astra** (`high`, `profile=Advisor - Codex` with user override `codex/gpt-6.3-astra`, agent `c478f881-9d00-4298-b556-930dcafa03d3`)
- **Rounds:** 2 rounds (complete convergence across all 4 divergences).

---

## 1. Converged Verdict

| Scope | Converged Verdict |
|---|---|
| **Fig. 1 → Fig. 2 narrative bridge** | **Major revision needed.** Figure 1 ends pointing straight at the Figure 4 noise-adaptation experiment, skipping the intermediate mathematical question Figure 2 actually answers. |
| **Figure 2 mathematics** | **Sound** under the stated noiseless rank-$k$ assumptions (every checked identity agrees with `README.md`). |
| **Figure 2 (cone design)** | **Retain the cone concept and Fig. 1 → Fig. 2 ordering, but revise the visual hierarchy, naming, and parameterization substantially.** |

---

## 2. Three-Way Convergence (Lead + Opus 5.5 + Astra 6.3, Independently in Round 1)

All three independent reviews converged on the same five core defects before cross-review:

1. **Missing keystone premise ("why uniform?"):** `text/result/figure1.md` never states *why* original DualSimplex imposed uniform row and column sums (so $V_{\text{ss}} = \frac{m}{n}V_{\text{fs}}$ become proportional and one ordinary SVD of $\widetilde{V}$ yields both simplices). Consequently, `text/result/figure1.md:17` points past Figure 2 straight to Figure 4 ("testing whether marginal weights adapted to the noise structure improve recovery"), and Figure 2B's subtext ("With unequal totals, generally not proportional") lands without a referent.
2. **Unmotivated jump from B to C:** $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2}$ appears in Box C without its geometric-mean bridge $Z_{ij} = \sqrt{(V_{\text{ss}})_{ij}(V_{\text{fs}})_{ij}}$ or the $\sigma_1 = 1$, $\Phi_{1,\ast} = \Psi_{1,\ast} = \mathbf{1}^T$ explanation for the grey `1` cells in $X$ and $\Omega$.
3. **Panel D ambiguity:** The visible heading omits "noiseless"; dashed triangles join known pure observations (not fitted vertices) without saying so on the figure; the bottom bracket risks implying $\Sigma_k$ stays invariant across scalings (whereas $\Omega, M, X, \Sigma_k$ all change); and Panel D uses a different simulated mixture from A–C without stating it.
4. **Terminology and subscript confusion:** `V_ss` under *Feature simplex* and `V_fs` under *Sample simplex* appear swapped because `ss` (*sample space*) and `fs` (*feature space*) are never defined in the figure or caption. Vocabulary also drifts between figures (*subspaces / vertices / marginal weights* in Fig. 1 vs. *simplex planes / corners / target totals / positive scaling* in Fig. 2).
5. **Caption & consistency fixes:** Fig. 1A prints `Kleverov and Aladyeva (2026)` vs. `Kleverov et al., 2026` in `figure1.md:5`; Fig. 1D left labels the singular-value index `k` / `Normalized σ_k` (clashing with rank $k$); `caption_notes_cone_draft.md:10,12` still cite stale `Fig. 3` instead of `Fig. 4`; `caption_notes_cone_draft.md:8` falsely states every point lies *"strictly inside the pyramid"* (zero-containing points lie on cone faces/edges—should be *"within the cone, strictly below the unit-sum cross-section"*); `feasible (r, c)` is undefined; and the cone draft is not yet promoted over `figure/fig2/figure2.svg`.

---

## 3. Divergences in Round 1 and How Round 2 Resolved Them

| Topic | Round 1 Divergence | Round 2 Converged Resolution |
|---|---|---|
| **D1. Layout (A+B merge & Random in D)** | Astra preferred keeping 5 panels (with tracked radial points in A→B) and retaining Random in D; Opus preferred merging A+B into 1 row and dropping Random; Lead flagged Box B's missing incoming arrows, mismatched Bayes title, and weak 3D depth perception in A. | **Converged on merging A+B and relegating Random.** Astra changed its R1 vote after Lead's Box B audit: combine cone + unit-sum cross-section into one row (faintly extended generator rays, 3–5 tracked points with radial projection segments, full cloud on the slice) and dedicate the freed center space to the **Uniform vs. General proportionality contrast** ($V_{\text{ss}} = \frac{m}{n}V_{\text{fs}}$ vs. $D_r V_{\text{ss}} = \widetilde{V} = V_{\text{fs}} D_c$). Keep Panel D in main Figure 2 with **Uniform vs. Expression**; move **Random** to supplement/inset/caption (or label explicitly as an arbitrary positive illustration if kept). |
| **D2. Parameterization (`(D_a, D_b)` vs. `(r, c)`)** | Lead & Astra noted Panel A covers any positive scaling $(D_a, D_b)$, whereas Panels D & E force everything through target totals $(\mathbf{r}, \mathbf{c})$ + Sinkhorn–Knopp (clashing with Expression $V/T$ and direct factor methods); Opus treated $(\mathbf{r}, \mathbf{c})$ as a single knob. | **Converged on showing both entry routes.** Opus conceded. Panels D and E should explicitly show both routes converging on $\widetilde{V}$: (1) direct positive scaling factors $(D_a, D_b) \to$ induced $(\mathbf{r}, \mathbf{c})$, or (2) feasible target totals $(\mathbf{r}, \mathbf{c}) \to$ Sinkhorn–Knopp finds $(D_a, D_b)$. Note in text that both span the same family of scaled matrices under standard support conditions, while direct $(D_a, D_b)$ avoids infeasibility under zeros. |
| **D3. Equations & weighting bridge** | Opus proposed surfacing `V_ss Ψᵀ = Φᵀ Σ_k`, `Φ V_fs = Σ_k Ψ`, and the effective row weight `a_i/√r_i` (with optional mean–variance hypothesis) in C / bridge; Astra kept coordinate identities out of C and deferred noise hypotheses. | **Converged on clean division of labor.** **On Figure 2:** Uniform-vs-General proportionality, $Z_{ij} = \sqrt{(V_{\text{ss}})_{ij}(V_{\text{fs}})_{ij}}$, $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2} = S^T\Sigma R$, $\sigma_1 = 1$ / $\Phi_{1,\ast} = \Psi_{1,\ast} = \mathbf{1}^T$, and $\Omega M X = \Sigma_k$. **In Caption / Methods:** $V_{\text{ss}}\Psi^T = \Phi^T\Sigma_k$, $\Phi V_{\text{fs}} = \Sigma_k\Psi$. **In Fig. 2 Results text:** $Z = D_{a/\sqrt{r}} V D_{b/\sqrt{c}}$ as the forward bridge (with Astra's precision caveat: under Uniform, $a_i/\sqrt{r_i} = 1/(\sqrt{m}(V\mathbf{b})_i)$ depends on the *column-weighted* row total, not raw row total). **Deferred past Fig. 2:** mean–variance noise hypothesis. |
| **D4. Cross-mapping & naming (`V_ss`/`V_fs` + color clash)** | Opus (M3) caught that `figure1.md:5` pairs feature subspace with $W$, while Fig. 2's orange *feature simplex* has corners from $\widetilde{H}$ (blue in 1A/2E) and blue *sample simplex* has corners from $\widetilde{W}$ (orange in 1A/2E); Lead & Astra caught undefined `V_ss`/`V_fs`. | **Converged on single root cause & prose fix.** `README.md` / `figure1.md:5` use *space-based* naming (`V_ss` = sample space holding features); Fig. 2 titles use *point-based* naming (*Feature simplex* holds features, corners from $\widetilde{H}$). Use the **point-based rule** consistently in prose, define *subspace* vs. *affine plane at coordinate 1* once, keep orange/blue observation clouds, explicitly show `X → Ĥ` and `Ω → Ŵ` in Panel E, and add an on-figure key for `V_ss`/`V_fs` (or ask user about renaming to `V_row`/`V_col`). *Minor aesthetic choice left to user:* neutral black vertex symbols with factor labels (Astra) vs. cross-colored corner markers—blue corners on orange feature simplex, orange corners on blue sample simplex (Opus). |

---

## 4. Audit of Unique Catches Across All Three Reviewers

- **All Lead critiques endorsed by both committee members:**
  - Box B has zero incoming arrows (disconnecting the center chain).
  - Box B's title (*"Normalization moves each cloud onto a simplex plane"*) mismatches the rank-independent Bayes identity inside it ($D_r V_{\text{ss}} = \widetilde{V} = V_{\text{fs}} D_c$).
  - Panel C's outward arrows from `Linked dual-simplex equation` read as "produces" rather than coupling unknown corners (replace with bidirectional coupling connectors to `X` and `Ω`).
  - Panel C must visually distinguish **plane/dots known from $Z$** vs. **unknown corners `(X, Ω)` to fit**, mirroring Fig. 1C vs. Fig. 1B.
  - Panel E's `Undo scaling` skips factor reconstruction from $(\Omega, X)$ (combine with Astra's catch that Panel E omits $M$: add `"Recover W̃, M, H̃ from (Ω, X)"` before `"Undo D_a, D_b"`).
  - Panel A's cone row spends ~22% height without visually showing radial depth below the cross-section.
- **Unique committee catches endorsed across Round 2:**
  - **Astra:** Panel A cones look like closed pyramids (extend rays faintly past the slice); `figure1.md:11` *"separation between signal and remaining components"* overreaches for noisy SVD (change to *"between the third and fourth singular values"*); `figure/fig1/caption.md:8–11` squared-Frobenius-norm parenthetical applies strictly to the scaled matrix ($\sigma_1 = 1$), not Raw; Fig. 1D's Raw spectrum is not the Expression comparator (Expression still applies marginal weighting $D_r^{-1/2}, D_c^{-1/2}$); optional Results explanation of corner-to-opposite-face polarity ($\mathbf{x}_i^T \Sigma_k^{-1} \boldsymbol{\omega}_j = 0$ for $i \ne j$).
  - **Opus:** Cross-mapping root cause (D4); Fig. 1D ↔ Fig. 2C $\Sigma_k$ bridge ($\sigma_{k+1} = 0$ noiseless vs. noise pushing $\sigma_4/\sigma_3 \to 1$); Fig. 1E–F should clarify whether variance is measured on $\widetilde{V}$ or $Z$ (percentage shares coincide under Uniform because $Z = \sqrt{mn}\widetilde{V}$, but absolute variances and non-uniform shares differ); Fig. 1A `+ ε` suggests additive noise (define $\varepsilon = V - V^*$); `Uniform(0.1, 1.1)` clashes with `Uniform marginals`; B→C vertex orientation flip; bold/plain row-vs-column convention unexplained; **new open verification check:** Fig. 1D left y-values reach ~4–5, consistent with dividing by the *sum of squares* rather than its square root—confirm that normalization is intended.
- **Partial pushback resolved cleanly:** Opus pushed back on Astra's statement that the 16-vs-20 Normal run exclusion in Fig. 1E–F is unexplained (`figure1.md:13` and `caption.md:38–39` do note the all-zero clipped feature), refining the actual gap to: *explain why an all-zero feature breaks E–F and how B–D handled those 4 runs*, without prematurely tying it to Fig. 2's positivity condition until B–D's handling is checked.

---

## 5. Prioritized Action Plan (Pending User Decisions)

### Priority 1 — Narrative & Bridge Text
1. **`text/result/figure1.md`:**
   - **Line 5:** Add one sentence explaining that uniform totals make row- and column-normalized matrices proportional ($V_{\text{ss}} = \frac{m}{n}V_{\text{fs}}$), so one SVD gives coordinates for both simplices; align the subspace wording with the point-based convention; reconcile citation with Fig. 1A.
   - **Line 11:** Change *"separation between signal and remaining components"* to *"separation between the third and fourth singular values"*.
   - **Line 13:** Clarify why an all-zero feature required excluding 4 Normal runs in E–F and how B–D treated them (once checked later).
   - **Line 17 (closing):** Replace the jump straight to noise-adapted testing with the intermediate mathematical question: e.g., *"These observations point to uniform row and column totals as a candidate lever; however, departing from uniform totals breaks the proportionality between row- and column-normalized matrices on which DualSimplex relies, prompting us to ask whether the linked dual-simplex structure persists under general positive scalings (Fig. 2)."*
2. **New `text/result/figure2.md` (not yet written):**
   - **Opening:** State the proportionality problem under unequal totals and pose the noiseless rank-$k$ question.
   - **Body:** Define *subspace* vs. *affine simplex plane (at first coordinate 1)* once; state the feature-simplex $\leftrightarrow \widetilde{H}$ and sample-simplex $\leftrightarrow \widetilde{W}$ mapping explicitly; connect Panel C's plane-vs-corner separation to Fig. 1C vs. Fig. 1B and $\sigma_{k+1}=0$ to Fig. 1D.
   - **Closing:** Introduce $Z = D_{a/\sqrt{r}} V D_{b/\sqrt{c}}$ to show that scaling changes observation weights in the SVD (leaving Figure 3 open and motivating Figure 4's noisy comparison, without prematurely asserting the mean–variance hypothesis).

### Priority 2 — Figure 2 Artwork Restructuring
1. **Merge cone + cross-section into Panel A** (rays extended faintly past the slice, 3–5 tracked points showing radial projection onto the slice, full cloud on the slice; fix crowded ambient axis labels; title `Noiseless signal V = V* = WH` with explicit positive diagonal `D_a, D_b`).
2. **Dedicate Panel B (or freed center box) to Uniform vs. General proportionality** ($V_{\text{ss}} = \frac{m}{n}V_{\text{fs}}$ under uniform totals vs. $D_r V_{\text{ss}} = \widetilde{V} = V_{\text{fs}} D_c$ under general totals).
3. **Upgrade Panel C:** Add $Z_{ij} = \sqrt{(V_{\text{ss}})_{ij}(V_{\text{fs}})_{ij}}$ on the B→C transition and $\sigma_1 = 1$, $\Phi_{1,\ast} = \Psi_{1,\ast} = \mathbf{1}^T$ inside Box C; change outward linking arrows to bidirectional coupling connectors labeled *"couples unknown vertices"*; visually distinguish data-derived planes/dots from unknown corners `(X, Ω)` and label axes/factor mapping explicitly.
4. **Clarify Panel D:** Add **"Noiseless"** to heading and identify the dataset; show both input routes (direct `(D_a, D_b)` or feasible `(r, c)` via Sinkhorn–Knopp); focus on **Uniform** vs. **Expression** (with explicit `r = V1/T, c = Vᵀ1/T` and `T` defined) and move **Random** to supplement/caption; label dashed triangles as known pure reference corners; reword bottom bracket so it does not imply $\Sigma_k$ is fixed across scalings.
5. **Tighten Panel E:** Mirror Fig. 1A; accept scaling factors or feasible target marginals; make `Z` explicit; add **"Recover `W̃, M, H̃` from `(Ω, X)`"** before **"Undo `D_a, D_b`"**; show `X → Ĥ` and `Ω → Ŵ`.

### Priority 3 — Caption & Consistency Cleanup
- Fix `caption_notes_cone_draft.md` lines 8 (*"within the cone, strictly below the slice"*), 10 & 12 (`Fig. 3` → `Fig. 4`), define `feasible`, `ss`/`fs`, `T`, CA, and move seeds/plotting scale to Methods.
- Reconcile Fig. 1A citation (`Kleverov et al., 2026`), `+ ε` residual definition, Fig. 1D axis index (`i`, `σ_i`) and Frobenius-norm parenthetical, and confirm Fig. 1D's sum-of-squares normalization when checking numbers later.
- Promote the approved cone-design SVG over `figure/fig2/figure2.svg` (and archive/remove superseded `figure2-proposed.*`) only after layout decisions are settled.

---

## 6. Open Decisions for the User

1. **Merge A+B (unanimous committee recommendation)** into a single cone-plus-cross-section row freeing space for Uniform-vs-General proportionality, or keep separate A and B rows?
2. **Panel D's Random column:** move to supplement/caption (unanimous committee recommendation) or keep in main Figure 2 labeled as an arbitrary positive illustration?
3. **Notation (`V_ss`/`V_fs`) and corner colors:** keep `V_ss`/`V_fs` with an explicit on-figure key or rename to `V_row`/`V_col`? And for Panel C corners, prefer neutral black with factor labels (Astra) or cross-colored blue/orange corners matching `Ĥ`/`Ŵ` (Opus)?
4. **Reserved Figure 3 scope & Figure 2S role:** confirm what Figure 3 will cover so the forward transition out of Figure 2 (and Figure 2S's numbering) aligns cleanly.
