# Committee review — Claude Opus 5.5

Agent `16b94b49-51da-46b5-86db-4884f3225bef`. The author summarized the saved coordinates for the size comparison below. No panels or data were regenerated.

# Independent review of the plan for 2C, 2D and 2E

**Verdict:** The plan works, with one required correction each.

- **C:** Draw it in projected coordinates. Axis 1 piercing the triangle is generally wrong against raw sample or feature axes.
- **D:** Keep Uniform and Expression. Replace the Random plots with an "any feasible sums" slot.
- **E:** Restart at `V_obs` and offer a choice of scaling, not only target sums.

I agree with most of the Lead critique. I differ on which nonuniform case to keep in D, and I add a stronger reason for C's coordinate frame.

## Panel C (Step 3.5)

### Mathematical requirements

1. **The raw-axis version is the uniform-sums picture.**
   - In raw profile space, the normal `1` through the origin meets the unit-sum hyperplane at `1/n`. With unequal sums, that point need not lie in the triangle, or even in its plane when `n > k`.
   - Kleverov 2e avoids this because uniform sums make `1/n` the average profile.
   - In projected coordinates, axis 1 always lands inside the triangle, at the sum-weighted mean of the points: `Σᵢ rᵢ (V_ss Ψᵀ)ᵢ / T = (1/√T, 0, 0)`. The sample side is the same with `c`.
2. **Projected and weighted space show the same shape.** In the noiseless case, `V_ss Ψᵀ = (V_ss D_c^{-1/2}) Rᵀ`, and the rows of `V_ss D_c^{-1/2}` lie in the span of the orthonormal rows of `R`. `fig4_weighted.png` is therefore a valid style source. However, its axes are sample axes stretched by `1/√c`, so do not copy its "Sample 1–3" labels. For `n > 3` those axes do not lie in the drawn 3D space.
3. **Sketch corrections:**
   - `w̃₃ = D_r Φ ω₃` (and `w̃₂`) needs `Φᵀ`; `w̃₁` already has it.
   - The left axes should be `ψ`, not `φ`.
   - The top-left corner appears to be labelled `h̃₂` but paired with `x₃`.
   - In projected coordinates the corners are `x_j` and `ω_j`, not `h̃_j` and `w̃_j`.

### Drawable design (about 180 × 45 mm, two views, no central equation box)

- **Camera, same for both views.** Screen directions (right, up) per unit are:
  - axis 1: `(0.77, 0.22)`
  - axis 2: `(0.64, −0.26)`
  - axis 3: `(0, 0.94)`

  This is a true orthographic view of three perpendicular axes.
- **Axis 1:** one heavy arrow from `0` to the plane, ending in a diamond with a small right-angle mark. Label it `ψ₁` on the left and `φ₁` on the right.
- **Axes 2 and 3:** thin arrows starting at the diamond and lying in the plane. The diamond is then the origin of D's plots, which links C to D. Mark `(0, 0)` with the same small diamond in D.
- **Triangle:** light orange (features) or light blue (samples) with a dashed outline, 25–40 equal-size dots, and three faint dashed rays from `0` to the corners. Make the two triangles visibly different shapes.
- **Text:**
  - left: "Features" with `V_ss Ψᵀ`
  - right: "Samples" with `Φ V_fs`
  - once, between them: "Same first coordinate for every point"
- **Drop:** sample and feature axes, gene callouts, mass-scaled dots, the `√c` label, column-vector glyphs and reconstruction formulas.
- **Caption:** noiseless `k = 3` schematic; first coordinate `1/√T`; not to scale along axis 1. Say "first projection direction", not "first basis vector".

Two views are an editorial choice, but I support them. "Dual" is the message, and D is paired.

## Panel D (Steps 4–5)

### Two or three cases

**The archived Random case adds almost nothing visually.** I compared the saved coordinates, taking the largest shift of any point from Uniform:

| Case | Feature plot | Sample plot |
|---|---|---|
| Expression | 4.2% of plot width (about 0.8 mm) | 8.9% (about 1.7 mm) |
| Random | 1.2% (about 0.2 mm) | 1.1% (about 0.2 mm) |

Source: `figure/fig2/backup_20261218/panelC/coordinates.csv`, commit `3a434f8eba7fca2a5d2e31ce939b04efd6a75ea5`; 19.6 mm plots on the archived axis limits.

**Recommendation:**

- **Keep Uniform and Expression.** They pay off 2A directly: proportionality generally fails, yet both scalings give linked triangles. The data already exist.
- **Use the third slot for generality, without plots:** "Any feasible row and column sums `(r, c)` → Sinkhorn–Knopp → `Ṽ`".
- **Add a third computed case only if** its target sums are structured and visibly change the shape. That needs a new calculation and review.

### Required corrections

- **Move the Sinkhorn arrow.** Above all three cases, it implies that Expression needs Sinkhorn. Expression is only `V` divided by its total. The arrow belongs to Uniform and prescribed sums.
- **Remove "(classical CA)"** from the Expression heading, and change "marginals" and "totals" to "row and column sums".
- **Show the link once**, centred: `Ω M X = Σ`, with "for every positive scaling (noiseless)". The plots illustrate this; the one-line proof belongs in the text: `Ω M X = Φ W̃ M H̃ Ψᵀ = Φ Ṽ Ψᵀ = Σ`.
- **Say what stays fixed.** The `k` paired corners and the form of the link persist. So does each point's position type (corner, edge or interior), because positive scaling preserves the zeros of `W` and `H`. The values of `Ω`, `M`, `X` and `Σ` can change.
- **Keep "feasible"**, common axis limits within each space, and a common `T`.
- **Do not imply that C and D share data.** State in the caption that C is schematic and D is computed.

**Provenance:** the notes cite package commit `337174d` for D, while its `package_commit.txt` records checkout `43ce1b8` and loaded build `337174d`. The source archive has since been replaced (`todo.md`). The saved coordinates are usable, but do not claim D shows the same `V` as Fig. 1 until that is checked.

## Panel E (Step 6)

Suggested row:

`V_obs`, rank `k` → **Choose scaling** → **Marginal-weighted SVD** → **Fit linked corners** `Ω M X ≈ Σ` → **Reconstruct and undo scaling** → `Ŵ`, `Ĥ`

I checked these steps against the package source (v0.49.0, `69f2b577787720e0595f7cd17d2318c22e84a67e`):

- **"V + target totals" is too narrow.** `ScaleDSO` also offers expression scaling and rule-based scalings (Landa, homoskedastic, QVF) (`R/dso-scaling.R`). Show prescribed sums as one route.
- **Use `≈` for the fitted link.** QP only penalizes link error, and coordinate descent fits the link. Positivity and alignment reproduce the rank-`k` matrix exactly (`R/dso-optimization-post-processing.R`, `R/dso-optimization.R`). Even then, that matrix only approximates `V_obs`.
- **Do not label `Ŵ` and `Ĥ` nonnegative.** Several solvers penalize negative entries rather than forbid them.
- **Caption or Methods only:** removing empty rows and columns, the connected-support requirement, and how `M` is split between the factors.

## Simplifications that would lose the message

1. **Moving `Ω M X = Σ` entirely to the caption.** No current panel shows it. Without it, D is just pairs of triangles. In plain words: once one triangle's corners are known, the link fixes the other's, given `Σ` and the constant first coordinate.
2. **Showing only Uniform and one custom case.** This drops the answer to 2A's Expression branch.
3. **Dropping "feasible" or "noiseless".** Each would make a claim false.
4. **Cutting "Fit linked corners" from E.** The SVD finds the planes, not the corners.

Moving `W̃ = D_r Φᵀ Ω` and `H̃ = X Ψ D_c` to the caption or text loses nothing.

**Size (editorial):** A/B 54 mm, C 45, D about 50 and E about 20 total roughly 170 mm before gaps. The limit is 185 mm with a caption under 300 words. The archived five-panel caption is far longer than that.

## Evidence

- **Opened as images:** both user attachments, `figure2-cone-draft.png`, `fig4_weighted.png`, `figure2_A_simple.png` and `figure2_B_simple.png`.
- **Not opened:** the matching SVG masters, the full Kleverov paper (only the 2e crop) and the original simulation archive.
- **Not tested:** legibility at final print size. Parts of the handwriting in the sketch are ambiguous, so confirm the label corrections with the user.
- I ran only read-only summaries of saved coordinates. No files were changed and no experiments were run.
