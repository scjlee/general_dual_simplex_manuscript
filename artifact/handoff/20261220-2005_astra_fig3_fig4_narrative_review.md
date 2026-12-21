# Independent Review Request (Advisor - Astra 6.3): Restoring Figure 4 as Figure 3, CA/Education Figure 4, TCGA Figure 5, and Bridge from Figure 2

- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (HEAD `c473e8572d299842290c8e4240ed6abaa4749ec2`, with working-tree edits on `text/result/figure2.md` and `figure/fig2/figure2.png`)
- **Workspace ID:** `wks_693d7232ef14b49a`
- **Read-only package reference (if needed):** `../general_dual_simplex` (version 0.49.0, HEAD `69f2b577787720e0595f7cd17d2318c22e84a67e`)

## User's Request & New 5-Figure Plan

The user asked for critical feedback on `text/result/figure2.md`, `figure/fig4/figure4.png`, and their stale Figure 3 and Figure 4 text (pre-extracted from uploaded `fig3-4.pdf` into `out/fig3-4/`), and explicitly asked to send both the Lead's feedback and the user's text to **Astra 6.3** for an independent review.

**User's new plan:**
1. Restore current Figure 4 (`figure/fig4/figure4.png`) as **Figure 3**.
2. Dedicate **Figure 4** to the **correspondence analysis (CA) connection** using **classical contingency education data**, touching on **Poisson noise** and referencing the result in **Figure 3**.
3. Dedicate **Figure 5** to **real TCGA data analysis**.

**Core questions to evaluate:**
- Critical review of the stale Figure 3 and Figure 4 text against `figure/fig4/figure4.png` and saved data (`figure/fig4/panel*/input_data.rds`).
- Evaluation of the **bridge from `text/result/figure2.md`** into restored Figure 3.
- Evaluation of the **entire 5-figure narrative arc** (including Figure 4 CA/education/Poisson design, ordering of Figures 4 vs. 5, and bridge to real TCGA data in Figure 5).
- Independent audit of the Lead's feedback: agree, disagree, correct, or expand.

## Read in This Order (To Preserve Independence)

1. **Primary materials first (form your own critical verdict before reading Lead feedback):**
   - `text/result/figure2.md` (working-tree polished Figure 2 text)
   - `figure/fig4/figure4.png` (active visual review target; editable master is `figure/fig4/figure4.svg`)
   - `out/fig3-4/page-1.png` and `out/fig3-4/page-2.png` (pre-extracted images of the user's stale Figure 3 & 4 PDF; note that `out/fig3-4/text.txt` drops embedded math formulas, so read the PNG pages directly for equations!)
   - Supporting context as needed: `text/result/figure1.md`, `figure/fig2/figure2.png` (active review target; master `figure/fig2/figure2.svg`), `figure/fig4/README.md`, `figure/fig4/extract_data.R`, `figure/fig2S/figure2S.png` and `figure/fig2S/README.md`, `README.md` (Mathematical Notation), and saved RDS inputs in `figure/fig4/panel*/input_data.rds` or `figure/fig2S/panel*/input_data.rds` if verifying numbers.
2. **Only AFTER forming your own view, read the Lead's critical feedback:**
   - `artifact/handoff/20261220-2005_lead_fig3_fig4_narrative_feedback.md`

## Specific Questions to Answer

1. **Stale Figure 3 text vs. `figure/fig4/figure4.png`:** What factual, mathematical, statistical, or graphical errors/gaps do you find? Check every numerical/qualitative claim (especially Mul noise, Normal spectra/variance, Landa vs. Expression, and binning/baseline/axis issues).
2. **Bridge from `text/result/figure2.md` to restored Figure 3:** Does `text/result/figure2.md` hand off cleanly to restored Figure 3? What exact gaps, terminology mismatches, or missing conceptual links need repair?
3. **Stale Figure 4 (CA) text & planned Figure 4 (CA + classical contingency education data + Poisson noise + Fig. 3 reference):**
   - Audit every equation and claim in the stale CA text (`out/fig3-4/page-2.png`).
   - Evaluate the statistical soundness of the CA ↔ Poisson noise bridge from Figure 3.
   - Evaluate using a classical contingency education dataset as main Figure 4: what makes it succeed vs. fail in *Nature Methods* / *Nature Communications* / *Genome Biology*?
4. **Entire 5-figure narrative arc (`Fig 1 → Fig 2 → Fig 3 (sim) → Fig 4 (CA/education) → Fig 5 (TCGA)`):**
   - Evaluate pacing, coherence, CA attribution timing (keeping in mind user previously chose not to put CA in Figure 2 artwork), and ordering (`4 = CA/edu, 5 = TCGA` vs. `4 = TCGA, 5 = CA/edu`).
   - What must Figure 5 (TCGA) establish, and what data-model tensions (raw counts vs. depth-corrected TPM/CPM, NB overdispersion, sum-to-one `H`) must be bridged from Figures 2–4?
5. **Audit of Lead's feedback:** For each major Lead point, state clearly whether you **agree, disagree, or modify**, call out any Lead overclaims or inaccuracies, and highlight anything important the Lead missed.

Keep your response concise, structured, and concrete (result first, then prioritized findings and concrete recommendations).

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
