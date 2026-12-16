# Review response: Rajkó (2006) PDF verification edits

Reviewer: Codex (`codex/gpt-6.2-sol`, thinking `high`; `profile=Advisor - Codex`, mode `auto-review`).
Agent ID: `2d7e4c6a-d682-4707-b80a-421a868decdc` (archived after reading response).
Reviewed targets: `artifact/20261208_dual_simplex_trifactorization_literature.md` and `artifact/20261208_dual_simplex_trifactorization_literature.bib` (Rajkó 2006 PDF verification edits).

---

**Verdict: Minor revisions.** The uploaded PDF supports the central claim that Rajkó establishes reciprocal, singular-value-weighted polarity between the inner cone in each SVD space and the outer cone in the opposite space. Keep Rajkó as first-read #6 for the geometric result and pair it with Sawall et al. (2017) for the simultaneous construction of both Areas of Feasible Solutions. I checked the equations against the PDF and opened Figs. 2 and 3. The review was read-only. [Rajkó (2006)](https://doi.org/10.1002/cem.999), [Sawall et al. (2017), §§2–4](https://www.numerik.mathematik.uni-rostock.de/storages/uni-rostock/Alle_MNF/Mathe_Numerische_Mathematik/Papers/2017a2c.pdf)

**Findings, in priority order**

MD refers to `artifact/20261208_dual_simplex_trifactorization_literature.md`. Bib refers to `artifact/20261208_dual_simplex_trifactorization_literature.bib`.

1. **Distinguish inequalities from facets and state the rank assumption.** MD **31, 175** and Bib **376**. Rajkó’s Eqs. (4)–(9) are on p. 166, with the polarity argument concluding on p. 167. In the exact rank-`N` model the retained singular values are positive. Each row of `X = UD` defines a weighted half-space in `U`-space via Eq. (8), and each row of `Y = VD` does the same in `V`-space via Eq. (7). The hyperplane is the equality boundary. The intersection of those half-spaces is the weighted polar of the opposite conic hull, and bipolarity gives the reverse relation. The one-to-one correspondence is between **distinct extreme rays and facets**, or vertices and facets in proper affine slices. Redundant rows can give redundant inequalities or the same facet. In Eq. (9), Rajkó uses the nonnegative sign convention and the inverse-singular-value weighting `D⁻¹`.

2. **Separate bounds on component profiles from the feasible factorization set.** MD **63, 161, 173–176**. Rajkó’s normalized inner and outer polytopes bound the geometry of feasible components. Joint feasibility still requires one invertible `T` whose two factors in Eq. (3) are both nonnegative. Sawall et al. use the polygon duality to construct both Areas of Feasible Solutions. The comparison with generalized DualSimplex is sound when stated precisely. Rajkó uses an ordinary SVD and couples the factor pair through `T` and `T⁻¹`. The paper contains no prescribed-marginal Sinkhorn scaling, GSVD standardization, or stochastic–diagonal–stochastic model with a component-mass matrix. Eqs. (1)–(2) are on p. 165 and Eq. (3) is on p. 166. The mass-normalized form is the survey’s algebraic rewrite after unit-total normalization, assuming positive component sums. Move the affine slicing language out of the table’s pre-SVD scaling cell. [Sawall et al. (2017), §§2–4](https://www.numerik.mathematik.uni-rostock.de/storages/uni-rostock/Alle_MNF/Mathe_Numerische_Mathematik/Papers/2017a2c.pdf)

3. **Identify the Henry example by its cited source and flag the printed slips.** MD **176**. The `3 × 5`, `N = 2` example is verified. Eqs. (10)–(12) and Table 1 appear on p. 167, and Fig. 3 on p. 168 shows four ray–facet correspondences. The normalized feasible regions are line segments in this example. Rajkó attributes the data to Table 1 of **Henry (1987), reference 23**. Henry (2005), reference 19, is the duality precursor. In the lower block of Rajkó’s Table 1, the slope denominator should use `xᵢ,₂` where it prints `yᵢ,₂`. The table also prints `x₂,₂ = −0.0184`, while Eq. (10) gives `−0.0185`. Recomputing the SVD from the displayed data gives `−0.0185` at the printed precision.

4. **Keep the bibliography and verification note aligned with the revisions.** MD **30–31, 172, 230** and Bib **365–376**. The title, journal, issue, page range, DOI, and `first-read` tag agree. The journal issue is dated 2006 and the PDF records online publication in February 2007. Carry the rank and facet qualifications into the Bib annotation and cite this review in the verification note once archived.

**Open questions.** None for the Rajkó entry. The example’s attribution was checked in Rajkó’s PDF, which cites Henry (1987).
