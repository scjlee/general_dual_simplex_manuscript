# Review brief: revised text for Figure 2

Repo: /workspace/dual_simplex_functional/general_dual_simplex_manuscript. Fresh context. Read `AGENTS.md` first.

**Review target:** the uncommitted `text/result/figure2.md`. Compare with `git show HEAD:text/result/figure2.md` (HEAD 6a76a698432ae548855494fe8cd458c1a295fbde).
**Consult:** `figure/fig2/figure2.png` (open it), `figure/fig2/caption.md`, `figure/fig2/figure2_sources.md`, `text/result/figure1.md` (the preceding section), and `figure/fig1/figure1.png` for the cited panels.

## What changed

- New opening: uniform sums, their effect on low-expression features, choosing sums instead, Sinkhorn–Knopp for any feasible pair, Expression as the simplest example, one hint about Landa's bi-whitening.
- Uniform mechanics and the motivation for `Z` now follow the opening.
- The SVD of `Z` is separated from the marginal-weighted SVD of `Ṽ`.
- Original axes and rescaled axes are separated when describing perpendicular directions.
- "Masses" became "component totals"; the 2D sentence describes the new example.

## Questions

1. Mathematics: derive each changed formula and statement yourself. Look especially at `Ṽ = D_r Φᵀ Σ Ψ D_c` and its orthonormality conditions; singular value 1 and the Perron–Frobenius sentence (no claim of a unique leading pair); which directions are perpendicular to or in the simplex planes, and in which axes; whether `Ω` and `M` follow from `X`; existence and uniqueness of the scaled matrix; and the multiplier `a_i b_j / sqrt(r_i c_j)`.
2. Evidence: does each claim in the opening match Figure 1 and `text/result/figure1.md`, including scope (three of four noise models) and the panel citations? Is the Landa sentence fair, given that Landa's sums are a result of its multipliers rather than a target chosen beforehand?
3. Does the text agree with the panels, caption and notation of Figure 2?
4. Story: does the opening lead from Figure 1 into the choice of sums, and does "Uniform sums, however, have a useful property…" motivate `Z`? Name redundant or unclear sentences.

Report: verdict (accept / accept with changes / reject), then each finding with location, original wording, proposed wording and reason, marked as error, overclaim or optional.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
