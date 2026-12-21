# Fresh Committee Review Request: New 6-Step Narrative Arc for Figure 2 & Bridge from Figure 1

- **Date:** 2026-12-19 15:11 (local)
- **Recipients:** Fresh Committee — `Advisor - Opus 5.5` (Claude Opus 5.5, high) and `Advisor - Astra 6.3` (Codex GPT-6.3-Astra, high)
- **Role:** Read-only review committee (at most 2 rounds per `AGENTS.md`: Round 1 independent review, Round 2 single reconciliation if material disagreements arise, preserving minority dissent if unresolved)
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (HEAD `ee44730d15199aebe89148efae9a285578ee4542`)
- **Read-only package reference:** `../general_dual_simplex` (HEAD `69f2b577787720e0595f7cd17d2318c22e84a67e`)
- **Workspace ID:** `wks_abf130d2b9ce4603`
- **Coexisting Figure 2 versions (explicitly named per house rule `2026-12-18`):**
  - **Current active visual review draft & editable master:** `figure/fig2/figure2_AB_draft.svg` / `.png` (Scope S1 — 2 panels, flat 2D triangles, no unit-total constraint; user hand-edited in `7a8e0c3` + uncommitted Dec 19 03:55 edit).
  - **Backed-up prior Figure 2 versions (in `figure/fig2/backup_20261218/`, commit `3a434f8`, reference only):** earlier promoted 4-panel master `figure/fig2/backup_20261218/figure2.png` and earlier cone draft `figure/fig2/backup_20261218/figure2-cone-draft.png`.
- **Supplied sources (please open visuals directly before commenting on them):**
  - `figure/fig1/figure1.png` and `figure/fig1/caption.md`
  - `text/result/figure1.md` (plus pending Figure 1 bridge edits recorded in `todo.md`)
  - `figure/fig2/figure2_AB_draft.png` and `figure/fig2/README.md`
  - `out/kleverov_2026_panel_d.png` (Kleverov et al., 2026 Panel d screenshot)
  - `README.md` (canonical notation table & general-`T` note) and `text/method/method.md`
  - `../general_dual_simplex/R/dso-scaling.R` (read-only check of implemented `ScaleDSO` modes)
  - Prior committee consensus records (for context, not authority—please evaluate independently): `artifact/handoff/20261218-1638_committee_fig2_messages_and_a2_review_response.md`, `artifact/handoff/20261218-2151_committee_fig2_a2_layout_and_fig1_bridge_edits_response.md`, `artifact/handoff/20261218-2306_committee_fig2_scope_reduction_and_kleverov_box_response.md`.

---

## 1. User's Verbatim Request & New 6-Step Figure 2 Outline

> I want to chage the narrative of figure2. The new arc is:
>   1) Describe DualSimplex use SVD on Sinkhorn-scaled matrix to find subspaces that link 2 simplex problem together.
>   2) But the proportional relation between V_ss and V_fs does not generally exist without Sinkhorn scaling.
>   3) But marginal-weighted SVD can find subspace which link 2 simplex problem similarly.
>   4) Provide this method survive after any positive scaling.
>   5) So we can use Sinkhorn-Knopp algorithm to find scaling to feasible target row and column sums.
>   6) State the GSD pipeline.
>
> Please review and provide critical feedback on the new outline, especially the bridge to figure 1. Then, send my outline and your feedback to committee for independent review.

*(Note: "GSD" in Step 6 is a typo for "GDS" = Generalized DualSimplex.)*

---

## 2. Lead's Critical Feedback (to Be Audited Independently Alongside the User's Outline)

Lead: Gemini 4 Neon. Please scrutinize **both** the user's 6-step outline **and** every claim in the Lead's feedback below. Push back hard wherever the Lead errs mathematically, over-complicates, misreads the bridge to Figure 1, or gives poor manuscript/figure-design advice for *Nature Methods* / *Nature Communications* / *Genome Biology*.

### A. What Is Strongly Improved by the New Arc

1. **Problem-driven, bottom-up storytelling beats the top-down Scope S1 order:**
   - The current `figure/fig2/figure2_AB_draft.png` opens top-down with *"Any positive scaling preserves the two-simplex structure"*, placing uniform totals on the left as a "special case" before a reader coming out of Figure 1 even understands *why* uniform totals were imposed in the first place.
   - The user's new arc starts directly from the reader's state at the end of Figure 1: **known baseline (DualSimplex, Step 1) $\to$ structural obstacle when relaxing uniform totals (Step 2) $\to$ mathematical resolution (marginal-weighted SVD, Step 3) $\to$ scaling generality (Step 4) $\to$ operational parameterization (Step 5) $\to$ full method (GDS pipeline, Step 6)**. As a Results narrative, this reads far more naturally and directly closes the "why did DualSimplex require uniform totals?" gap flagged in prior reviews.
2. **Qualifying Step 2 with "generally" is mathematically right:** Under unequal totals, $V_{\text{ss}} = \kappa V_{\text{fs}}$ fails in general (connected support forces uniform row and column totals, whereas disconnected support allows blockwise uniform exceptions).

---

### B. Critical Issues in the Bridge to Figure 1 (Top Focus)

1. **Opening repetition vs. causal handoff between `text/result/figure1.md` and Step 1:**
   - `text/result/figure1.md:5–7` *already* introduces DualSimplex (uniform Sinkhorn scaling $\to$ SVD subspaces $\to$ linked simplex vertices), and `text/result/figure1.md:71` currently jumps straight to *"motivate testing whether prescribing alternative row and column sum targets improves recovery in broader noise conditions."*
   - Splicing current `figure1.md` into the new arc creates **two friction points**:
     - **(a) Premature target-sum jump:** Line 71 already prescribes *"alternative row and column sum targets"* (which does not appear until Step 5 of the new Figure 2 arc!), skipping right past the logical question motivating Steps 1–3 (*"can we drop uniform Sinkhorn scaling at all?"*).
     - **(b) Cold restart at Step 1:** If Figure 2 Step 1 merely re-describes DualSimplex, it repeats `figure1.md:5–7`. Instead, Figure 1 should close by motivating **departing from uniform row and column totals** (without making a causal overclaim—remember Fig. 1 compares noise models under one scaling, not across scalings, and Uniform beats Expression under Mul), and Figure 2 Step 1 should immediately answer **why DualSimplex imposed uniform totals in the first place** (making $V_{\text{ss}}$ and $V_{\text{fs}}$ proportional so one SVD yields both simplex planes).
   - **Recommended division of labor:**
     - **End of Fig. 1 Results:** Note that under uniform Sinkhorn scaling, low-expression noise can dominate total variance and degrade subspace estimation under additive/count noise (while helping under multiplicative noise), motivating the question: *is uniform row-and-column scaling structurally required by the dual-simplex framework, or can the framework operate under alternative scalings?*
     - **Opening of Fig. 2 Results (Step 1 $\to$ Step 2):** Explain *why* DualSimplex used uniform Sinkhorn scaling (Step 1), announce the **shift from noisy simulation back to the noiseless rank-$k$ model** $V^* = WH$, and show what breaks when uniform totals are dropped (Step 2).
2. **Critical terminology collision: "Sinkhorn scaling" (Steps 1–2) vs. "Sinkhorn–Knopp" (Step 5):**
   - Steps 1–2 say *"Sinkhorn-scaled matrix"* / *"without Sinkhorn scaling"*, while Step 5 says *"So we can use Sinkhorn–Knopp algorithm to find scaling to feasible target row and column sums."*
   - Saying "without Sinkhorn scaling" in Step 2 and then "use Sinkhorn–Knopp" in Step 5 will confuse readers because both use the Sinkhorn–Knopp algorithm—the difference is **uniform** vs. **general (prescribed-marginal)** targets!
   - **Fix:** Use **"uniform Sinkhorn scaling"** (or **"uniform row and column totals"**) consistently across Figure 1 and Figure 2 Steps 1–2, reserving **"generalized / prescribed-marginal Sinkhorn–Knopp scaling"** for Step 5.
3. **Unannounced noisy $\to$ noiseless regime shift:**
   - Figure 1 studies noisy matrices $V = V^* + \varepsilon$ across SNRs $10^4$ to $1$; Steps 1–4 of Figure 2 are exact properties of a **noiseless nonnegative rank-$k$ factorization** $V^* = WH$ (with positive row and column totals). The bridge must explicitly signal this return to the noiseless model so readers do not assume marginal-weighted SVD eliminates noise by itself.

---

### C. Mathematical Precision Flaws in Steps 1–4

1. **Steps 1–3 understate what actually breaks without uniform totals (the "ordinary SVD already links the subspaces" trap!):**
   - Steps 1 and 3 describe the goal simply as *"find subspaces that link 2 simplex problem together"*.
   - **Mathematical problem:** Even on an unscaled noiseless rank-$k$ matrix $V^* = \widetilde{W} M \widetilde{H}$ with unequal totals $\mathbf{r}, \mathbf{c}$, an **ordinary compact SVD** $V^* = U_k \Lambda_k Q_k^T$ *already*:
     - spans the exact $k$-D row space of $V_{\text{ss}} = D_r^{-1} V^*$ and column space of $V_{\text{fs}} = V^* D_c^{-1}$ (because $D_r, D_c$ are invertible), AND
     - gives a diagonal vertex link $\widetilde{\Omega} M \widetilde{X} = \Lambda_k$ (with $\widetilde{\Omega} = U_k^T \widetilde{W}$, $\widetilde{X} = \widetilde{H} Q_k$).
   - **What actually breaks without uniform totals (and what marginal-weighted SVD actually restores):**
     - Under **uniform** totals ($r_i = T/m, c_j = T/n$), $V_{\text{ss}} = (m/n) V_{\text{fs}}$ AND the leading singular vectors of $\widetilde{V}$ are **constant** ($\propto \mathbf{1}_m, \mathbf{1}_n$). Thus one SVD places every normalized feature and every normalized sample at a **constant first coordinate**, flattening both $(k-1)$-D **affine simplex planes** onto axes $2..k$ *while keeping the vertex link diagonal* ($\Omega M X = \Sigma_k$, with constant first row of $\Omega$ and first column of $X$).
     - Without uniform totals, $V_{\text{ss}}$ and $V_{\text{fs}}$ are generally not proportional, and in ordinary SVD of $V^*$ the two simplex hyperplane normals ($Q_k^T \mathbf{1}_n$ and $U_k^T \mathbf{1}_m$) are **tilted across all $k$ axes** rather than aligned with axis 1 (and rotating them onto axis 1 generally destroys the diagonal link $\Lambda_k$; running separate SVDs of $V_{\text{ss}}$ and $V_{\text{fs}}$ neither guarantees constant leading singular vectors nor keeps one shared SVD).
     - **Marginal-weighted SVD** of $Z = D_r^{-1/2} V^* D_c^{-1/2}$ (the SVD underlying **correspondence analysis (CA)**, retaining the trivial first component—credit CA explicitly!) restores the canonical leading singular pair $(\sqrt{\mathbf{r}}/\sqrt{T}, \sqrt{\mathbf{c}}/\sqrt{T})$ with $\sigma_1 = 1$. With $\Phi = S_{1..k,\ast} D_r^{-1/2}$ and $\Psi = R_{1..k,\ast} D_c^{-1/2}$, both first coordinates are constant ($\Phi_{1i} = \Psi_{1j} = T^{-1/2}$—exact even under noise!) **and** the vertex link remains diagonal ($\Omega M X = \Phi V^* \Psi^T = \Sigma_k$).
   - **Also keep two guardrails:**
     - Do not imply marginal-weighted SVD solves vertex fitting or NMF nonuniqueness (fitting linked corners $(\Omega, X)$ remains a separate downstream step).
     - Make no uniqueness claim for $Z$ (say *"one marginal-weighted SVD provides..."*, per `20261218-1638` §2B).
2. **Step 4 ("survive after any positive scaling") risks confusing *what stays invariant* with *what changes*:**
   - Proof is clean and short: for any positive $\mathbf{a}, \mathbf{b} > 0$, $\widetilde{V} = D_a V^* D_b = (D_a W)(H D_b) = \widetilde{W} M \widetilde{H}$ remains a nonnegative rank-$k$ factorization with positive totals, so Step 3 applies identically and $D_a, D_b$ can be inverted afterward to recover $(W, H)$ (for the chosen factorization).
   - **Critical clarification needed:** Calling this *"survives"* without qualification risks implying the **SVD coordinates, subspaces, singular values $\Sigma_k$, or simplex shapes** are invariant to scaling. In fact, they **change** with $(\mathbf{a}, \mathbf{b})$ because $Z_{ij} = (a_i b_j / \sqrt{r_i c_j}) V^*_{ij}$! What is preserved is the **linked dual-simplex geometry** ($\Omega M X = \Sigma_k$ on flat $(k-1)$-D planes) and **invertibility back to $(W, H)$**; what *changes* is the entry weighting entering the SVD.
3. **Missing motivation link between Step 4 and Step 5 ("Why scale at all if Step 3 already works without scaling?"):**
   - Step 3 shows we do **not** need uniform Sinkhorn scaling; Step 4 shows the method works under **any** positive scaling; Step 5 says **"So we can use Sinkhorn–Knopp algorithm to find scaling to feasible target row and column sums."**
   - **Logical gap:** "Survives any positive scaling" gives *permission* to scale, not a *reason* to scale! A reader will immediately ask: *"If Step 3 works directly on unscaled $V^*$, why run Sinkhorn–Knopp at all?"*
   - **Fix (connects back to Fig. 1 AND forward to Fig. 3/4):** Insert one crisp bridge sentence between Step 4 and Step 5: *Because different positive scalings change how features and samples are weighted in the SVD ($Z_{ij} = (a_i b_j / \sqrt{r_i c_j}) V_{ij}$)—and uniform scaling actually improved accuracy under multiplicative noise in Fig. 1 while degrading it under additive/count noise—scaling shifts from a rigid mathematical requirement to a tunable weighting control.* (Optional one-sentence theorem from `20261218-1638` §2C in text / Methods: for connected support, varying positive scaling spans *all* positive row-and-column-weighted SVDs up to an overall constant.)

---

### D. Step 5 & Step 6: Package Mismatch, Feasibility, and Scope Tension with Scope S1

1. **Step 5 over-narrows "any positive scaling" to "only Sinkhorn–Knopp target marginals" — clashing with `GeneralDualSimplex`!**
   - In `../general_dual_simplex/R/dso-scaling.R` (`69f2b577`), `ScaleDSO` has 6 scaling types:
     - Only `"uniform"` and `"prescribed"` use `sinkhorn_prescribed(V, target_r, target_c)`.
     - `"expression"` ($a_i = 1/\sum V, b_j = 1$) and `"homoskedastic"` (from the leading singular triplet of $V$) use **no Sinkhorn–Knopp** (`sinkhorn = NULL`).
     - `"Landa"` and `"QVF"` run Sinkhorn on a variance proxy, then construct direct factors $(a, b)$ via the leading singular triplet of $Q = D_f V D_g$ (yielding induced marginals $(l^2, h^2)$ rather than user-prescribed targets).
   - **Fix:** Present **two complementary ways** to specify positive scaling in Step 5–6:
     1. **Direct positive scaling factors** $(\mathbf{a}, \mathbf{b})$ (always feasible for matrices without empty rows/columns; covers raw/expression scaling and variance-stabilizing/bi-whitening weights), **or**
     2. **Feasible target row and column totals** $(\mathbf{r}, \mathbf{c})$ solved via **generalized Sinkhorn–Knopp** (recovering DualSimplex when $r_i \propto 1, c_j \propto 1$, and allowing direct control of marginal mass weights).
   - Also briefly define **"feasible"** (positive $\mathbf{r}, \mathbf{c}$ with equal sums compatible with the zero pattern / support of $V$; tying cleanly to why empty rows/columns are removed first and why 4 clipped Normal runs broke uniform scaling in Fig. 1E–F).
2. **Step 6 ("State the GDS pipeline") — missing details & forward bridge out of Figure 2:**
   - Typo: `GSD` $\to$ `GDS`.
   - Must include: explicit **rank $k$** input, empty row/column removal (or positivity prerequisite), separation of **marginal-weighted SVD (plane estimation)** from **linked corner fitting $(\Omega, X)$**, and **factor reconstruction $(\widetilde{W}, M, \widetilde{H})$ + reverse scaling ($D_a^{-1}, D_b^{-1}$) and normalization** to $(\widehat{W}, \widehat{H})$.
   - Add a **neutral forward bridge** out of Step 6 (without locking in undecided Figure 3): *In noiseless mixtures every positive scaling recovers the exact linked structure while changing SVD entry weights; we next investigate how scaling choice affects recovery across noise regimes / datasets.*
3. **Major Scope / Layout Tension with Scope S1 (`figure/fig2/figure2_AB_draft.svg`):**
   - On 2026-12-18, the user narrowed Figure 2 to **Scope S1** (ultra-lean 2-panel theory figure `180 × 99 mm`, `figure/fig2/figure2_AB_draft.png`), explicitly demoting the GDS pipeline (formerly Panel 2D) to Methods or Figure 3A.
   - The new 6-step arc **brings both Sinkhorn–Knopp target scaling (Step 5) and the GDS pipeline (Step 6) back into Figure 2's narrative**.
   - **Critical design question for user & committee — distinguish Results-text arc vs. Figure 2 visual panels:**
     - **Option L1 (3-panel sequential Figure 2, ~130–145 mm tall — Lead's tentative preference if all 6 steps belong visually in Figure 2):**
       - **Panel A (Steps 1–2):** Uniform Sinkhorn scaling (proportional $V_{\text{ss}} = (m/n) V_{\text{fs}}$, ordinary SVD) vs. Without uniform scaling (unequal $\mathbf{r}, \mathbf{c}$, generally not proportional, $D_r V_{\text{ss}} = V^* = V_{\text{fs}} D_c$).
       - **Panel B (Steps 3–4):** Marginal-weighted SVD recovers flat linked simplex planes ($\Omega M X = \Phi \widetilde{V} \Psi^T = \Sigma$) and survives any positive scaling ($\widetilde{V} = D_a V^* D_b = \widetilde{W} M \widetilde{H}$) — reusing most of the user's hand-edited `figure2_AB_draft.svg` Panel B!
       - **Panel C (Steps 5–6):** Thin single-row GDS pipeline bar (~22–28 mm) mirroring Fig. 1A, showing both scaling entry routes (direct $(\mathbf{a}, \mathbf{b})$ OR feasible $(\mathbf{r}, \mathbf{c})$ via Sinkhorn–Knopp) $\to$ marginal-weighted SVD $\to$ fit linked corners $(\Omega, X)$ $\to$ recover & undo scaling $\to$ $(\widehat{W}, \widehat{H})$. *(Still keeps Uniform-vs-Expression scatterplots in Supplement!)*
     - **Option L2 (Split arc across text and figures — keep Figure 2 at 2-panel Scope S1):** Keep Steps 1–4 in Figure 2 (re-ordered left-to-right to match Steps 1 $\to$ 2 $\to$ 3 $\to$ 4) and put Steps 5–6 (Sinkhorn–Knopp + GDS pipeline) into Methods or Figure 3A, while keeping the full 6-step narrative in `text/result/figure2.md`. *(Risk: `text/result/figure2.md` describes a pipeline not shown in Figure 2.)*

---

## 3. Specific Questions for the Committee

Please inspect the supplied files (including opening `figure/fig1/figure1.png`, `figure/fig2/figure2_AB_draft.png`, and `out/kleverov_2026_panel_d.png`) and give your independent assessment on:

1. **Overall evaluation of the user's new 6-step arc:** Compared with the earlier top-down Scope S1 narrative (*"Any positive scaling preserves..."* $\to$ *"One marginal-weighted SVD identifies both planes"*), is this bottom-up DualSimplex $\to$ proportionality breaks $\to$ marginal-weighted SVD $\to$ survives any positive scaling $\to$ Sinkhorn–Knopp $\to$ GDS pipeline arc stronger or weaker for *Nature Methods* / *Genome Biology*? Are any of the 6 steps redundant, misordered, or missing a crucial logical step?
2. **Bridge to Figure 1 (top priority):** Audit both the user's Steps 1–2 and the Lead's proposed Fig. 1 $\to$ Fig. 2 handoff. What exact changes are needed in `text/result/figure1.md` (especially opening lines 5–7 and closing line 71) vs. the opening of `text/result/figure2.md` so there is zero repetition, zero causal overclaim, zero "Sinkhorn" terminology collision, and a smooth noisy $\to$ noiseless transition?
3. **Audit of the Lead's mathematical critiques (Steps 1–5):**
   - Check the Lead's linear-algebra claim about ordinary SVD of unscaled $V^*$ already spanning both $k$-D subspaces with a diagonal link $\widetilde{\Omega} M \widetilde{X} = \Lambda_k$, and verify the exact characterization of what uniform totals vs. marginal-weighted SVD uniquely/simultaneously accomplish (constant first coordinate on both $(k-1)$-D affine planes + diagonal link, exact constant first coordinate even under noise). Catch any error or overstatement!
   - Evaluate the Lead's critique of Step 3 $\to$ Step 4 ("survives" ambiguity) and Step 4 $\to$ Step 5 (missing motivation for scaling + over-narrowing to Sinkhorn–Knopp vs. `GeneralDualSimplex`'s `"expression"`, `"homoskedastic"`, `"Landa"`, `"QVF"` modes).
   - Check Kleverov et al. (2026) and Correspondence Analysis (CA) attribution under the new arc.
4. **Figure 2 visual architecture (Option L1 3-panel vs. Option L2 2-panel vs. another mapping):** Given that the user already hand-edited `figure/fig2/figure2_AB_draft.svg` (`180 × 95–99 mm`, Scope S1), how should the 6 narrative beats map onto Figure 2 panels vs. text/Methods/Figure 3? Recommend a concrete panel-by-panel structure (respecting NRJ 180 mm width, 5–7 pt text, and uncluttered visual hierarchy).

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
