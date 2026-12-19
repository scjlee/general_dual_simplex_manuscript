# general_dual_simplex_manuscript

Manuscript drafts, figures and the research record for the general dual simplex project. Agents read `AGENTS.md` before editing; it holds the rules for all agents (Antigravity, Claude, Codex).

## Related repositories

| Role | Repository | Local directory |
|---|---|---|
| Current R package `GeneralDualSimplex` | `scjlee/general_dual_simplex` | `../general_dual_simplex` |
| Legacy pilot study (experiments and reports) | `scjlee/dual_simplex_functional` | `../general_dual_simplex_experiment` |
| Legacy DSO R package `DualSimplex` | `artyomovlab/dualsimplex` | installed in this renv |

- The package's discussion record lives in its `.ai/` folder. Agents read it but never edit it.
- The legacy pilot study predates the package. It is kept for reference and is not developed further. Cite its reports with the full commit.
- The legacy `DualSimplex` package is installed for comparison only.

## Layout

- `AGENTS.md`: rules for agents. `CLAUDE.md` only imports it.
- `todo.md`: open decisions and active task list.
- `text/`: manuscript drafts (`result/`, `method/`).
- `artifact/`: the decision record (`decisions.md`), long notes (`YYYYMMDD_<topic>.md`) and agent tasks (`handoff/`).
- `figure/<figN>/`: the master SVG, exports and README; panel folders hold input data and generated SVGs, with provenance in `package_commit.txt` beside the data.
- `script/`: local tools, copied from the pilot study at `fe436483d4f394d3312d4bf02cd9938ab534fe3b`; their MIT notice is in `script/LICENSE`.
- `data/`: ignored local inputs and artwork guides; current simulation archives are in `/data/`.
- `out/`: ignored scratch output, such as report extracts and temporary SVG backups.
- `renv/`, `renv.lock`, `.Rprofile`: the R environment.

## R environment

R 4.5.3 with renv and Bioconductor 3.22. After cloning, run `renv::restore()` from the repository root (needs the matching `GeneralDualSimplex` version checked out at `../general_dual_simplex`). Run figure scripts from the root too, for example `Rscript figure/fig4/render_plots.R`.

- `GeneralDualSimplex` is installed from the local checkout, so `renv.lock` records `Source: Local` with no commit. Scripts that extract or generate figure data write provenance (package commit, installed version, uncommitted `R/` and `src/` changes, and input archive metadata where applicable) to `package_commit.txt`. Before re-extracting data, compare the archive's SHA-256 with the recorded checksum. After a package upgrade (`renv::install("../general_dual_simplex")`), compare regenerated numerical results before updating `renv.lock` with `renv::snapshot()`.
- `DualSimplex` is pinned by its GitHub commit in `renv.lock`.
- Approved packages: GeneralDualSimplex, DualSimplex, ggplot2, patchwork, scales, svglite, data.table, ggh4x, colorspace, ggrastr, ggnewscale, rmarkdown, ggtext (plus their dependencies). The report packages were approved for the Figure 1 Rmd on 2026-11-13. Ask before adding others.

System tools: Inkscape 1.4 or later, Liberation Sans (or Arial), Python 3 (standard library, plus Pillow for `script/extract-report.py`), and Poppler (`poppler-utils`: `pdftoppm`, `pdftotext`, `pdfinfo`; approved 2026-12-18).

## Local tools

- `script/decision-log.py artifact/decisions.md -r 5`: read recent decisions; `-l` lists titles, `-g <pattern>` searches, `-t <words>` prints one entry.
- `script/extract-report.py <report.html> --out out/<report-name>`: extract report text and figures; it uses Python Pillow. Use `--fig-scale 1` for full-size figures. Extraction does not rerun anything.

## Git setup

The SSH origin is `git@github-gds_manuscript:scjlee/general_dual_simplex_manuscript.git`. Stage files by name. Agents push only when the user asks. The tracked push-deny settings in `.claude/settings.json` apply to Claude only. After cloning, install the local hook (rejects deletion and non-fast-forward updates to `main`) with:

```sh
cp script/git-hooks/pre-push .git/hooks/pre-push
chmod +x .git/hooks/pre-push
```

Cloning does not install the hook. Do not bypass push protections or copy credentials and local configuration from another repository.

## Coding style guides

- **Code should explain itself.**
- **Use comments wisely.** Comments mainly convey intent, rationale, or context that cannot be expressed clearly in the code itself.
- **DO NOT over-engineer.** Start with the simplest, most straightforward approach that solves the problem. Add complexity only when it is justified.
- **DO NOT write defensive code.** This is research code, and its inputs are known. Add a check only after a real run gave a wrong result without an error.
- **DO NOT copy a value just to rename it.** Read a field where you use it. Add a variable only to change a value or to avoid repeating work.

## Final artwork constraints

Nature Branded Research Journals, *Guide to Preparing Final Artwork* (`figure/fig1/reference/artwork-guide.pdf`, byte-identical to `data/NRJs-guide-to-preparing-final-artwork.pdf`), original research content:

- **Dimensions:** width 88 mm (1-column) or 180 mm (2-column); max height by caption length — `<300` words ~130 mm (1-col) / ~185 mm (2-col), `<150` words ~180 / ~210 mm, `<50` words ~220 / ~225 mm.
- **Text and colour:** sans-serif text, preferably Helvetica or Arial (house substitute: metric-compatible Liberation Sans), 5–7 pt (no 8 pt exception in the guide); RGB colour mode.
- **Vector and raster output:** editable vector output (PDF, EPS or AI) for line art, graphs, charts, schematics and all overlaid text, axes, boxes, arrows and scale bars, with no rasterizing graphical effects (drop shadow, 3D rotate, bevel); embedded bitmaps kept separate underneath vector overlays at >= 300 dpi at display size (or native resolution if captured below 300 dpi; never artificially upsample); target <= 50 MB per final figure.
- **Rights:** secure rights for any third-party images (internet images require the correct Public Domain licence; avoid Wikimedia/Flickr; include BioRender figures on the Third Party Rights form, declaring full licence vs. free trial).

## Mathematical Notation

For all notations, capital letters indicate real matrices and $\mathbf{bold}$ lower case letters indicate column vectors. We assume $k \ll n < m$. $\mathbf{1}$ indicates a column vector of all 1s with appropriate dimensionality. $D_x$ denotes the diagonal matrix formed from vector $\mathbf{x}$. For any matrix $A$, $A_{i..j, \ast}$ denotes rows $i$ to $j$; $A_{\ast, i..j}$ denotes columns $i$ to $j$.

We write $V^* = WH$ for the ground-truth signal and $V$ for the observed data. In the noiseless theoretical model below, $V = V^*$ and $\mathrm{rank}(V)=k$. Scaling factors $\mathbf{a}, \mathbf{b}$ and the entries of $\mathbf{r}, \mathbf{c}, \mathbf{w}, \mathbf{h}$ are positive, so all diagonal inverses below exist. We choose the first singular vectors as $S_{1,\ast}=(\sqrt{\mathbf{r}})^T$ and $R_{1,\ast}=(\sqrt{\mathbf{c}})^T$, with square roots taken entrywise.

| Notation | Dimension | Description |
|:---|:---|:---|
| $V^*$ | $m \times n$ | Ground-truth signal matrix $V^* = W H$ ($m$ features, $n$ samples) |
| $V$ | $m \times n$ | Observed data matrix; $V = V^*$ in the noiseless theoretical model |
| $W$ | $m \times k$ | Basis matrix with non-negative feature profiles |
| $H$ | $k \times n$ | Coefficient matrix with non-negative entries |
| $\mathbf{a}, \mathbf{b}$ | $m, n$ | Positive row and column scaling factors defining the pre-processing |
| $\widetilde{V}$ | $m \times n$ | Scaled matrix $\widetilde{V} = D_a V D_b$ where $\sum_{ij} \widetilde{V}_{ij} = 1$. $\widetilde{V} = \widetilde{W} M \widetilde{H}$ |
| $\widetilde{W}, \widetilde{H}$ | $m \times k, k \times n$ | Weighted factor matrices $\widetilde{W} = D_a W D_w^{-1}$ with columns sum 1, $\widetilde{H} = D_h^{-1} H D_b$ with rows sum 1 |
| $\mathbf{w}, \mathbf{h}$ | $k, k$ | Column sums of $D_a W$ and row sums of $H D_b$ respectively, with $\mathbf{w} = W^T \mathbf{a}, \mathbf{h} = H \mathbf{b}$ |
| $M$ | $k \times k$ | Diagonal component mass matrix $M = D_w D_h$ with $\sum_j M_{jj} = 1$ |
| $\mathbf{r}, \mathbf{c}$ | $m, n$ | Row marginals $\mathbf{r} = \widetilde{V} \mathbf{1}$ and column marginals $\mathbf{c} = \widetilde{V}^T \mathbf{1}$ |
| $Z$ | $m \times n$ | Marginal-weighted matrix $Z = D_r^{-1/2} \widetilde{V} D_c^{-1/2}$ |
| $S, \Sigma, R$ | $n \times m, n \times n, n \times n$ | Singular value decomposition:  $Z  = S^T \Sigma R$ |
| $\sigma_i$ | Scalar | $i^{th}$ singular value of $Z$ in descending order ($\sigma_1 = 1$) |
| $\Phi, \Psi$ | $k \times m, k \times n$ | Projection matrices (generalized singular vectors): $\Phi = S_{1..k,\ast} D_r^{-1/2}$, $\Psi = R_{1..k,\ast} D_c^{-1/2}$ where $\Phi_{1,\ast} = \mathbf{1}^T$ and $\Psi_{1,\ast} = \mathbf{1}^T$ |
| $V_{\text{fs}}, V_{\text{ss}}$ | $m \times n, m \times n$ | Normalized profiles: sample-space $V_{\text{ss}} = D_r^{-1} \widetilde{V}$ with $V_{\text{ss}} \mathbf{1} = \mathbf{1}$; feature-space $V_{\text{fs}} = \widetilde{V} D_c^{-1}$ with $V_{\text{fs}}^T \mathbf{1} = \mathbf{1}$ |
| $B_{\text{fs}}, B_{\text{ss}}$ | $k \times n, m \times k$ | Barycentric coordinates: $B_{\text{fs}} = M\widetilde{H}D_c^{-1}$ with columns sum 1 and $V_{\text{fs}} = \widetilde{W}B_{\text{fs}}$; $B_{\text{ss}} = D_r^{-1}\widetilde{W}M$ with rows sum 1 and $V_{\text{ss}} = B_{\text{ss}}\widetilde{H}$ |
| $\Omega, X$ | $k \times k, k \times k$ | Theoretical simplex vertices in GSVD space: $\Omega = \Phi \widetilde{W}$ and $X = \widetilde{H} \Psi^T$ satisfying the link $\Omega M X = \Sigma_{1..k,1..k}$ |

The table uses the package convention $T = 1$, where the scalar $T = \sum_{ij} \widetilde{V}_{ij}$ (`ScaleDSO` scales to $T = 1$; `dual_gsvd` returns $\mathbf{r}$, $\mathbf{c}$, $\Phi$ and $\Psi$ in the $T = 1$ convention whatever the input total). The results hold for any $T > 0$, with $S_{1,\ast} = (\sqrt{\mathbf{r}})^T / \sqrt{T}$ and $R_{1,\ast} = (\sqrt{\mathbf{c}})^T / \sqrt{T}$ (unit singular vectors of $Z$). Relative to $T = 1$ under global rescaling of $\widetilde{V}$ by $T$, $\widetilde{V}$, $M$, $\mathbf{r}$ and $\mathbf{c}$ scale by $T$, and $\Phi$, $\Psi$, $\Omega$ and $X$ scale by $T^{-1/2}$; with consistent singular-vector choices, $S$, $R$, $\Sigma$, $Z$, $\widetilde{W}$, $\widetilde{H}$, $V_{\text{ss}}$, $V_{\text{fs}}$, $B_{\text{ss}}$, $B_{\text{fs}}$ and $\Omega M X = \Sigma_{1..k,1..k}$ are unchanged (individual scaling factors $\mathbf{a}, \mathbf{b}$ and sums $\mathbf{w}, \mathbf{h}$ depend on how $T$ is allocated across rows and columns).
