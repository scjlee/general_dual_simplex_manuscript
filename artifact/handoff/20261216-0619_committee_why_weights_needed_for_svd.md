# Committee Discussion: Why Are Weights Still Needed for a Clear SVD in CA?

- **Recipients:** Committee — Claude Opus 5.5 (`high`, profile `Advisor - Claude`) and Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with user model override `codex/gpt-6.3-astra`).
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_f1fc0452fbbda285`
- **Role:** Read-only committee analysis. Do NOT run any experiments, scripts, or computations. Do NOT edit, create, or delete any files. Do NOT write code.

---

## 1. The User's Sticking Point (Context)

The user is preparing a 25–30 min lab talk (*"From Correspondence Analysis to Deconvolution"*) using the 3D step-by-step CA geometry schematics (`figure/extra/ca_geometry/fig0_cone.png` .. `fig4_weighted.png`).

Here is what the user **already understands**:
- Step 1 (`fig0`–`fig1`): Raw joint probabilities $\widetilde{V}$ sit inside a cone below the unit simplex.
- Step 2 (`fig2`): Dividing each row by its row total $r_i$ pushes every dot onto the flat unit simplex ($V_{\text{ss}}$), whose normal `(1, 1, 1)` does not align with the center of mass $\mathbf{c}$.
- Step 3 (`fig3`): Stretching each column axis by $1/\sqrt{c_j}$ ($U = V_{\text{ss}} D_c^{-1/2}$) tilts the flat simplex so its perpendicular normal meets the center of mass at $\sqrt{\mathbf{c}}$ (`90°`).

Here is where the user is **still genuinely stuck**:
> **"I still don't understand why weight is still needed for a clear SVD for CA. Please discuss with committee to come up with a explanation."**

Previously, the Lead explained this via:
- The matrix expansion $\sum_i w_i \mathbf{u}_i \mathbf{u}_i^T = \mathbf{m}\mathbf{m}^T + \text{cross terms} + \sum_i w_i \boldsymbol{\delta}_i \boldsymbol{\delta}_i^T$ (with $\mathbf{u}_i = \mathbf{m} + \boldsymbol{\delta}_i$),
- Seesaw torque / stack of beads, and
- Squared-error weighting ($\|Z - \hat{Z}\|_F^2 = \sum_i r_i \|\mathbf{u}_i - \hat{\mathbf{u}}_i\|^2$).

Those still did **not** give the user the genuine "aha!" moment!

---

## 2. Lead's Root-Cause Diagnosis & Candidate New Intuition (To Critique & Improve)

### Suspected root cause of the mental block
When a visual thinker looks at `fig3_stretched.png` ($U = V_{\text{ss}} D_c^{-1/2}$):
- Every dot ALREADY lies on one flat triangle perpendicular to $\sqrt{\mathbf{c}}$ (at distance `1` from the origin).
- So intuitively it feels like: *"The plane is ALREADY flat and at `90°` to `√c`! Why wouldn't ordinary SVD of those dots automatically return `√c` as Axis 1 and the flat triangle as Axes 2–3? Why does SVD care about dot weights at all?!"*

### Candidate intuition: "Flat ceiling at height `y = 1` + a stick pinned at the origin `(0, 0)`"
1. **What uncentered SVD actually does (the missing mental model):**
   - Uncentered SVD does **not** "see" a flat plane and return its geometric normal!
   - Instead, SVD pins a **straight stick at the origin `(0, 0)`** and rotates it to pass as close as possible to the **dots themselves** (minimizing squared perpendicular distance from the dots to the stick, equivalently maximizing $\sum_i (\mathbf{u}_i \cdot \mathbf{v})^2$).
2. **Tilt your head so `fig3`'s stretched plane is a flat horizontal ceiling at height `y = 1` above the origin `(0, 0)`:**
   - The `90°` arrow $\sqrt{\mathbf{c}}$ points **straight UP** to `(0, 1)`.
   - Take the 2-row `100`-vs-`10` toy (`Task A = [90, 10]`, `Task B = [1, 9]`):
     - **Task A** (100 counts, `r_A = 100/110`) sits just left of the normal: `(x = −0.19, y = 1)`.
     - **Task B** (10 counts, `r_B = 10/110`) sits 10× farther right: `(x = +1.92, y = 1)` (at `62.5°` from vertical).
   - **If you IGNORE weights (1 dot at `−0.19`, 1 dot at `+1.92`):**
     The stick pinned at `(0, 0)` sees one close dot and one far-right dot — so it **tips `58.3°` to the right** (nearly pointing at the 10-count dot!) instead of pointing straight UP! And because SVD forces Axis 2 to be `90°` to Axis 1, **Axis 2 cuts diagonally across the ceiling** instead of lying flat along it!
   - **If you INCLUDE weights (`100` beads stacked at `−0.19`, `10` beads stacked at `+1.92`):**
     Now tilting the stick right to get closer to 10 far beads moves it away from **100** beads on the left! Because `100 × (−0.1924) + 10 × (+1.9239) = 0`, the stick's sideways pull cancels **exactly** when pointing **straight UP `(0, 1)`** (and because all counts are nonnegative, horizontal spread `σ₂² = 0.370 < 1`, so straight UP is strictly the best fit!).
   - **Result:** Weighting pins SVD Axis 1 straight UP onto `√c`, which forces Axis 2 (and Axes `2..k` in general) to lie **strictly flat inside the ceiling (stretched simplex)**!
3. **Also address two natural follow-up confusions:**
   - *"Wait — what if I just subtract the mean (unweighted PCA) instead of pinning the stick at the origin?"*
     1. Unweighted PCA in `n = 100`-sample RNA-seq still lets noisy low-count outliers tilt the fitted 2D sheet inside the 99-D ceiling; AND
     2. Only **row mass `r_i` + column stretch `1/√c_j`** produces the single symmetric matrix $Z = D_r^{-1/2}\widetilde{V}D_c^{-1/2}$ that couples **both** the gene plane and the sample plane inside one SVD (which DualSimplex needs!).
   - *"Why did `fig3` of `housetasks` look fine without weights?"*
     Because 3-col `housetasks` has nearly uniform task counts (so unweighted SVD tilts only `0.72°`!) AND only `n = 3` columns (so there's no dimension reduction from 99-D to 2-D). In `100`-sample RNA-seq (with 1,000× gene expression range), skipping weights breaks both!

---

## 3. Questions for the Committee

1. **Diagnose the confusion:** Why do you think previous explanations (cross-moment algebra, seesaw torque, squared error) didn't make "why weights are needed for a clear SVD" click for the user? What exact misconception are we trying to dissolve?
2. **Audit & improve the Lead's "ceiling at `y = 1` + stick pinned at `(0, 0)`" explanation:**
   - Is every step mathematically airtight (including why straight UP is a maximum rather than a minimum/saddle, i.e., `σ₂ ≤ 1` from nonnegativity)?
   - Does it genuinely solve the user's confusion in plain language — or is there an **even simpler / sharper** analogy, visual picture, or step-by-step mental model?
3. **Craft the clearest possible explanation for the user** (aimed first at giving the *user* 100% crystal-clear intuition, and second at a 20-second spoken version they can use in their talk if someone asks).

Return a concise, deeply intuitive, mathematically airtight consensus proposal.

This is analysis only. Do NOT edit, create, or delete any files. Do NOT write code. Do NOT run any experiments.
