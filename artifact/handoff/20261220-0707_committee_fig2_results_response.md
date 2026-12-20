# Figure 2 Results review

## Evidence for text/result/figure2.md

- Figure and notation. `figure/fig2/figure2.svg`, Panels A–E, at `6734bf7f32397f62544d37037e72266dbd844472`, and `figure/fig2/caption.md` and `figure/fig2/figure2_sources.md` at `46e482626cee663264b668fd5a6610307a24d060`. The current working-tree `README.md`, Mathematical Notation, supplies the general-total convention. The prior handoff's six steps include the additional geometry step in C.
- `#ref:Kleverov&` refers to [Kleverov et al., Non-negative matrix factorization and deconvolution as a dual simplex problem](https://pmc.ncbi.nlm.nih.gov/articles/PMC12888666/), Results on the Sinkhorn transformation and projection. The arbitrary-total notation here expresses the proportionality in the manuscript's conventions.
- `#ref:Idel&` refers to [Idel, A review of matrix scaling and Sinkhorn’s normal form for matrices and positive maps](https://arxiv.org/pdf/1609.06349#page=24), Theorems 4.1 and 4.3. Feasibility preserves the support. Uniqueness concerns the scaled matrix, not the diagonal factors.
- Panel D. The illustrative rank-three example and pure observations come from `figure/fig2/backup_20261218/panelC/project.R`, `coordinates.csv` and `package_commit.txt` at `3a434f8eba7fca2a5d2e31ce939b04efd6a75ea5`. Recorded GeneralDualSimplex 0.47.0, reader and prescribed scaling build `337174d007a9205e0fc6368ead65c7e265eae340`, checkout `43ce1b89a9ae1005db2f5f5bd376feecb0ec0e89`. The generating commit is unknown and the archive at the original path has a different checksum. No cross-figure dataset identity is assumed.
- Panel E. GeneralDualSimplex 0.49.0, `69f2b577787720e0595f7cd17d2318c22e84a67e`, `R/dso-scaling.R` (ScaleDSO.default), `R/dso-projection.R` (FindProjection and the first singular pair), and `R/dso-optimization-post-processing.R` (factor reconstruction). The package uses unit total and requires connected support for projection. The quadratic programming solver penalizes deviations from the link.
- Opening bridge. `artifact/20261217_figure1_verified_numbers.md`, §4, Panel 1F, “By expression bin” at `769fba8fdd12393971bf324a9bb29be32de24192` reports shares of total observed variance. Source `figure/fig1/panelF/input_data.rds` and `package_commit.txt` at `3621cae4e6a611c7bb368d9f1c52640e9ca18b76` record GeneralDualSimplex checkout `43ce1b89a9ae1005db2f5f5bd376feecb0ec0e89`, installed 0.38.0 and archive 0.47.0 (generating commit unknown). The opening refers to the qualitative observation in Figure 1F and does not assume identical archives across Figures 1 and 2.

## Round 1 — dd396547dca604c362c3c56644e19163dab06749

Claude Opus 5.5 (`3eb08fa0-40ab-40f2-8fdd-d5908156bb24`) and Gemini 4 Neon (`c7d2f832-3b3c-44b9-83f8-7d660cd18d90`) requested explicit notation, the reason the ordinary SVD serves both normalized matrices, precise feasibility language and the component scaling step for proportions. Both viewed the Figure 2 PNG. Opus reported an unrequested built-in web-fetch helper saved an Idel PDF outside the repository. The Lead checked the relevant theorems directly and restricted subsequent rounds to local sources without delegation.

## Round 2 — 6756d42667feb0883009df1e07527d0432731275

Claude Opus 5.5 (`5280a94a-3fd5-4ee4-9d1b-c9962e88cf90`) and Gemini 4 Neon (`fd5b63ab-742f-49e5-be51-62c6eeb5824e`) found no blockers. Opus requested the total observed variance denominator, the meaning of the link, an explanation of connected support and the depth assumption. Neon recommended connecting the entrywise geometric mean to the matrix in B and moving the scaling-dependent quantities beside the identity. Both viewed the Figure 2 PNG.

## Round 3 — 2f3be572346e49fe82df6d49062fd7007b027630

The manuscript uses the compact rank-k SVD. The product Ω M X equals a nonsingular square matrix, so X is invertible. The constant first coordinate of each column of Ω gives the corresponding component mass after multiplying the first row of Σ X⁻¹ by √T. This implication is conditional on knowing one set of vertices in a fixed noiseless projection. It does not assert identifiability from the observations.

Claude Opus 5.5 (`62a763f6-6b4d-4c36-9e64-d48fc2e20a10`) and Gemini 4 Neon (`2d79bdc8-58a5-40b0-b5bb-d174a66adcee`) viewed the Figure 2 PNG and found no blockers. Both checked the vertex inference, Figure 1F bridge and consistency with the outline. The final wording follows their suggestions on the graph, depth correction and randomly drawn sums. No experiments were run.
