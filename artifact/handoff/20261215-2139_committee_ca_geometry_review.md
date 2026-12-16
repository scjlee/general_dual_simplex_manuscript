# Committee Review: CA Standardization Geometry ("Stretch → Slide → Un-Slide" & Intuition)

- **Recipients:** Committee — Claude Opus 5.5 (`high`, profile `Advisor - Claude`) and Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with user model override `codex/gpt-6.3-astra`).
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_f1fc0452fbbda285`
- **Role:** Read-only committee analysis. Do NOT run any experiments, scripts, or computations. Do NOT edit, create, or delete any files. Do NOT write code.

## 1. Context

The user is preparing a 25–30 minute work-in-progress lab presentation (*"From Correspondence Analysis to Deconvolution"*) for an audience of **mostly biologists with some bioinformaticians**, focusing on the connection between Correspondence Analysis (CA) and Generalized DualSimplex (GDS) and the **geometrical intuition** behind that connection.

Canonical notation lives in `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/README.md` (lines 90–115), and prior committee-verified duality geometry lives in `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/artifact/20261215_dual_simplex_duality_and_figure2.md`.

Earlier in this session, we discussed using the `housetasks` dataset to show:
1. Row normalization (`V_ss = D_r^{-1} Ṽ`) moves points from a cone onto a flat profile simplex plane (`x · 1 = 1`), where unequal column marginals `c` place the weighted center `c` off-center (oblique angle from `0 → c` to the plane).
2. Dividing column axes by `√c_j` tilts the simplex plane to `u · √c = 1` and moves the center to `√c`, uniquely restoring a `90°` angle between `0 → center` and the plane.

The user then asked two incisive follow-up questions about why CA standardizes **both** sides simultaneously (`Z = D_r^{-1/2} Ṽ D_c^{-1/2}`), and asked this committee to review the Lead's two responses below, verify mathematical accuracy, and propose any **more intuitive explanation** if one exists.

---

## 2. Verbatim Record of the Last Two Geometry Discussions (Under Review)

### Exchange 1

**User question:**
> "I see your points. Row or column normalization push points from inside cones to planes. And scaling by 1/sqrt(r) or 1/sqrt(c) will make the first component perpendicular to the plane. But my question is that in CA, standardization scale 1/sqrt(r) and 1/sqrt(c) simultaneously. Why would standardized matrix will still have these 2 perpendicular first component? And how is it connected to row or column normalization? Don't run experiment until I ask."

**Lead response (to audit):**
> **Short answer:** Scaling `Ṽ` on both sides by `D_r^{-1/2}` and `D_c^{-1/2}` does **not** apply two axis stretches to the same view. Instead, once you rewrite `Z` in terms of row profiles `V_ss` (or column profiles `V_fs`), **one side is the `1/√·` axis stretch (`-1/2` power), and the other side flips into a `+√·` point mass weight (`+1/2` power)** — and you actually **need** that `+√·` mass weight to lock the `90°` first singular vector in place.
>
> #### 1. How `Z` Connects to Row Normalization (`V_ss`) and Column Normalization (`V_fs`)
> Because `V_ss = D_r^{-1} Ṽ` and `V_fs = Ṽ D_c^{-1}`, the exact same matrix `Z = D_r^{-1/2} Ṽ D_c^{-1/2}` rewrites in two ways:
> - **Row-profile view (`V_ss`):** `Z = D_r^{+1/2} · (V_ss D_c^{-1/2})`
>   - `D_c^{-1/2}` (right, `-1/2`): stretches column axes so every row of `U = V_ss D_c^{-1/2}` sits on the `90°` simplex plane `{ u : u · √c = 1 }`.
>   - `D_r^{+1/2}` (left, `+1/2`): multiplies each row vector `u_i` by scalar `√r_i`. This slides row `i` radially (changing its length, not its direction) so row `i` carries **mass weight `r_i`** in squared error (`‖Z − Ẑ‖_F^2`).
> - **Column-profile view (`V_fs`):** `Z = (D_r^{-1/2} V_fs) · D_c^{+1/2}`
>   - Exact mirror image: `D_r^{-1/2}` stretches row axes onto the `90°` column simplex plane, while `D_c^{+1/2}` gives each column **mass weight `c_j`**.
>
> The remarkable identity is that applying *(normalize + axis stretch + mass weight)* from the row side or from the column side produces the **exact same matrix `Z`**.
>
> #### 2. Why `Z` Still Has Both Perpendicular First Singular Vectors (`√r` and `√c`)
> Look at row `i` of the stretched row-profile matrix `U = V_ss D_c^{-1/2}`. Split it into two perpendicular pieces:
> `u_i = √c + Δ_i` (where `Δ_i = u_i − √c`)
> - **Perpendicular piece (`√c`):** points from `0` to the plane at `90°`.
> - **In-plane piece (`Δ_i`):** lies **flat inside the simplex plane** (`Δ_i · √c = 0`), and its **mass-weighted average is zero**: `∑_i r_i Δ_i = 0`.
>
> Now see why plain SVD of `U` (without `D_r^{+1/2}`) fails, and why multiplying row `i` by `√r_i` fixes it:
> - **Without `√r_i`:** `Δ_i` is perpendicular to `√c`, **but** the unweighted sum `∑_i Δ_i ≠ 0` (when row totals `r_i` are unequal). So the centroid piece and the in-plane piece are **not left-orthogonal**, and ordinary SVD of `U` tilts its 1st singular vector **away** from `√c` (mixing the center with the simplex!).
> - **With `√r_i` (`z_i = √r_i u_i = √r_i √c + √r_i Δ_i`):** in matrix form,
>   `Z = (√r)(√c)^T + Z_flat`
>   - **Right-orthogonal:** `Z_flat (√c) = 0`, because every row `√r_i Δ_i` lies flat in the plane (`Δ_i · √c = 0`).
>   - **Left-orthogonal:** `(√r)^T Z_flat = ∑_i (√r_i)(√r_i Δ_i) = ∑_i r_i Δ_i = 0`, because the two `√r_i` factors multiply into the exact mass weight `r_i` that balances the cloud at zero!
>
> Because `(√r)(√c)^T` and `Z_flat` are **orthogonal on BOTH the left and the right** (and `σ_1 = 1` is the largest singular value for nonnegative unit-sum `Ṽ`), SVD **cannot mix them**:
> - **Singular component 1** is locked to `(s_1 = √r, σ_1 = 1, r_1 = √c)`.
> - **Singular components `2..k`** come purely from `Z_flat`: right singular vectors `R_{2..k}` lie **100% flat inside the stretched row simplex**, and left singular vectors `S_{2..k}` lie **100% flat inside the stretched column simplex**.
>
> #### 3. Returning to the Flat Planes After SVD
> Because `√r_i` slid row `i` radially off the plane during SVD fitting (to balance the cloud with weight `r_i`), projecting the **un-slid** stretched profiles `V_ss D_c^{-1/2}` onto `R_{1..k}` (i.e., `V_ss Ψ^T`, or equivalently dividing `S_{1..k}` by `√r_i` to form `Φ`) undoes that radial slide and puts every row back on the flat simplex plane (with 1st coordinate `= 1`), and symmetrically `Φ V_fs` puts every column back on its flat simplex plane.
>
> **One-Sentence Version:**
> *"From either view, one `√` factor stretches the axes to restore the `90°` right angle, and the other `√` factor weights each dot by its total so the cloud balances at zero — and algebraically, both views collapse into the exact same matrix `Z = D_r^{-1/2} Ṽ D_c^{-1/2}`."*

---

### Exchange 2

**User question:**
> "Use 'Row-profile view' to explain what does stretch do and what does slide do with more detail."

**Lead response (to audit):**
> In the **row-profile view**, each row `i` (a task or a gene) is a point in `n`-dimensional column space (e.g., 3D performer space or `n`-D sample space). Starting from the row-normalized simplex `V_ss = D_r^{-1} Ṽ`, forming `Z = D_r^{+1/2} (V_ss D_c^{-1/2})` does **two distinct geometric moves** in sequence — **stretch**, then **slide** — and then **un-slides** after SVD.
>
> #### Starting Point: Row-Normalized Profiles (`V_ss = D_r^{-1} Ṽ`)
> Row `i` is the profile vector `p_i = Ṽ_{i,*} / r_i`, with entries summing to 1 (`p_i · 1 = 1`).
> - Every row sits on the flat plane `{ x : x · 1 = 1 }`.
> - Its **mass-weighted center** is `∑_i r_i p_i = c` (the column totals).
> - Because `c` is unequal, `0 → c` does **not** line up with the plane's normal `1`, so it meets the plane at an oblique angle.
>
> #### Move 1 — STRETCH (`U = V_ss D_c^{-1/2}`): Change the Coordinate Axes
> Multiply on the **right** by `D_c^{-1/2}`, which divides coordinate `j` of **every** point by `√c_j`: `u_{ij} = p_{ij} / √c_j`.
> - Stretches rare columns outward more than common columns (turns Euclidean distance into chi-square distance: `‖u_i − u_i'‖^2 = ∑_j (p_{ij} − p_{i'j})^2 / c_j`).
> - Keeps all points on one flat plane — just tilted: `u_i · √c = 1`, perpendicular normal is now unit vector `√c`.
> - Aligns `0 → center` with that normal (`90°`): `∑_i r_i u_i = c D_c^{-1/2} = √c`, splitting every point into `u_i = √c + Δ_i` (`Δ_i · √c = 0`, `∑_i r_i Δ_i = 0`).
> - **Why stretching alone is NOT enough for SVD:** every row of `U` still carries equal weight `1` in ordinary SVD (because `V_ss` divided `r_i` out!). Its *unweighted* average `(1/m) ∑_i Δ_i ≠ 0`, so plain SVD of `U` tilts its 1st singular vector **away** from `√c` and mixes the center with the simplex plane.
>
> #### Move 2 — SLIDE (`Z = D_r^{+1/2} U`): Pull Each Point Along Its Own Ray
> Multiply on the **left** by `D_r^{+1/2}`, multiplying the **entire vector `u_i`** by scalar `√r_i` (`0 < √r_i < 1`): `z_i = √r_i · u_i = (√r_i) √c + (√r_i) Δ_i`.
> - Slides point `i` radially inward along its ray from the origin (high-total rows stay farther out; low-total rows slide close to `0`).
> - Takes points OFF the single flat plane — deliberately, only during SVD: `z_i · √c = √r_i`, so each point hovers on its own parallel slice at height `√r_i`, with in-plane offset `√r_i Δ_i` (back inside a stretched cone).
> - Gives row `i` exact squared-error weight `r_i` in SVD: `∑_i ‖z_i − ẑ_i‖^2 = ∑_i (√r_i)^2 ‖u_i − û_i‖^2 = ∑_i r_i ‖u_i − û_i‖^2`.
> - Locks `√c` as SVD's exact 1st right singular vector: `∑_i (height_i) · (flat_i) = ∑_i (√r_i) · (√r_i Δ_i) = ∑_i r_i Δ_i = 0`. This is why the slide MUST be `√r_i` (not `r_i` or `1`): the two `√r_i` factors multiply into `r_i`, zeroing height-vs-plane covariance so SVD locks `r_1 = √c` (`σ_1 = 1`) and forces `R_{2..k}` to lie 100% flat inside the stretched simplex plane.
>
> #### Move 3 — UN-SLIDE After SVD (Back onto the Flat Plane)
> Project un-slid `U = V_ss D_c^{-1/2}` onto `R_{1..k}` (i.e., `V_ss Ψ^T`):
> - Coordinate 1 (`u_i · √c`) equals `1` for every row (back on the single flat plane!).
> - Coordinates `2..k` (`u_i R_{2..k}^T`) are the exact `(k−1)`-D CA principal coordinates inside that flat simplex.

---

## 3. Questions for the Committee

1. **Mathematical accuracy & missing caveats:**
   - Check every claim, equation, and geometric statement across Exchanges 1 and 2. Are there any subtle errors, overstatements, or missing assumptions?
   - Specifically check:
     - Uniqueness / simplicity of `σ_1 = 1` (e.g., connected support / bipartite irreducibility vs. disconnected blocks).
     - The claim that `∑_i ‖z_i − ẑ_i‖^2 = ∑_i r_i ‖u_i − û_i‖^2`: is `ẑ_i = √r_i û_i` exact for any fitted `Ẑ` (and how does rank-`k` truncation behave with `u_i · √c = 1` preserved when the leading rank-1 component `(√r)(√c)^T` is retained)?
     - The claim that plain SVD of `U` fails "when row totals `r_i` are unequal" (can `(1/m) ∑_i Δ_i = 0` still happen accidentally or only when the unweighted mean coincides with `√c`?) and the phrasing "why the slide MUST be `√r_i`" (is it unique up to a global scalar constant, assuming fixed profile weights `r_i`?).
     - The "un-slide" step: clarify the exact distinction between projecting `U = V_ss D_c^{-1/2}` onto `R_{1..k}` (`V_ss Ψ^T = F_prin`, principal coordinates!) vs. dividing `S_{1..k}` by `√r_i` (`Φ = S_{1..k} D_r^{-1/2}`, standard coordinates!) — did Exchange 1 §3 blur `Φ` (standard) with `V_ss Ψ^T` (principal)?!
     - Any conflation between the ambient `(n-1)`-simplex (`u · √c = 1`) and the low-rank `(k-1)`-simplex inside it (for `n > k`).
2. **Critique of the "Stretch → Slide → Un-Slide" pedagogical framing:**
   - Is framing `D_r^{+1/2}` as a radial "slide off the plane" helpful or potentially confusing for biologists/bioinformaticians (especially after they just worked hard to get points *onto* a flat plane)?
3. **More intuitive explanation(s) (specifically requested by the user):**
   - Do you have an even cleaner, more intuitive geometric or physical explanation of why `Z = D_r^{-1/2} Ṽ D_c^{-1/2}` simultaneously links both normalizations and keeps both first singular vectors perpendicular to their planes — tailored to a 25–30 min lab talk for mostly biologists with some bioinformaticians?
   - For instance: weighted PCA of points with physical **masses `r_i`** sitting *directly on* the flat stretched plane (never leaving the plane visually, using `√r_i` only as an algebraic trick to feed weighted PCA into an ordinary unweighted SVD), vs. centered residual SVD `Z − (√r)(√c)^T`, vs. the geometric mean `Z_{ij} = √((V_ss)_{ij}(V_fs)_{ij})`, vs. something else?

## 4. Required Output

Return a concise, structured review covering Questions 1–3:
- **Verdict** on mathematical soundness of Exchanges 1 and 2, with exact corrections for any flaws or blurs.
- **Assessment** of the "stretch → slide → un-slide" framing.
- **Your best intuitive explanation** (concrete enough to use directly on 1–2 slides for biologists + bioinformaticians).

This is analysis only. Do NOT edit, create, or delete any files. Do NOT write code.
