# Panel 2C basis review — Claude Opus 5.5

Agent c84ec7e5-879e-4232-99f3-87195d6ea0e1. Reviewed version saved as out/20261219_figure2C_review/figure2_C_simple_edit06.svg. The final draft names uniform row and column sums, omits dots clipped by arrows, and describes arrow directions and schematic lengths in figure/fig2/README.md.

Read README.md first. Repo /workspace/dual_simplex_functional/general_dual_simplex_manuscript PASEO_WORKSPACE_ID=wks_abf130d2b9ce4603. Fresh review of figure/fig2/figure2_C_simple.png (review) and matching SVG master, script /tmp/fig2c_basis.py (static only). User asks all six reconstruction formulas, first projection direction connected from origin, second and third bases added back. Check this explicitly uniform-sums illustrative geometry with general center equations; rows h tilde and x and columns w tilde and omega per figure README. All arrows show directions only, 2 and 3 translated to the plane. Propose concise fix if needed, within 200 words. No other panels. Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.

**Verdict: the panel is mathematically sound, and no geometry change is needed. Two wording fixes are needed.**

**Checks**
- All six reconstruction formulas are present and correct: `h̃_j = x_j Ψ D_c` and `w̃_j = D_r Φᵀ ω_j`. The centre equations hold for general sums.
- `Ψ₁` and `Φ₁` start at the origin and meet the planes at right angles. Bases 2 and 3 are restored, translated to the plane and orthogonal in 3D.
- Bases 2 and 3 lie in the planes only because `c` and `r` are uniform. In general, the in-plane directions are `Ψ₂,₃ D_c` and `Φ₂,₃ D_r`, so the uniformity note must stay.

**Fixes**
1. "Uniform sums" could be read as "profiles sum to one". Use "Geometry shown for uniform **r** and **c**".
2. Nothing says the arrows show direction only. Add to the caption: "Arrows show directions, not lengths; arrows 2 and 3 are translated to the plane. `T` is the sum of all entries of `Ṽ`."

`figure/fig2/README.md` is also stale. It calls the short arrows perpendicular to the planes and omits the uniform case.

**Optional:** the white arrow halos partly clip one dot near each `Ψ₂`/`Φ₂`–`Φ₃` arrow; drop those dots.

**Evidence:** I opened the PNG image. I read the SVG and script as source, and the PDF as text only. The SVG text and the coordinates I spot-checked match the PNG, but I did not re-render it. No finished Panel C caption was supplied.
