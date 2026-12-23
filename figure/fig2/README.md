# Figure 2

Active full-figure review target: `figure2.png` (600 dpi). Editable master: `figure2.svg`. Vector export: `figure2.pdf`. See `caption.md` and `figure2_sources.md`.

Panels A–C were redesigned on 2026-12-23 (see `artifact/decisions.md`). Panel D's third example was replaced the same day (`panelD/`). The page is 180 × 180 mm.

Panel C shows feature profiles (rows of `V_ss`) and sample profiles (columns of `V_fs`) in rescaled axes: sample axis `j` is divided by `√c_j` and feature axis `i` by `√r_i`. In these axes the directions labelled `ψ_i` and `φ_i` are the rows of `R` and `S`. They are orthonormal for any feasible sums, directions 2 to `k` lie in the simplex planes, and direction 1 meets each plane at the weighted mean profile. In unscaled axes, `ψ_1` and `φ_1` are still perpendicular to the planes, but with unequal sums the other directions generally leave them. Arrow lengths, axis angles and point positions are schematic.

The center equations use the noiseless rank-`k` model and the compact SVD from Panel B. Open circles mark the feature vertices `h̃_j` (transposed rows of `H̃`) and sample vertices `w̃_j` (columns of `W̃`). The diagonal of `M` holds the component totals: `M_jj` is the sum of component `j`'s contribution to `Ṽ = W̃ M H̃`. The first projected coordinate is `1/√T` for every profile, where `T` is the sum of `Ṽ`; it is no longer shown in the artwork.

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
