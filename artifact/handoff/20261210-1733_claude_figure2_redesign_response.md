# Figure 2 redesign review response

Reviewer: Claude, profile=Advisor - Claude. Reviewed the chart proof from
`out/fig2-redesign/final.svg` before the label revisions.

**Verdict: approve with minor revisions.** The mathematics and the plotted data are correct. I found no errors in the formulas, the panel C data or how the SVG draws them. Three wording changes from the user's draft alter what the figure claims, so the user should approve them before promotion. I edited nothing in the repository.

**What I checked independently.** I used the extract and my own Sinkhorn scaling, not the package's `sinkhorn_prescribed`.

- **Factor recovery:** the pure 3×3 block of V is diagonal (35.92 on the diagonal). W̃ and H̃ come straight from the pure columns and rows, and W̃MH̃ reproduces Ṽ to within 7e-20 for all three marginals.
- **Normalisation and rank:** for all three marginals, σ₁ = 1 and σ₄ ≤ 4e-16. The first coordinate equals 1 for every point (spread ≤ 2e-15), and M has off-diagonal entries ≤ 1.3e-15 and trace 1.
- **Vertices:** X = H̃Ψᵀ and Ω = ΦW̃ hold to ≤ 7e-16, and the link ΩMX = Σₖ holds to ≤ 1.1e-15. The Expression vertices match the archive's `misc$true_vertices` (project.log: 1.5e-15).
- **Containment:** every feature and sample point lies inside its triangle in all six plots. The smallest barycentric weight is −1.5e-16, which is zero within rounding.
- **CSV:** my recomputed coordinates match `figure/fig2/panelC/coordinates.csv` up to axis sign. The largest gap is 3.3e-12 for Uniform, 1.1e-13 for Random and 1.7e-15 for Expression. Row ids line up, and the vertices are the `pure_feature1..3` and `pure_sample1..3` rows.
- **Random draws:** there is one `set.seed(1)`, then `runif(m, 0.1, 1.1)` for rows, then `runif(n, …)` for columns, each normalised. R evaluates `list(r=, c=)` in order, and my rerun reproduces these draws.
- **SVG vs CSV:** all 15,996 panel C circles sit at the generator's formula positions to within 5e-5 mm (4-decimal rounding). No ids are extra or missing, and panel C has no transforms. Each simplex space shares one square scale across the three marginals, so shapes are not distorted.
- **Regeneration:** rerunning `make_fig2.py` to a temporary path gives a file byte-identical to `out/fig2-redesign/final.svg`, which is also identical to `figure/fig2/figure2.svg`.
- **Axes and labels:** ψ₂/ψ₃ for feature points (V_ssΨᵀ) and φ₂/φ₃ for sample points (ΦV_fs) are correct. In the first column of X every entry is 1, and in the first row of Ω every entry is 1, which is correct. ΦṼΨᵀ = Σₖ is correct.

**Findings**

1. **Important – Panel A box no longer says what the draft said** (`figure/fig2/make_fig2.py:254-255`). The draft reads "For all m-by-n non-negative data V: V/ΣV = Ṽ = W̃MH̃; ΣṼ = 1". The artwork reads "Noiseless non-negative factorization Ṽ = V/T = W̃MH̃ (T = ∑ᵢⱼ Vᵢⱼ)". The new wording is more accurate: a low-rank W̃MH̃ exists only when V has such a factorisation, so "for all data" overclaims. It still changes a scientific claim, and "ΣṼ = 1" was dropped. The user must approve.
2. **Important – Panel D "Marginal choice" changed from (a, b) to (r, c)** (`make_fig2.py:380`). The new version matches README notation, where a and b are the scaling factors and r and c the chosen marginals. It departs from the draft, so tell the user.
3. **Minor – "(r, c)" dropped from the Random heading** (`make_fig2.py:351`). The draft has "Random marginals (r, c)". The caption should state the rule: U(0.1, 1.1) draws, normalised, `set.seed(1)`, rows first.
4. **Minor – package provenance is unclear** (`figure/fig2/panelC/package_commit.txt:1,4`). The checkout HEAD is 43ce1b8…, but the loaded build commit is 337174d…. The extraction used `/tmp/gds-mul-review-library`, and the commit that generated the archive is unknown. The plotted numbers do not depend on the package's Sinkhorn, since my independent version agrees to ≤ 3.3e-12. Still, the record should name which build supplied `sinkhorn_prescribed`. The caption should call panel C illustrative simulated data and cite the archive SHA-256 (eea9198b…).
5. **Minor – Uniform and Random are nearly identical.** The largest point difference between them is 0.024 in the feature plot and 0.009 in the sample plot. Against Expression it is 0.069 and 0.061. Readers may see no effect of the marginals. That fits "the structure is preserved", but the user should decide whether to draw more varied random marginals or to state the difference in the caption. The scaling is strong even so: Uniform row factors span a 5.4×10⁴ ratio and Random row factors a 2.3×10⁵ ratio, all positive.
6. **Nit – Σₖ is not defined in README notation** (`make_fig2.py:285`). README writes Σ₁..ₖ,₁..ₖ. Define Σₖ in the caption.
7. **Nit – the panel A/B dots are a schematic.** They reuse the Y-shaped dots from Figure 1A, while the real panel C feature plots show a dense central cloud. The caption should say A and B are schematic.
8. **Nit – naming may confuse.** The figure's "Feature simplex" is README's "sample-space" V_ss. That is consistent: the simplex is named by its points and the space by its axes. One caption phrase would prevent confusion.
9. **Nit – misleading variable name** (`make_fig2.py:354`). In the `limits` comprehension, `kind` actually holds the simplex column. The code works, but it reads poorly.

**Open questions for the user**

- Accept the reworded panel A heading and the (r, c) label in panel D?
- Keep Random marginals that look almost like Uniform?

My scratch files are in `/tmp/fig2review/`: `check.R`, `svgcheck.py`, `svgcheck2.py`, `extra.R` and `regen_mine.svg`. That folder already held `a.png`, `b.png` and `c.png` from someone else, and I left them alone.
