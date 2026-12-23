# Fresh review: promoted Figure 2 (Panels A–C, labels in D–E, caption)

Review the changes for mathematical correctness and for agreement between figure, caption and notes. Derive results yourself; do not take the statements below on trust.

Open: `figure/fig2/figure2.png`; `figure/fig2/caption.md`; the first section of `figure/fig2/README.md`; the last entry of `artifact/decisions.md`; `text/result/figure2.md`; `text/result/figure1.md` (from "Next, we tested whether") ; `text/method/method.md` (first two sections). Previous version: `git show HEAD:figure/fig2/caption.md`. Open `figure/fig1/figure1.png` for the 1A colours and Fig. 1F.

Check:

1. **Rescaled axes (2C).** Sample axis `j` is divided by `√c_j` and feature axis `i` by `√r_i`. Claim: for any feasible sums, the directions labelled `ψ_i` and `φ_i` are then the orthonormal rows of `R` and `S`; directions 2 to `k` lie in the simplex planes; direction 1 is normal to its plane and meets it at the (weighted) mean profile; the coordinates along them equal those of `V_ss Ψᵀ` and `Φ V_fs`. Is it acceptable to label these directions `ψ_i`, `φ_i`, given the caption? Is anything drawn inconsistent with the claim, including the right-angle mark and the angles between axes?
2. **`M`.** "Diagonal matrix M: component totals in Ṽ". Is it correct for any grand total, and is it clear?
3. **All formulas and titles** in A–C, "holds for every feasible choice of sums" in D, and "Fit linked vertices" in E.
4. **Every caption sentence**: correct, supported and consistent with the artwork. In particular: the definition of feasible sums, the three-of-four noise models statement against Fig. 1F, "Expression needs only one constant", "leading singular vectors are taken positive", and D's retained parameters against the previous caption.
5. **Main text.** List each sentence of `text/result/figure2.md` that now disagrees with the figure (for example, references to Fig. 2A–D or the name "marginal-weighted SVD"). Do not rewrite the text.
6. Anything misleading, clipped or too small at 180 mm width.

Give a verdict (accept, accept with changes, or reject). List findings as "must fix" or "optional", each with location, the problem, and exact replacement wording. Do not invent problems. Under 600 words.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
