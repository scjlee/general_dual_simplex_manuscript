# Figure 2

Active full-figure review target: `figure2.png` (600 dpi). Editable master: `figure2.svg`. Vector export: `figure2.pdf`. See `caption.md` and `figure2_sources.md`.

## Option A2 Panels 2A–2B prototype (`figure2_AB_draft.*`)

- Generator: `make_fig2_AB_draft.py` (pure Python, illustrative noiseless rank-3 synthetic model with arbitrary positive grand total `T = ∑_{ij} Ṽ_{ij} ≠ 1`, verified to machine precision and recorded in `fig2_AB_data.json` and `package_commit.txt`).
- Blueprint: `artifact/20261218_figure2_option_a2_layout.md`.
- Note: Dropping the `sum Ṽ = 1` requirement changes several equations (constant first coordinate `1/√T` instead of `1`, `Z = (√(mn)/T) Ṽ` under Uniform, `Ṽ = V*` directly under Observed/Expression); run cross-provider review before committing or promoting.

To regenerate from the repository root:

```sh
python3 -B figure/fig2/make_fig2_AB_draft.py
inkscape figure/fig2/figure2_AB_draft.svg --export-type=pdf --export-filename=figure/fig2/figure2_AB_draft.pdf
inkscape figure/fig2/figure2_AB_draft.svg --export-type=png --export-dpi=600 --export-filename=figure/fig2/figure2_AB_draft.png
```

## Backup (`backup_20261218/`)

Contains all pre-redesign Figure 2 masters, drafts, Panel C data (`backup_20261218/panelC/`), generators, and caption notes moved cleanly on 2026-12-18 at user request.
