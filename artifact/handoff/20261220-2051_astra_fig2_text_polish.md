# Fresh Astra Text-Polishing Handoff: `text/result/figure2.md`

- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (working-tree `text/result/figure2.md` after 2-round committee convergence atop HEAD `c473e8572d299842290c8e4240ed6abaa4749ec2`)
- **Workspace ID:** `wks_abf130d2b9ce4603`
- **Active Figure 2 versions (house rule `2026-12-18`):**
  - Active visual review target: `figure/fig2/figure2.png` (600 dpi)
  - Editable master: `figure/fig2/figure2.svg`
- **Target journals:** *Nature Methods*, *Nature Communications*, *Genome Biology* (plain, active English favoring geometric and statistical intuition over avoidable jargon)

## Scope & Strict Guardrails (Language-Polishing Check)

Per `AGENTS.md`: *"Language checks change wording only (report location, original, suggestion, reason) and flag, never fix, unsupported claims."*

You are a **fresh text-polishing reviewer** (`Advisor - Astra 6.3`). Please inspect `text/result/figure2.md` (alongside `figure/fig2/figure2.png`, `figure/fig2/caption.md`, and `text/result/figure1.md` for continuity) and deliver a thorough **wording-only polish review** focusing on:

1. **Smooth transitions between spoken English and mathematics:** Ensure every formula is preceded or framed by natural plain English rather than abrupt equation drops; eliminate clunky repetition (e.g., repeated phrases like `"row and column sums"`, `"profile"`, `"marginal"`, `"proportional"`, `"maps ... onto each other"`).
2. **Flow, rhythm, and conciseness:** Tighten verbose or heavy sentences (especially in the middle `Z` / SVD / weighted-distance paragraphs) so the section reads smoothly like a published *Nature Methods* / *Genome Biology* Results section—without sacrificing clarity or removing motivation.
3. **Hard user constraints (MUST NOT VIOLATE):**
   - Start directly from notation (`V = WH`) and introduce DualSimplex.
   - Declarative bridge from Paragraph 1 to Paragraph 2 (no rhetorical `"Could we...?"` question).
   - Keep the step-by-step motivation for *how* we arrive at `Z` (geometric mean + mutual mapping `Z \sqrt{\mathbf c} = \sqrt{\mathbf r}` and `Z^T \sqrt{\mathbf r} = \sqrt{\mathbf c}`).
   - **Zero em dashes (`—`)** anywhere in the file (en dash in `Sinkhorn–Knopp` is fine).
   - Keep the compressed 1-sentence coupling transition after `\Omega M X = \Sigma` flowing cleanly into `"Scaling is therefore a tunable choice..."`.
   - **No direct discussion of noise, noiseless, perturbation, residuals, depth-correction, or real data** in `text/result/figure2.md` (keep `V_{\mathrm{obs}}` as `"observed input matrix"` for Fig. 2E alignment, and keep the Fig. 1B,E bridge accurate without naming noise).
   - **Do NOT credit correspondence analysis (CA) or χ²** (recorded 2026-12-19 user decision; keep `"we use"`).
   - **Do NOT introduce or alter any mathematical claim** (preserve exact mathematical qualifiers: `"generally"`, `"can change"`, `"sum of the squared nontrivial singular values"`, `"For a common total T"`, `"close to one"`, `"illustrative, exactly factorizable"`). Flag any unsupported or mathematically loose wording rather than silently changing claims.

## Output Format

1. A structured line-by-line edit table (`Location | Original | Suggestion | Reason`) for every wording improvement (plus any flagged unsupported/loose claims, if any exist).
2. A **complete, drop-in polished text** of `text/result/figure2.md` incorporating your wording-only suggestions so the Lead can apply it cleanly and send it to a fresh Opus reviewer for final verification.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
