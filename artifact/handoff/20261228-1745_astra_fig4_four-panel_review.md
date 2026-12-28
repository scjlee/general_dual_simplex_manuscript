# Review: Figure 4 with four panels and CA coordinates in Panel C

Repository: /workspace/dual_simplex_functional/general_dual_simplex_manuscript. Workspace: wks_3c8b7896708dce2e. Uncommitted; see `git diff`. Read `AGENTS.md` and the notation in `README.md` first.

The former map without corners (4D) was removed. Panel C now also gives the coordinates of tasks and performers, and the map with fitted corners is Panel D. Data and fitted corners did not change.

Files: `figure/fig4/figure4.png` (open it), `caption.md`, `README.md`, `make_figure4.py`, `extract_data.R`, `data/*.csv`, `text/result/figure4_draft.md`.

Check:

1. Mathematics. With Expression marginals, GDS coordinate i is `σ_i D_r^{-1/2} S_i·ᵀ` for tasks (`V_ss Ψ_i·ᵀ`) and `σ_i D_c^{-1/2} R_i·ᵀ` for performers (`V_fsᵀ Φ_i·ᵀ`); it is 1 for i = 1, and for i = 2…k it is CA's principal coordinate on axis i − 1, up to sign, exact for each axis also at k = 3. Is each formula, transpose, index and condition correct in the figure, caption, README and text? You may recalculate from `data/counts.csv` in memory.
2. Figure against data: points, corners, axis labels (49% and 40% of inertia), labels joined to the right points (Dishes and Main meal have leader lines).
3. Wording: anything unsupported, ambiguous or misleading, for example "CA removes it, GDS keeps it" or "GDS finds the corners of the CA map". Any leftover reference to the old Panels D and E?

Report errors first, then optional suggestions, each with location, original, suggestion and reason. Be brief.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence. (Exception: the in-memory recalculation in point 1.)
