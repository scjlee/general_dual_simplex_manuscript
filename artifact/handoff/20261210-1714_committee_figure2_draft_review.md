# Committee Review: Redesigned Figure 2 Draft (2026-12-10)

Recipients: Committee — Opus 5.5 (`claude/claude-opus-5-5`, high, `profile=Advisor - Claude`) and Astra 6.2 (`codex/gpt-6.2-astra`, high, `profile=Advisor - Codex` override).
Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
Workspace ID: `wks_abf130d2b9ce4603`

## Task

Review the user's revised Figure 2 draft and provide concrete, actionable recommendations to strengthen how it communicates the theory behind Generalized DualSimplex.

### Files to inspect (read-only)

1. **User's CURRENT Figure 2 draft (PDF):** `/home/paseo/.paseo/uploads/upload_5410712a-a0d8-420b-a2b4-87c39124a165/261209_figure2_draft.pdf`
2. **High-resolution PNG render of the exact same CURRENT draft** (use if your viewer prefers PNG): `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/out/261210_figure2_draft.png`
   - *Important:* Do NOT inspect `out/261209_figure2_draft.png` as the target draft — that is an earlier superseded version. Review `out/261210_figure2_draft.png` / `upload_5410712a-a0d8-420b-a2b4-87c39124a165/261209_figure2_draft.pdf`.
3. **Canonical manuscript notation:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/README.md` (lines 90–115).
4. **Current manuscript figures for narrative continuity:**
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig1/figure1.png`
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/figure2.png`
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig3/figure3.png`
5. **Context on framing, CA literature, and decisions:**
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/artifact/20261209_novelty_and_figure2_3_redesign.md`
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/artifact/20261210_correspondence_analysis_simplex_literature.md` (Executive synthesis, lines 35–55)
   - Last 5 entries of `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/artifact/decisions.md` (readable directly or via `python3 script/decision-log.py artifact/decisions.md -r 5`).

### User's goals and constraints

- **Goal:** Redesign Figure 2 to convey the theory behind Generalized DualSimplex.
- **Two key messages Figure 2 MUST convey clearly:**
  1. The dual simplex link survives after any positive row and column scaling.
  2. We can estimate the affine simplex planes from the data.
- **Target journals:** *Nature Methods*, *Nature Communications*, or *Genome Biology* — prevent math-heavy jargon; make the concepts intuitive for quantitative biologists while keeping every mathematical claim and symbol accurate.
- **Scope:** The draft reuses elements from the current Figure 2 or uses placeholders (hatched boxes in Panel C). **Do not focus on art style.**
- **Hard constraint:** Do NOT run any analysis, simulations, or experiments.

### What to return

Keep your response concise, direct, and structured so positions can be compared cleanly across committee members:

1. **Verdict** on how well the current draft conveys Key Message 1 and Key Message 2 to a *Nature Methods / Nature Communications / Genome Biology* readership.
2. **Concrete mathematical, notation, and factual issues** in the draft (cite exact panel and text/formula/label).
3. **Conceptual, narrative, and jargon gaps** (where logical jumps, undefined steps, or dense math weaken either key message or weaken the bridge from Figure 1 to Figure 3).
4. **Actionable redesign suggestions**:
   - Panel structure, ordering, and role of Panels A–D (including how A, B, and C should connect logically, and whether/how the workflow Panel D should be integrated or revised).
   - How to convey Key Message 2 ("we can estimate affine planes from the data") intuitively without math-heavy jargon, including how "Correspondence analysis" should (or should not) be framed.
   - Which equations/notation to keep in the artwork vs move to the caption/Methods, ensuring 100% consistency with `README.md`.
   - What the Panel C scaling placeholders should depict (which 3 scalings, what visual cues show both *invariance of the linked dual simplices* and *what changes under scaling*, and how it leads into Figure 3).
5. **Key trade-offs / open questions** for the user to decide.

This is analysis only. Do NOT edit, create, or delete any files. Do NOT write code.
