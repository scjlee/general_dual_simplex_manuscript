# Figure 2

Active full-figure review target: `figure2.png` (600 dpi). Editable master: `figure2.svg`. Vector export: `figure2.pdf`. See `caption.md` and `figure2_sources.md`.

Panels A–C were redesigned on 2026-12-23 (see `artifact/decisions.md`). Panel D's third example was replaced the same day (`panelD/`). The page is 180 × 180 mm.

Panel C shows feature profiles (rows of `V_ss`) and sample profiles (columns of `V_fs`) in rescaled axes: sample axis `j` is divided by `√c_j` and feature axis `i` by `√r_i`. In these axes the directions labelled `ψ_i` and `φ_i` are the rows of `R` and `S`. They are orthonormal for any feasible sums, directions 2 to `k` lie in the simplex planes, and direction 1 meets each plane at the weighted mean profile. In unscaled axes, `ψ_1` and `φ_1` are still perpendicular to the planes, but with unequal sums the other directions generally leave them. Arrow lengths, axis angles and point positions are schematic.

The center equations use the noiseless rank-`k` model and the compact SVD from Panel B. Open circles mark the feature vertices `h̃_j` (transposed rows of `H̃`) and sample vertices `w̃_j` (columns of `W̃`). The diagonal of `M` holds the component totals: `M_jj` is the sum of component `j`'s contribution to `Ṽ = W̃ M H̃`. The first projected coordinate is `1/√T` for every profile, where `T` is the sum of `Ṽ`; it is no longer shown in the artwork.

The views are illustrative. The drawing maps the archived paired corners and a subset of dots to schematic unit-sum planes. Historical sources (`backup_20261218/` and superseded Scope S1 / `*_simple` drafts) are preserved in Git history (`3a434f8eba7fca2a5d2e31ce939b04efd6a75ea5` and `19df5623fc05ec500f9352a497cb2e01eadc9b51`); the Panel C data and provenance needed by `panelD/project_arbitrary.R` live in `panelD/source_panelC/`.
