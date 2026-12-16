# Committee Review: User Sketch, "Weight" Intuition, and Next-Step Bridge (CA → GDS)

- **Recipients:** Committee — Claude Opus 5.5 (`high`, profile `Advisor - Claude`) and Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with user model override `codex/gpt-6.3-astra`).
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_f1fc0452fbbda285`
- **Role:** Read-only committee analysis. Do NOT run any experiments, scripts, or computations. Do NOT edit, create, or delete any files. Do NOT write code.

## 1. Context & Files to Inspect (Read-Only)

This follows directly on `artifact/handoff/20261215-2139_committee_ca_geometry_review_response.md` (your prior unanimous consensus). The user is preparing a 25–30 min lab talk (*"From Correspondence Analysis to Deconvolution"*) for mostly biologists with some bioinformaticians.

Please inspect (read-only):
1. **User's hand-drawn sketch:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/out/slides_261216/user_sketch_aligned_normal.jpg`
   *(Shows `old simplex` [blue dashed triangle], `new simplex` [purple solid outer triangle stretched to `1/√c_j`], `old normal`, `old center`, and `aligned normal & center` sitting halfway between them and hitting `new simplex` at `90°`.)*
2. **Canonical notation (if needed):** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/README.md` (lines 90–115).
3. **Prior committee record (if needed):** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/artifact/handoff/20261215-2139_committee_ca_geometry_review_response.md`.

---

## 2. Summary of Our Discussion Since the Last Committee

1. **User's question on `V_ss D_c^{-1/2}` staying on a plane:**
   - The user correctly noticed that `U = V_ss D_c^{-1/2}` is **not** row sum-to-one (`u + v + w ≠ 1`), and asked why points still lie on a plane.
   - **Lead's explanation:** Starting from `1·x + 1·y + 1·z = 1` and substituting `x = √c_1 u, y = √c_2 v, z = √c_3 w` gives the linear equation `√c_1 u + √c_2 v + √c_3 w = 1` — still a flat plane (axis stretching is linear: tilts a plane, never curves it), with unequal axis intercepts `(1/√c_1, 0, 0)`, `(0, 1/√c_2, 0)`, `(0, 0, 1/√c_3)` and perpendicular normal vector **`√c`** (matching the new weighted center `c D_c^{-1/2} = √c`).

2. **User's question on plotting both triangles in the original `(W, H, J)` axes ("meet halfway"):**
   - The user first drew the stretched triangle with `1/√c` inside `1` on `W` and wrote *"now center align w/ (1,1,1)"*.
   - **Lead's correction:**
     - Since `0 < c_j < 1`, `1/√c_j > 1` on **every** axis (rare column stretches *farthest* out, common column stretches *least*).
     - The center does **not** move to `(1, 1, 1)`:
       - `÷ 1` (`V_ss`): center = `c`, plane normal = `1` (tilted).
       - `÷ c` (`V_ss D_c^{-1}`): center = `1`, plane normal = `c` (overshot — they just swapped!).
       - `÷ √c` (`V_ss D_c^{-1/2}`): center = `√c`, plane normal = `√c` (**meet halfway → `90°`**).
   - The user then drew the revised sketch (`out/slides_261216/user_sketch_aligned_normal.jpg`).
   - **Lead's review of the sketch:** Confirmed conceptually correct, with two graphic-polish notes: (a) make sure the axis with the *smallest* `c_j` stretches *farthest* out so the plane's normal tilts *toward* `old center` (e.g., in `housetasks`, `H = 0.26` stretches to `1.98` vs `W = 0.40` to `1.58`, tilting the normal toward `W`); (b) add subscripts `1/√c_W, 1/√c_H, 1/√c_J`, end `old center` on the dashed triangle (`c · 1 = 1`), and end `√c` on the solid outer triangle (`√c · √c = 1`) with a `90°` square.

3. **User's follow-up request ("I still don't get the 'weight' intuition"):**
   The user asked for a clearer explanation of the **"weight" intuition**, and then to send the discussion, sketch, and explanation to this committee — asking you especially to **report a better explanation of the next step if you have one**.

---

## 3. Lead's New Explanation of the "Weight" Intuition (Under Review)

> ### Why You Still Need Weights `r_i` Even After Your Sketch Gives a `90°` Plane
>
> Your sketch (`U = V_ss D_c^{-1/2}`) has every dot sitting on the tilted flat plane where `0 → √c` meets the plane at `90°`. So a totally fair question is: **"Why can't I just run ordinary SVD on `U` right now? Why do weights `r_i` matter?"**
>
> #### 1. Concrete 2-Row Example: Row Normalization Erased the Row Totals, Yet `c` Depended on Them!
> Suppose you have just 2 tasks across 2 performers (`Wife`, `Husband`):
> - **Laundry:** `90` Wife, `10` Husband → total = `100` (`r_1 = 10/11 ≈ 91%`) → row profile `p_1 = (0.90, 0.10)`.
> - **Repairs:** `1` Wife, `9` Husband → total = `10` (`r_2 = 1/11 ≈ 9%`) → row profile `p_2 = (0.10, 0.90)`.
>
> Now compare **two different centers** of those two dots on `x + y = 1`:
> - **True column marginal `c`:** Wife total = `91/110 = 82.7%`, Husband = `19/110 = 17.3%` → **`c = (0.827, 0.173)`**, sitting **10× closer to Laundry** than to Repairs, because Laundry had 10× more counts!
> - **Unweighted average of the two normalized dots:** `((0.90, 0.10) + (0.10, 0.90)) / 2 = (0.50, 0.50)` — dead in the middle!
>
> When you formed `V_ss` (rows sum to 1), Laundry (`100` counts) and Repairs (`10` counts) turned into **two equal-looking dots** — row normalization threw away that Laundry was 10× bigger!
>
> Now look at your stretched plane (`U = V_ss D_c^{-1/2}`):
> - The `90°` arrow `√c` still points to the spot **10× closer to Laundry** (`Δ_2 = −10 · Δ_1`).
> - If you treat both dots as **equal weight `1`** (ordinary SVD on `U`), the cloud is **lopsided around `√c`**: Repairs sits 10× farther away on one side with the same weight (`1·(+d) + 1·(−10d) = −9d ≠ 0`). Ordinary SVD does **not** think `√c` is the center — it tilts Axis 1 *away* from `√c` toward the unweighted middle!
> - If you give each dot **back its true row total `r_i`** (Laundry weight `10/11`, Repairs weight `1/11`), the torque cancels exactly: **`(10/11)(+d) + (1/11)(−10d) = 0`**. Now the plane genuinely balances at the `90°` arrow tip `√c`!
>
> #### 2. Biological Intuition: Weights Remember Read Counts (Noise Protection)
> In bulk RNA-seq:
> - Gene 1 has `10,000` reads (clean marker gene, large `r_1`).
> - Gene 2 has `10` noisy reads (low-expression gene, tiny `r_2`).
>
> After row normalization (`V_ss`), both genes sum to `1` — they look identical in size. Weighting each dot by `r_i` when fitting the plane (`∑_i r_i ‖u_i − û_i‖^2`) tells SVD: *"anchor the plane to the 10,000-read genes, not to a 10-read noisy outlier!"* (Contrast with uniform Sinkhorn, which forces every gene to have equal weight `1/m`.)
>
> #### 3. How Ordinary SVD Applies Weight `r_i` — And Why Both Views Collapse to One Matrix `Z`
> Ordinary SVD minimizes unweighted squared error `∑_i ‖x_i − x̂_i‖^2`. To give row `i` squared-error weight `r_i`, you multiply row `i` by `√r_i` (since `(√r_i)^2 = r_i`):
> - Handing `Z = D_r^{+1/2} U` to ordinary SVD minimizes `‖Z − Ẑ‖_F^2 = ∑_i r_i ‖u_i − û_i‖^2` (with `û_i = ẑ_i / √r_i`).
> - Substitute `U = D_r^{-1} Ṽ D_c^{-1/2}`: the two `r` powers partially cancel (`D_r^{+1/2} · D_r^{-1} = D_r^{-1/2}`), yielding **`Z = D_r^{-1/2} Ṽ D_c^{-1/2}`**.
> - Because `Z` is completely symmetric in `r` and `c`, the **exact same matrix `Z`** simultaneously represents the weighted, stretched column-profile plate (`(D_r^{-1/2} V_fs) D_c^{+1/2}`) — so **one SVD of `Z`** keeps `(√r, 1, √c)` as its leading singular pair (`σ_1 = 1`, unique up to sign under connected support) and extracts flat weighted spread directions `R_{2..k}` and `S_{2..k}` for **both** plates at once.

---

## 4. Questions for the Committee

1. **Review of the user's sketch (`out/slides_261216/user_sketch_aligned_normal.jpg`) and our `÷ 1 / ÷ c / ÷ √c` + plane-equation explanations:**
   - Is every geometric and algebraic claim accurate? Any hidden pitfalls in the user's sketch or the Lead's notes on it (e.g., direction of tilt, endpoint lengths, `old normal` vs `old center` geometry)?
2. **Review of the Lead's new 3-part "weight" explanation (Section 3):**
   - Is the math airtight (including the 2-row `90/10` vs `1/9` example)?
   - Does it genuinely fix the user's confusion about "weight", or is there an even simpler way to explain **what weight means** without jumping too fast into squared-error formulas?
3. **Better explanation of the NEXT STEP (explicitly requested by the user):**
   - Once the audience understands (a) the user's sketch (`old simplex → stretched new simplex` with `90°` normal `√c`) and (b) why dots carry weights `r_i` → one SVD of `Z`, **what is the clearest, most intuitive explanation of the NEXT STEP** for a mixed biologist + bioinformatician audience?
   - Specifically: how do we explain cleanly (without losing biologists or misstating math):
     - Going from the `3D` / `(n−1)D` ambient stretched plate (where `n` is the number of samples, e.g., `n = 100`) down to the **`(k−1)`-D flat mixture plane** (`k = 3` cell types) using SVD components `2..k` (`R_{2..k}`, `S_{2..k}`)?
     - Plotting both views (`V_ss Ψ^T = Φ^T Σ_k` and `Φ V_fs = Σ_k Ψ`) — and what changes when going from **classical CA** (stops at the 2D planes) to **Generalized DualSimplex** (finds the `k` hidden cell-type corners `(Ω, X)` jointly via `Ω M X = Σ_k`, for *any* feasible target totals `(r, c)` chosen via Sinkhorn)?

## 5. Required Output

Return a concise, structured response covering Questions 1–3:
- **Checks / fixes** on the sketch, the `÷ 1 / ÷ c / ÷ √c` table, and the Lead's weight explanation.
- **Your best, most intuitive explanation of the NEXT STEP** (from `Z` / SVD → two flat `(k−1)`-D plates → GDS corner-finding `Ω M X = Σ_k` and Sinkhorn target totals `(r, c)`), concrete enough to drop onto 2–3 slides for biologists + bioinformaticians.

This is analysis only. Do NOT edit, create, or delete any files. Do NOT write code.
