# Committee review of Panel 2C and the Random comparison

Both reviewers opened all seven supplied visuals. Both support unweighted normalized profiles, a local perpendicular arrow, the shared scalar projection value beside each view, high-dimensional axis cues, ambient vertex names and the full center equation box. Both support keeping Random in D to show recognizability. These are recommendations for a future draft.

Lead clarification. In unweighted coordinates the normal through the origin meets the unit-sum hyperplane at the uniform profile, which can fall outside the simplex or even its affine span. A local normal avoids assuming that intersection. Redraw the schematic in normalized coordinates before labeling ambient vertices. The projected shapes need not match the ambient shapes. Use the row form of the left reconstruction or transpose both vector labels under the README column-vector convention. Archived source for the existing geometry is `figure/fig2/backup_20261218/cone_draft_data.json` and Panel C of `figure/fig2/backup_20261218/figure2-cone-draft.svg` at `3a434f8eba7fca2a5d2e31ce939b04efd6a75ea5`.

## Claude Opus 5.5 (e388976f-8a71-4560-b8ae-3aa955e8d61c)

**Verdict:** switch both views to unweighted profiles. Weighted axes make √c and √r the normals and the corners `x_jΨD_c^{1/2}`, which causes points 2–4. Keep the weighting in Panel B.

**Currently drawn**
- Each side has three axes and a √c/√T or √r/√T arrow from the origin. Ambient corners carry projected names.
- The headline reads "Same coordinate along each normal".

**Drawable solution**
1. **High dimension:** add a short grey fourth axis from the origin, up-left as in the sketch, labelled `sample n` / `feature m`, with "⋯" before it. The caption says three axes are drawn to scale and the fourth is symbolic.
2. **Space:** subtitle the views "Features: rows of `V_ss`" and "Samples: columns of `V_fs`". Remove both D^{-1/2} labels.
3. **Normal:** delete the origin arrow. Start a short arrow at a dot-free point inside each triangle, pointing away from the origin, with a right-angle mark.
   - Left label: `ψ₁ = (1/√T)(1,…,1)ᵀ`. Right label: `φ₁ = (1/√T)(1,…,1)ᵀ`.
   - Beside each: "first coordinate = 1/√T for every dot".
   - Caption: `V_ssψ₁ = (1/√T)1` and `φ₁ᵀV_fs = (1/√T)1ᵀ`, where ψ₁ and φ₁ are the first rows of Ψ and Φ written as columns, and T is the sum of `Ṽ`.
4. **Corners:** use `h̃_j = x_jΨD_c` (rows) and `w̃_j = D_rΦᵀω_j` (columns). From the SVG coordinates, all six should fit at 5–6 pt if "Features" and "Samples" move. If not, label corners `h̃_j` / `w̃_j` only; the box already has the matrix formulas.
5. **Headline:** delete it and keep the full equation box.

**Geometry constraints**
- Relabelling alone would be wrong. Multiply the left coordinates by √c and the right by √r, so each point sums to 1, then redraw the triangles and dots.
- Draw the normal as the projected (1,1,1) direction: the sum of the three projected unit-axis vectors. Project the right-angle mark the same way.
- Do not run the normal from the origin to the cloud's center. The perpendicular meets the plane at `1/n`, but the center of mass is `c/T`. They differ unless the sums are uniform.
- Omit the sketch's ψ₂, ψ₃, φ₂ and φ₃ arrows. With nonuniform sums they generally do not lie in these planes.

**2D: retain Random**

I previously advised dropping Random because it resembled Uniform. By the user's criterion, that resemblance is the point: both triangles remain recognizable in the archived pair.
- **Heading:** "Simplex structure remains recognizable under random feasible scaling".
- **Caption:** "One random draw, noiseless data. Corner coordinates, `M` and `Σ` generally change." Avoid "no difference" or "unchanged".
- The plots illustrate; the algebra supports the general link.
- Remove "classical CA". Apply Sinkhorn–Knopp to Uniform and Random, not Expression.

**Opened:** all seven requested images (2A, 2B and 2C simple, `fig4_weighted.png`, the cone draft, Kleverov 2e, the hand sketch) and the 2C SVG source.

**Unavailable or untested:** there is no unweighted render, so label fit and print legibility are untested. `make_fig2_simple.py` has no Panel C code, so the Lead must confirm the three-axis `c` and `r` before redrawing. I did not open the 2A/2B SVGs or the simulation archive.

## Gemini 4 Neon (8d188363-8326-433f-be73-d841b9f68595)

**Verdict.** Switch Panel 2C to **unweighted profiles** ($V_{\text{ss}}, V_{\text{fs}}$) with **local translated normals** and **constant-coordinate callouts**, keeping the tilted schematic views and full center box while dropping the headline. In Panel 2D, **retain the archived Random pair** under the user's recognizability criterion, avoiding any implication of identical geometry.

**What is drawn (`figure/fig2/figure2_C_simple.svg`):** The draft rigidly embeds the archived 2D projected triangles ($m=360, n=240, T=1$; `cone_draft_data.json`) onto tilted schematic 3-axis planes, draws origin-anchored normals $\sqrt{\mathbf{c}}/\sqrt{T}$ and $\sqrt{\mathbf{r}}/\sqrt{T}$ (nearly aligned with the drawn 3-axis diagonal), and mislabels ambient corners with projected symbols $x_j, \omega_j$.

**Unweighted vs. weighted axes:** Weighted axes ($V_{\text{ss}}D_c^{-1/2}$, $D_r^{-1/2}V_{\text{fs}}$) make $R_{1..k,\ast}, S_{1..k,\ast}$ true Euclidean orthogonal projections with origin-anchored unit normals meeting triangle interiors, but fail feedback (2)–(4): Panels A–B never introduce those spaces, $\sqrt{\mathbf{c}}/\sqrt{T}$ hides constancy, and corners are $\widetilde{H}D_c^{-1/2}, D_r^{-1/2}\widetilde{W}$—conflicting with $\widetilde{H}=X\Psi D_c$ and $\widetilde{W}=D_r\Phi^T\Omega$. Unweighted profiles resolve all five points:

1. **High-D axes:** Add a fourth axis from `0` (with `…`) labeled `Sample n` (left) and `Feature m` (right); narrow the center box slightly for clearance.
2. **Space labels:** Replace $V_{\text{ss}}D_c^{-1/2}$, $D_r^{-1/2}V_{\text{fs}}$ with `Features` ($V_{\text{ss}}$) and `Samples` ($V_{\text{fs}}$), matching Panel A.
3. **Normal, placement, projection (general $T>0$):** Remove origin-to-plane arrows (in unweighted space $\mathbf{1}_n/n$ misses the 2D triangle and has distance $1/\sqrt{n}\neq 1/\sqrt{T}$). Anchor a short outward **translated normal** with a right-angle mark on each triangle face: $\Psi_{1,\ast}^T=\mathbf{1}_n/\sqrt{T}$ (left) and $\Phi_{1,\ast}^T=\mathbf{1}_m/\sqrt{T}$ (right), strictly orthogonal to $\mathbf{1}^T\mathbf{u}=1$. Add projection callouts—$V_{\text{ss}}\Psi^T$: 1st coord. $=1/\sqrt{T}$ (left) and $\Phi V_{\text{fs}}$: 1st coord. $=1/\sqrt{T}$ (right)—distinguishing vector $\mathbf{1}_n/\sqrt{T}$ from scalar $1/\sqrt{T}$. Omit in-plane $\Psi_{2,3}, \Phi_{2,3}$ arrows (not tangent to unweighted planes).
4. **Corners:** Label ambient corners $\tilde{\mathbf{h}}_1^T=\mathbf{x}_1^T\Psi D_c$, $\tilde{\mathbf{h}}_2^T, \tilde{\mathbf{h}}_3^T$ (left) and $\tilde{\mathbf{w}}_1=D_r\Phi^T\boldsymbol{\omega}_1$, $\tilde{\mathbf{w}}_2, \tilde{\mathbf{w}}_3$ (right), exact for arbitrary $T>0$ (expand all three only if 5–7 pt fits). Caption this as a noiseless ($V=WH$; observed $V_{\text{obs}}$ perturbed) schematic whose faces show projected shapes rather than unweighted Euclidean distortion.
5. **Headline:** Delete `"Same coordinate along each normal"`; retain the full center box (all equations hold for arbitrary $T>0$).

**Panel 2D:** Under the recognizability criterion, retaining archived Random alongside Uniform and Expression works—showing simplex structure persists beyond a binary Uniform/Expression switch without new runs. Guardrails: state that vertices, masses, and shapes change with `(r, c)` while $\Omega MX=\Sigma$ holds (never "no difference"), decouple Expression from the Sinkhorn–Knopp arrow, drop `(classical CA)` and `_k`, and check 6-plot legibility at 5–7 pt.

**Opened visuals & limits:** Opened `figure/fig2/figure2_C_simple.png`, `figure/fig2/figure2_A_simple.png`, `figure/fig2/figure2_B_simple.png`, `figure/extra/rnaseq_gene_view/fig4_weighted.png`, `figure/fig2/backup_20261218/figure2-cone-draft.png`, and attachments `/home/paseo/.paseo/paseo-attachments/39914a3eb491270adc3cb2b178081c9c7090deae2704efdf811e8202020fcc98.png` and `/home/paseo/.paseo/paseo-attachments/b7d8b0ec9efc44980c3a84545f3f5730bf4b8656ad7e8ba747608c3d6c8e7ebd.png`. Unavailable: `figure2_C_simple.svg` generator, Panel D scripts/`/data/` archive, and print-size check.
