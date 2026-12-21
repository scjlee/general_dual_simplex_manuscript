# Figure 2

Active full-figure review target: `figure2.png` (600 dpi). Editable master: `figure2.svg`. Vector export: `figure2.pdf`. See `caption.md` and `figure2_sources.md`.

Panel C illustrates normalized feature profiles (rows of `V_ss`) and sample profiles (columns of `V_fs`). The final axes indicate the full sample and feature dimensions. The drawings illustrate uniform sums so that the first direction from each origin reaches the simplex plane at the mean profile. The green arrows show the second and third projection directions translated to this point. Arrow lengths are schematic. With unequal sums these directions may have components perpendicular to the plane.

The first projected coordinate and the center equations apply to any positive diagonal scaling under the noiseless model. The first rows of `Ψ` and `Φ` have constant entries `1/√T`, where `T` is the sum of the entries of the scaled matrix. Each profile sums to one, so every row of `V_ss Ψᵀ` and every column of `Φ V_fs` has first coordinate `1/√T`.

The basis labels `ψ_i` and `φ_i` denote the transposes of row `i` of `Ψ` and `Φ`, respectively. Open circles mark the feature simplex vertices `h̃_j` (transposed rows of `H̃`) and sample simplex vertices `w̃_j` (columns of `W̃`). The center box groups the reconstruction formulas under “Vertices of simplices” and uses the noiseless rank-`k` model, diagonal component masses `M` and compact singular value matrix `Σ` from Panel B.

The views are illustrative. The drawing maps the archived paired corners and a subset of dots to schematic unit-sum planes. Sources are Panel C of `backup_20261218/figure2-cone-draft.svg` and `backup_20261218/cone_draft_data.json` at commit `3a434f8eba7fca2a5d2e31ce939b04efd6a75ea5`. The editable SVG has companion exports `figure2_C_simple.pdf` and `figure2_C_simple.png` at 600 dpi.

The earlier Scope S1 review draft is `figure2_AB_draft.svg`, with matching PDF and PNG exports. The earlier cone draft and promoted four-panel master are in `backup_20261218/`.

## Scope S1 Panels A–B draft (`figure2_AB_draft.*`)

- Design basis: committee-reconciled Scope S1 (`Claude Opus 5.5` + `Codex GPT-6.3-Astra`, `artifact/handoff/20261218-2306_committee_fig2_scope_reduction_and_kleverov_box_response.md`) plus user choices:
  1. **Flat 2D triangles** (single-row Panel A; enlarged 2D simplex planes flanking a Kleverov-inspired 2-equation theorem box in Panel B; proposed Panels C and D demoted to Supplement / Methods or Figure 3).
  2. **No unit-total constraint** (`∑_{ij} Ṽ_{ij}` arbitrary positive `T > 0`; neither `∑ Ṽ = 1` nor `T` / `1/√T` appears in the artwork).
- Generator: `make_fig2_AB_draft.py` (pure Python; illustrative noiseless rank-3 synthetic model at `T = 56,209.80`, with Panel A marginal bars computed directly from the depicted matrices and all identities verified to machine precision in `fig2_AB_data.json` and `package_commit.txt`).
- Blueprint: `artifact/20261218_figure2_option_a2_layout.md`.

To regenerate from the repository root:

```sh
python3 -B figure/fig2/make_fig2_AB_draft.py
inkscape figure/fig2/figure2_AB_draft.svg --export-type=pdf --export-filename=figure/fig2/figure2_AB_draft.pdf
inkscape figure/fig2/figure2_AB_draft.svg --export-type=png --export-dpi=600 --export-filename=figure/fig2/figure2_AB_draft.png
```

## Backup (`backup_20261218/`)

Contains all pre-redesign Figure 2 masters, drafts, Panel C data (`backup_20261218/panelC/`), generators, and caption notes moved cleanly on 2026-12-18 (commit `3a434f8`).
