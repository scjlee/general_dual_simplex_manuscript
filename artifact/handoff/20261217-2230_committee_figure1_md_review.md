# Committee Review: Revised Figure 1 Main Text (`text/result/figure1.md`) and Caption (`figure/fig1/caption.md`)

- **Recipients:** Independent parallel reviews from:
  - **Claude Opus 5.5** (`high`, profile `Advisor - Claude`)
  - **Codex GPT-6.3-Astra** (`high`, `Advisor - Codex` settings with user model override `codex/gpt-6.3-astra`)
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_eae2eb8dafb28fa0`
- **Primary file under review:** `text/result/figure1.md`
- **Companion edited file to audit for consistency and accuracy:** `figure/fig1/caption.md`
- **Reference files (read-only):**
  - `figure/fig1/figure1.png` (current Figure 1 artwork)
  - `figure/fig1/panelB/input_data.rds`, `panelC/input_data.rds`, `panelD/input_data.rds`, `panelD/standalone/spectra.rds`, `panelE/input_data.rds`, `panelF/input_data.rds`
  - `figure/fig1/figure1_components.Rmd`
  - `artifact/20261217_figure1_verified_numbers.md` (Lead's verification note—verify independently from the `.rds` inputs, do not trust blindly)
  - `artifact/handoff/20261217-2155_committee_figure1_main_text_review_response.md` (prior committee review record)
  - `README.md` (lines 90–115, canonical notation) and `AGENTS.md` (evidence & writing standards)

---

## Context

Following the prior committee review of the user's initial draft (`result_figure1.pdf`), the user confirmed:
1. Supplementary Figure 1 does not exist yet (so the revised draft omits the unwritten reference).
2. Saved Figure 1 numbers and edge cases should be checked against the plotted panel inputs and archive (done in `artifact/20261217_figure1_verified_numbers.md`).
3. `figure/fig1/caption.md` should be cleaned up (`bi-whitening` → `marginal-weighted matrix`, clarified covariance omission, `W` units, bin definition, and 16-run Normal exclusion), while holding off on any new within-bin plot.
4. A revised Figure 1 Results draft should be written to `text/result/figure1.md` and sent back to the committee for independent verification and critical review.

---

## Review Tasks

Please review `text/result/figure1.md` (and check `figure/fig1/caption.md` alongside it) independently across four dimensions:

1. **Independent numerical & factual audit:**
   - Independently verify every quoted number, range, ratio, fold-change, rounding (rounded from unrounded values; upper bounds rounded up), and factual claim in `text/result/figure1.md` and `figure/fig1/caption.md` directly against `figure/fig1/panelB–F/input_data.rds`, `figure/fig1/panelD/standalone/spectra.rds`, and `figure/fig1/figure1_components.Rmd` (read-only terminal inspection of `.rds` files is permitted; do NOT run simulations or modify any files).
2. **Scientific, mathematical, and causal rigor (`AGENTS.md`):**
   - Check whether every causal claim, scope boundary, and mechanistic statement is strictly supported by Figure 1 (including P2 error onset/plateau wording, P3 oracle projection vs. deconvolution and factor-coupling language, P4 spectral separation & NB SNR $10^1$ nuance & Mul improvement, P5 variance redistribution & bin wording, and P6 per-feature SNR invariance & covariance wording).
   - Check whether any subtle flaw remains (e.g., row scaling *only* vs. simultaneous row-and-column Sinkhorn scaling in P6's "Multiplying a feature row by a scaling factor..." sentence!).
3. **Readability, density, and manuscript polish:**
   - Is `text/result/figure1.md` clear, readable, and appropriately paced for a computational biology / bioinformatics journal Results section, or is any paragraph overcrowded with inline numbers / parentheticals?
   - Check alignment between `text/result/figure1.md`, `figure/fig1/caption.md`, `figure/fig1/figure1.png`, and `README.md` notation.
4. **Verdict & concrete edits:**
   - Return a clear verdict (**approve**, **approve with minor revisions**, or **major revision**), prioritized findings with exact file and line numbers, and concrete line-level replacement wording where changes are needed.

Note: Read-only terminal commands to inspect existing `.rds` files for number verification are permitted, but do not run simulations or save/create any script or code files.

This is analysis only. Do NOT edit, create, or delete any files. Do NOT write code.
