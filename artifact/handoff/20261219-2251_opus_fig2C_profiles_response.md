# Normalized profile draft of Panel 2C — Claude Opus 5.5

Agent fff5431b-6fd6-4ad8-8b26-b7c378431429. Reviewed preview saved as out/20261219_figure2C_review/figure2_C_simple_edit04.svg. The final artwork includes the three polish suggestions. The arrows indicate directions only.

Repo /workspace/dual_simplex_functional/general_dual_simplex_manuscript PASEO_WORKSPACE_ID=wks_abf130d2b9ce4603. Fresh single reviewer check of revised figure/fig2/figure2_C_simple.png (review target) and matching SVG master. Read README.md first. Current schematic in normalized profile space supersedes weighted fig2 README. See /tmp/fig2c_profiles.py for static inspection. Check the rendered label/formula correctness and local normal. Left h tilde and x indexed symbols denote rows, right w tilde and omega columns, to be specified in caption. Only 2C. Short answer please. Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.

**Verdict: 2C passes. I found no formula errors, and the local normals are correct.** There are no blocking issues, only three optional polish points and some caption points.

**Formulas** (checked by hand against the root `README.md` notation, in the noiseless rank-k case)

- **First coordinate:** Ψ₁,∗ᵀ = 1/√T and V_ss **1** = **1**, so every feature has first coordinate 1/√T. The same holds for samples with Φ₁,∗ᵀ and V_fs. This is the correct normal for unweighted profiles.
- **Corners:** h̃₁ = x₁ΨD_c (row) and w̃₁ = D_rΦᵀω₁ (column) have matching dimensions. Both follow from ΨD_cΨᵀ = I and ΦD_rΦᵀ = I.
- **Centre box:** Ṽ = W̃MH̃, ΩMX = ΦṼΨᵀ = Σ and both reconstructions are correct for any T. Σ must be the compact k×k matrix, because the root `README.md` defines Σ as n×n.

**Geometry** (from the SVG coordinates and the script's camera)

- **Plane:** the construction puts each triangle on the unit-sum plane of the three drawn axes. Inverting the projection under that constraint gives all six corners positive coordinates.
- **Normal:** both arrows follow the projection of (1,1,1), with a slope of about −0.588. They are therefore true 3D normals, even though they do not look perpendicular to the edges on the page.
- **Right-angle mark:** it correctly joins the normal to an in-plane direction.

**Optional polish**

1. The T in 1/√T looks the same as the transpose T nearby. An italic scalar T would separate them.
2. The right-angle mark seems to float because no in-plane line is drawn from the arrow's base. A short tangent stub would anchor it.
3. The main identity sets matrices in bold, but the lines below do not. House notation reserves bold for vectors, so regular weight would be more consistent.

**Caption should state**

- h̃ⱼ and xⱼ are rows; w̃ⱼ and ωⱼ are columns. This departs from the bold-lowercase column-vector rule, and w̃ⱼ and h̃ⱼ are not the sum vectors **w** and **h**.
- T = ΣᵢⱼṼᵢⱼ, and Σ is compact (k×k).
- Arrows show direction only. Their length is not 1/√T, and neither is the plane's distance from the origin.
- The views are schematic: three of n or m axes plus an ellipsis, k = 3, and a thinned subset of dots.

`figure/fig2/README.md` already covers the row/column symbols, T, compact Σ and the illustrative status. Carry these into the final caption.

**Materials**

- **Opened as an image:** `figure/fig2/figure2_C_simple.png` only, displayed at reduced size (2576 of 4252 px wide).
- **Read as source:** `figure2_C_simple.svg`, `/tmp/fig2c_profiles.py` and the root `README.md`. I also searched the text of the 2A and 2B SVGs and `figure/fig2/README.md`. The PNG matches the SVG in content and layout.
- **Not opened or checked:** the 2C PDF, the archived cone draft and its JSON, and text bounds in Inkscape. I did not trace corner or dot positions back to the archive.
