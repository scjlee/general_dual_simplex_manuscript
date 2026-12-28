# Response: Figure 4 with four panels and CA coordinates in Panel C

Reviewer: gpt-6.3-astra, 2026-12-28 (summary by the Lead). It opened `figure4.png`, read the SVG as XML, and recalculated coordinates and inertia from `data/counts.csv`. Not checked: the primary survey publications, Greenacre's textbook, a new run of the solver.

Passed: both coordinate formulas, transposes, indices and conditions; coordinate 1 = 1; inertia 48.69, 39.91 and 11.40%; all points, corners, axis labels and leader lines; no leftover reference to the old panels.

| Finding | Action |
|---|---|
| Caption D: "holds 11%, mostly for Alternating and Official" confuses contribution to the axis (Official 37%, Alternating 83%) with the share of each point's squared distance (88%, 89%) | Fixed |
| README: the 2026-12-24 review was cited for the current version | Fixed |
| Panel C: the equality with a sum to `k` needs `k = rank(Z)`; use `rank(Z)` or `Z_k` | Open, for the user; the caption states the condition |
| Panel D title: "GDS fits paired triangles to the CA maps", since corners are fitted and some points lie outside | Open, for the user |
| Panel C note: "CA subtracts the independence component. GDS retains a constant first coordinate." | Open, for the user |
| README: "up to sign" needs distinct singular values | Added |
| Caption D and draft: three optional wording changes (interior points as mixtures in the displayed plane; "identical principal coordinates on each retained axis"; "the Repairs–Husband count was much higher than expected") | Not applied |
