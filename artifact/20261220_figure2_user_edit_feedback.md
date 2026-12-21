# Lead Critical Feedback on User-Edited `text/result/figure2.md`

- **Target reviewed:** Working-tree `text/result/figure2.md` (edited atop HEAD `c473e8572d299842290c8e4240ed6abaa4749ec2`, 1,120 `wc -w` tokens)
- **Active Figure 2 versions (house rule `2026-12-18`):**
  - Active visual review target: `figure/fig2/figure2.png` (600 dpi; opened directly earlier in this session)
  - Editable master: `figure/fig2/figure2.svg`
- **Companion sources checked:** `figure/fig2/caption.md`, `text/result/figure1.md`, `README.md`, `artifact/decisions.md` (2026-12-19 informal main-text decision), `artifact/20261219_figure2_simple_panels_notation_handoff.md`

---

## 1. What Works Well in the User's New Narrative

1. **Stronger opening arc (lines 3–6):** Starting directly with how DualSimplex works under uniform sums ($\widetilde V = (T/m)V_{\mathrm{ss}} = (T/n)V_{\mathrm{fs}}$ → one SVD with paired bases and constant leading singular vectors) and immediately contrasting it with the Fig. 1F failure mode creates a tighter, more compelling setup than the earlier backward-looking recap. Writing $\widetilde V = (T/m)V_{\mathrm{ss}} = (T/n)V_{\mathrm{fs}}$ also mirrors $\widetilde V = D_r V_{\mathrm{ss}} = V_{\mathrm{fs}} D_c$ cleanly.
2. **Simpler motivation path for marginal-weighted SVD (lines 8–39):** Keeping general multipliers $(\mathbf a, \mathbf b)$ out of the initial motivation lets the reader follow the Uniform vs. Expression contrast directly into $Z$, $\Phi$, $\Psi$, and marginal weighting without juggling extra symbols early.
3. **Appropriate scope cut on zero-pattern edge cases:** Removing *"When the pattern of zeros permits it"* from line 3 aligns with the 2026-12-19 decision (`artifact/decisions.md`) that main text may stay informal while Methods/Supplement state exact feasibility conditions.

---

## 2. Must-Fix Structural & Ordering Bugs Introduced by the Reorganization

Moving the two lines defining $\widetilde V = D_a V D_b$ and `"marginals"` down to lines 60–61 created two forward-reference bugs and one broken paragraph bridge:

1. **`"marginal"` is used five times before it is defined (lines 29, 30, 33, 35, 37 vs. line 61).**
   - Line 9 defines $\mathbf r = \widetilde V\mathbf 1$ and $\mathbf c = \widetilde V^T\mathbf 1$ as *"the row sum"* and *"the column sum."*
   - Lines 29, 30, 33, 35, and 37 then refer repeatedly to *"marginal factors,"* *"marginals,"* and *"marginal-weighted SVD."*
   - Line 61 finally defines *"the row and column marginals of $\widetilde V$"*—and redundantly re-states $\mathbf r = \widetilde V\mathbf 1$ and $\mathbf c = \widetilde V^T\mathbf 1$.
   - **Fix:** Define `"marginals"` right at line 9 (e.g., *"where $\mathbf r = \widetilde V\mathbf 1$ and $\mathbf c = \widetilde V^T\mathbf 1$ are the row and column sums (marginals) of $\widetilde V$"*) and delete line 61.

2. **`D_a` and `D_b` (and general positive diagonal scaling) are used at lines 41–58 before they are defined at line 60.**
   - Line 41 writes $\widetilde V = (D_a W)(H D_b)$, line 42 normalizes $D_a W$ and $H D_b$, line 35 refers to *"any positive scaling,"* and line 58 concludes *"the link holds for every positive diagonal scaling."*
   - Yet $\mathbf a, \mathbf b$ and $\widetilde V = D_a V D_b$ are not defined until **line 60**.
   - **Figure 2A friction as well:** `figure/fig2/figure2.png` Panel A prints *"Positive diagonal scalings: $D_a, D_b$; $\widetilde V = D_a V D_b$"* on the very first arrow cited at line 3.
   - **Proposed fix (preserving the user's goal #2):**
     - **Option 1 (recommended):** Keep Paragraphs 1–6 (lines 3–39) free of $D_a, D_b$ so the marginal-weighted SVD motivation stays focused on any matrix $\widetilde V$ with positive marginals (change *"for any positive scaling"* on line 35 to *"for any positive marginals"*). Then move line 60 (*"More generally, for positive row and column multipliers $\mathbf a$ and $\mathbf b$, let $\widetilde V = D_a V D_b$."*) to **line 41**, right at the start of the *"To see why the simplices remain linked"* paragraph. That fixes all forward references in lines 41–58 while keeping lines 8–39 completely uncluttered.
     - **Option 2 (alternative if Fig. 2A alignment takes priority):** Introduce $\widetilde V = D_a V D_b$ briefly in Paragraph 2 (line 9) right after Expression scaling, while leaving prescribed marginals and Sinkhorn–Knopp at line 60.

3. **Missing 1-sentence bridge between the Fig. 1F failure (line 6) and unequal sums (line 8).**
   - Line 6 ends Paragraph 1 on noisy variance dominance in Fig. 1F; line 8 jumps abruptly into *"Without equal row and column sums generally breaks this proportionality."*
   - **Fix:** Add one bridge question at the end of Paragraph 1 or start of Paragraph 2: *"Can we allow unequal row and column sums while preserving the link between the feature and sample simplices?"* (and signal the return to the noiseless model $V = WH$ if needed after citing noisy Fig. 1F).

---

## 3. Mathematical Precision & Terminology Issues

1. **Line 3 drops non-negativity of factors and positive sums:** *"rank-$k$ factorizable non-negative data $V = WH$ with $m$ features, $n$ samples"* does not state that $W$ and $H$ are non-negative with $k$ components (nor positive row/column sums, which are needed for $V_{\mathrm{ss}}, V_{\mathrm{fs}}$ and $D_r^{-1/2}, D_c^{-1/2}$). Suggest: *"For a rank-$k$ non-negative factorization $V = WH$ with $m$ features, $n$ samples, $k$ non-negative components and positive row and column sums..."* (informal, compact, and mathematically safe).
2. **Line 4 vs. Fig. 2A top:** $\widetilde V = (T/m)V_{\mathrm{ss}} = (T/n)V_{\mathrm{fs}}$ is exact; adding *", so $V_{\mathrm{ss}} = (m/n)V_{\mathrm{fs}}$"* explicitly matches the boxed equation printed in Fig. 2A top.
3. **Line 5 (*"leaving $k-1$ dimensional simplex planes"*):** Slightly imprecise—the remaining $k-1$ coordinates locate each profile inside its $(k-1)$-dimensional simplex (one plane in each space).
4. **Line 6 (Fig. 1F wording & evidence accuracy):** *"made noise in them dominated the observed variance"* has both a grammar slip (*"dominated"* → *"to dominate"*) and slightly softens the denominator (*"total observed variance"* per `text/result/figure1.md:62–66` and `artifact/20261217_figure1_verified_numbers.md` §4). Note also that low-expression features were already noise-dominated before scaling; uniform scaling upweighted them so their noise accounted for most of the *total* observed variance.
5. **Line 9 (*"the two profile matrices do not share the same decomposition"*):** Imprecise—the issue is that *one ordinary SVD of $\widetilde V$ no longer serves both profile matrices*, and its leading singular vectors are no longer both constant.
6. **Line 21 (*"use SVD of $Z$"*):** Needs *"one compact SVD of $Z$"* (matching line 28's $k$ nonzero singular values in $\Sigma$ and Panel B's caption).
7. **Line 55 (invertibility of $X$):** Jumps from $\Omega M X = \Sigma$ to $\Sigma X^{-1} = \Omega M$ without noting *"Because $\Sigma$ is nonsingular, $X$ is invertible."*
8. **Line 58 (*"singular values"*):** Should say *"nontrivial singular values"* (since $\sigma_1 = 1$ under every positive diagonal scaling).
9. **Line 62 (*"weight $a_i b_j/\sqrt{r_i c_j}$"*):** Conflicts with lines 33–35, which just defined *"weight"* as the profile squared-error weight ($r_i$ or $c_j$). Use *"entry multiplier $a_i b_j/\sqrt{r_i c_j}$"* (matching the prior committee's catch).

---

## 4. Grammar & Polish Notes (for the eventual polishing pass)

The user noted the text is intentionally unpolished for now; flagging these purely for completeness when polishing:
- **Line 3:** `"For a rank-k factorizable non-negative data"` → ungrammatical article (`"a ... data"`).
- **Line 5:** `"With the proportional property"` → `"Because of this proportionality"`.
- **Line 6:** `"made noise in them dominated"` → `"caused noise in them to account for most of the total observed variance"`.
- **Line 8:** `"Without equal row and column sums generally breaks this proportionality."` → missing grammatical subject (`"Allowing unequal row and column sums generally breaks this proportionality."`).
- **Line 9:** `"expression scaling scales V"` → `"Expression scaling rescales V"` (capitalized `"Expression"` matches Fig. 2A/2D and line 65); `"is the row sum ... is the column sum"` → plural `"are the row and column sums"` (vectors); break the 62-word sentence into two shorter sentences.

---

## 5. Questions for the Independent Committee Review

1. **Narrative arc evaluation:** Does opening with DualSimplex + proportionality + Fig. 1F failure (Paragraph 1) work better than the previous Fig. 1F-first bridge? Is the transition from noiseless DualSimplex (lines 3–5) → noisy Fig. 1F (line 6) → noiseless unequal sums (lines 8–39) smooth once a 1-sentence bridge question is added, or does bouncing noiseless → noisy → noiseless create confusion?
2. **Placement of $\widetilde V = D_a V D_b$:** Between **Option 1** (keep lines 8–39 free of $D_a, D_b$, introduce $\widetilde V = D_a V D_b$ at line 41 to launch the $\Omega M X = \Sigma$ proof) and **Option 2** (introduce $\widetilde V = D_a V D_b$ briefly in Paragraph 2 to match Fig. 2A's first arrow), which serves the reader better?
3. **Audit of Lead's feedback:** Did the Lead miss any mathematical, logical, or figure-alignment issues in the user's edited `text/result/figure2.md`, or overstate any point?
4. **Scope cut (zero-pattern feasibility):** Do you agree with the user's decision to remove the zero-pattern qualifier from line 3 and defer it to Methods/Supplement?
