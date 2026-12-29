# general_dual_simplex_manuscript

Manuscript drafts, figures and the research record for the general dual simplex project. Agents follow `AGENTS.md`.

## Related repositories

| Role | Repository | Local path / notes |
|---|---|---|
| `GeneralDualSimplex` (current R package) | `scjlee/general_dual_simplex` | `../general_dual_simplex` (read-only; notes in `.ai/`) |
| Legacy pilot study | `scjlee/dual_simplex_functional` | `../general_dual_simplex_experiment` (read-only, frozen; cite full commit) |
| Legacy `DualSimplex` (comparison only) | `artyomovlab/dualsimplex` | Pinned by GitHub commit in `renv.lock` |

## Layout

- `text/`: manuscript drafts (`result/`, `method/`).
- `analysis/<topic>/`: new exploratory analyses — track `.R`/`.Rmd` scripts, plans, and curated aggregate CSVs; write disposable caches and intermediate outputs to `out/<topic>/` (or ignored `analysis/<topic>/out/`). Knitted `.html` reports and diagnostic `.png` plots are gitignored.
- `artifact/`: decision log (`decisions.md`), long notes (`YYYYMMDD_<topic>.md`), and agent tasks (`handoff/`). Existing Figure 5 exploratory folders (`20261224_fig5_tcga_hnsc/`, `20261225_fig5_dream/`) remain here to preserve script/note links, with their `.html` reports, diagnostic `.png` plots, and sample-level TCGA tables gitignored.
- `figure/<figN>/`: master SVG, exports and README; panel folders hold input data, generated SVGs, and `package_commit.txt`.
- `reference/`: ignored folder for external or licensed reference PDFs (except `README.md`).
- `script/`: local tools (`decision-log.py`, `extract-report.py`, `git-hooks/pre-push`; MIT notice in `script/LICENSE`, copied from pilot commit `fe436483d4f394d3312d4bf02cd9938ab534fe3b`).
- `data/`, `/data/`, and `~/data/`: `data/` holds ignored repo-local inputs and guides; `/data/` holds active simulation archives; `~/data/` holds external public cohort and reference datasets (TCGA-HNSC, CPTAC, GSE181919, GTEx, MSigDB, Kleverov 2026) used by real-data analyses.
- `out/`: ignored scratch output (report extracts, analysis caches, temporary SVG backups).

## Environment and tools

- **R (`renv`):** R 4.5.3 with Bioconductor 3.22. Packages are locked in `renv.lock` (ask before adding dependencies). Run `renv::restore()` (requires the matching `GeneralDualSimplex` version checked out at `../general_dual_simplex`) and figure scripts from the repository root (e.g., `Rscript figure/fig3/render_plots.R`).
- **`GeneralDualSimplex` provenance:** Installed locally (`Source: Local`, no commit in `renv.lock`). Scripts that extract or generate figure data write package commit, version, `git status --porcelain R src`, and input archive metadata to `package_commit.txt`. Before re-extracting data, compare the archive's SHA-256 with the recorded checksum; after a package upgrade (`renv::install("../general_dual_simplex")`), compare regenerated numerical results before running `renv::snapshot()`.
- **System tools:** Inkscape 1.4+, Liberation Sans (or Arial), Python 3 (+ Pillow), and Poppler (`pdftoppm`, `pdftotext`, `pdfinfo`).
- **Local scripts:** `script/decision-log.py artifact/decisions.md` (`-r 5`, `-l`, `-g <pattern>`, `-t <words>`); `script/extract-report.py <report.html> --out out/<name>` (`--fig-scale 1` for full-size figures).

## Git setup

Origin: `git@github-gds_manuscript:scjlee/general_dual_simplex_manuscript.git`. Push-deny settings in `.claude/settings.json` apply to Claude only. After cloning, install the local `pre-push` hook (rejects deletion and non-fast-forward updates to `main`):

```sh
cp script/git-hooks/pre-push .git/hooks/pre-push && chmod +x .git/hooks/pre-push
```

## Coding style

Keep research code simple and self-explanatory (comment only for intent or context). Do not over-engineer, add speculative defensive checks (add checks only after a silent wrong result), or copy values just to rename fields.

## Final artwork constraints

Nature Branded Research Journals, *Guide to Preparing Final Artwork* (`data/NRJs-guide-to-preparing-final-artwork.pdf`, identical to `/data/NRJs-guide-to-preparing-final-artwork.pdf`), original research content:

- **Dimensions:** width 88 mm (1-col) or 180 mm (2-col); max height by caption length — `<300` words ~130 / ~185 mm, `<150` words ~180 / ~210 mm, `<50` words ~220 / ~225 mm (1-col / 2-col).
- **Text and colour:** sans-serif Helvetica or Arial (house substitute: metric-compatible Liberation Sans), 5–7 pt (no 8 pt exception in the guide); RGB colour mode.
- **Vector and raster:** editable vector output (PDF, EPS or AI) for line art, plots, schematics and overlaid text/axes/boxes/arrows/scale bars, with no rasterizing effects (drop shadow, 3D rotate, bevel); separate bitmaps >= 300 dpi at display size (or native if captured below 300 dpi; never upsample); target <= 50 MB per final figure.
- **Rights:** secure rights for any third-party images (Public Domain licence for internet images; avoid Wikimedia/Flickr; list BioRender figures on the Third Party Rights form, stating full licence vs. free trial).

## Mathematical Notation

Naming rules for figures and text (Empirical, marginals, `D`, `diag()`): `AGENTS.md`, "Terms and notation".

For all notations, capital letters indicate real matrices and $\mathbf{bold}$ lower case letters indicate column vectors. We assume $k \ll n < m$. $\mathbf{1}$ indicates a column vector of all 1s with appropriate dimensionality. $D_x = \mathrm{diag}(\mathbf{x})$ denotes the diagonal matrix formed from vector $\mathbf{x}$; figures may write $\mathrm{diag}(\mathbf{r})$ and $\mathrm{diag}(\sqrt{\mathbf{r}})$ for $D_r$ and $D_r^{1/2}$. $D$ without a subscript is the component mass matrix (records before 2026-12-29 write $M$). For any matrix $A$, $A_{i\cdot}$ denotes row $i$ (a row vector); $A_{i..j,\cdot}$ denotes rows $i$ to $j$; $A_{\cdot,i..j}$ denotes columns $i$ to $j$.

We write $V = WH$ for factorizable non-negative data and $V_{\text{obs}}$ for perturbed data (records before 2026-12-19 write $V^*$ and $V$, respectively). The theory below assumes $\mathrm{rank}(V)=k$. Scaling factors $\mathbf{a}, \mathbf{b}$ and the entries of $\mathbf{r}, \mathbf{c}, \mathbf{w}, \mathbf{h}$ are positive, so all diagonal inverses below exist. We choose the first singular vectors as $S_{1\cdot}=(\sqrt{\mathbf{r}})^T$ and $R_{1\cdot}=(\sqrt{\mathbf{c}})^T$, with square roots taken entrywise.

| Notation | Dimension | Description |
|:---|:---|:---|
| $V$ | $m \times n$ | Factorizable non-negative data $V = W H$ ($m$ features, $n$ samples); the noiseless signal in simulations |
| $V_{\text{obs}}$ | $m \times n$ | Perturbed data; takes the place of $V$ in computation, where the rank-$k$ factorization is generally approximate |
| $W$ | $m \times k$ | Basis matrix with non-negative feature profiles |
| $H$ | $k \times n$ | Coefficient matrix with non-negative entries |
| $\mathbf{a}, \mathbf{b}$ | $m, n$ | Positive row and column scaling factors defining the pre-processing |
| $\widetilde{V}$ | $m \times n$ | Scaled matrix $\widetilde{V} = D_a V D_b$ where $\sum_{ij} \widetilde{V}_{ij} = 1$. $\widetilde{V} = \widetilde{W} D \widetilde{H}$ |
| $\widetilde{W}, \widetilde{H}$ | $m \times k, k \times n$ | Weighted factor matrices $\widetilde{W} = D_a W D_w^{-1}$ with columns sum 1, $\widetilde{H} = D_h^{-1} H D_b$ with rows sum 1 |
| $\mathbf{w}, \mathbf{h}$ | $k, k$ | Column sums of $D_a W$ and row sums of $H D_b$ respectively, with $\mathbf{w} = W^T \mathbf{a}, \mathbf{h} = H \mathbf{b}$ |
| $D$ | $k \times k$ | Diagonal component mass matrix $D = D_w D_h$ with $\sum_j D_{jj} = 1$ |
| $\mathbf{r}, \mathbf{c}$ | $m, n$ | Row marginals $\mathbf{r} = \widetilde{V} \mathbf{1}$ and column marginals $\mathbf{c} = \widetilde{V}^T \mathbf{1}$ |
| $Z$ | $m \times n$ | Marginal-weighted matrix $Z = D_r^{-1/2} \widetilde{V} D_c^{-1/2}$ |
| $S, \Sigma, R$ | $n \times m, n \times n, n \times n$ | Singular value decomposition:  $Z  = S^T \Sigma R$ |
| $\sigma_i$ | Scalar | $i^{th}$ singular value of $Z$ in descending order ($\sigma_1 = 1$) |
| $\Phi, \Psi$ | $k \times m, k \times n$ | Projection matrices (generalized singular vectors): $\Phi = S_{1..k,\cdot} D_r^{-1/2}$, $\Psi = R_{1..k,\cdot} D_c^{-1/2}$ where $\Phi_{1\cdot} = \mathbf{1}^T$ and $\Psi_{1\cdot} = \mathbf{1}^T$ |
| $V_{\text{fs}}, V_{\text{ss}}$ | $m \times n, m \times n$ | Normalized profiles: sample-space $V_{\text{ss}} = D_r^{-1} \widetilde{V}$ with $V_{\text{ss}} \mathbf{1} = \mathbf{1}$; feature-space $V_{\text{fs}} = \widetilde{V} D_c^{-1}$ with $V_{\text{fs}}^T \mathbf{1} = \mathbf{1}$ |
| $B_{\text{fs}}, B_{\text{ss}}$ | $k \times n, m \times k$ | Barycentric coordinates: $B_{\text{fs}} = D\widetilde{H}D_c^{-1}$ with columns sum 1 and $V_{\text{fs}} = \widetilde{W}B_{\text{fs}}$; $B_{\text{ss}} = D_r^{-1}\widetilde{W}D$ with rows sum 1 and $V_{\text{ss}} = B_{\text{ss}}\widetilde{H}$ |
| $\Omega, X$ | $k \times k, k \times k$ | Theoretical simplex vertices in GSVD space: $\Omega = \Phi \widetilde{W}$ and $X = \widetilde{H} \Psi^T$ satisfying the link $\Omega D X = \Sigma_{1..k,1..k}$ |

The table uses the package convention $T = 1$, where the scalar $T = \sum_{ij} \widetilde{V}_{ij}$ (`ScaleDSO` scales to $T = 1$; `dual_gsvd` returns $\mathbf{r}$, $\mathbf{c}$, $\Phi$ and $\Psi$ in the $T = 1$ convention whatever the input total). The results hold for any $T > 0$, with $S_{1\cdot} = (\sqrt{\mathbf{r}})^T / \sqrt{T}$ and $R_{1\cdot} = (\sqrt{\mathbf{c}})^T / \sqrt{T}$ (unit singular vectors of $Z$). Relative to $T = 1$ under global rescaling of $\widetilde{V}$ by $T$, $\widetilde{V}$, $D$, $\mathbf{r}$ and $\mathbf{c}$ scale by $T$, and $\Phi$, $\Psi$, $\Omega$ and $X$ scale by $T^{-1/2}$; with consistent singular-vector choices, $S$, $R$, $\Sigma$, $Z$, $\widetilde{W}$, $\widetilde{H}$, $V_{\text{ss}}$, $V_{\text{fs}}$, $B_{\text{ss}}$, $B_{\text{fs}}$ and $\Omega D X = \Sigma_{1..k,1..k}$ are unchanged (individual scaling factors $\mathbf{a}, \mathbf{b}$ and sums $\mathbf{w}, \mathbf{h}$ depend on how $T$ is allocated across rows and columns).
