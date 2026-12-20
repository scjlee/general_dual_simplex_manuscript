# Figure 2 artwork sources

The editable composite is `figure2.svg`. Its review image is `figure2.png` (600 dpi) and its vector export is `figure2.pdf`. Preserve the master when updating individual data groups.

A–C use the local `figure2_A_simple.svg`, `figure2_B_simple.svg` and `figure2_C_simple.svg` layers with page translations and minor typographic edits. A and C are illustrative. C uses schematic positions adapted from `backup_20261218/cone_draft_data.json`. E reuses illustrative matrix glyphs from the archived cone draft. The output tiles use greyscale to avoid assigning the two simplex colours to the opposite factors.

D embeds the six plot groups from `backup_20261218/figure2-cone-draft.svg`, Panel D, manuscript commit `3a434f8eba7fca2a5d2e31ce939b04efd6a75ea5`. See `backup_20261218/panelC/project.R` (target construction, projection and sign alignment), `coordinates.csv`, `marginals.csv` and `package_commit.txt` at that commit for the simulation and draw described in the caption. Recorded GeneralDualSimplex 0.47.0, loaded reader and prescribed scaling build `337174d007a9205e0fc6368ead65c7e265eae340`, checkout `43ce1b89a9ae1005db2f5f5bd376feecb0ec0e89`. Original generating commit unknown.

## Archive identity

Panel D is illustrative. The archived `panelC/package_commit.txt` above records SHA-256 `eea9198b1edd53ddbb947f3bd37aa5671a054843b1e96a4974c4b90ddc67f772` for `/data/k3_simulation_balanced-population.rds`. On 2026-12-20, `sha256sum` returned `1f68d68d4bbd4b267852ba4e992aa66ea9119a2d70eb79d3a8590a5570fe74ed` at that path. The available `BK_` copy also differs. Do not assume identity with Figure 1's current input.

All dot and vertex coordinates in the composite at `6734bf7f32397f62544d37037e72266dbd844472` match the saved CSV at the precision of the archived SVG, using the axis limits and mapping in `backup_20261218/make_fig2_cone_draft.py` (`panel_d` and `data_plot`). No simulation or projection was rerun. Before using D for a quantitative comparison with Figure 1, recover the recorded archive or verify the inputs against the replacement.
