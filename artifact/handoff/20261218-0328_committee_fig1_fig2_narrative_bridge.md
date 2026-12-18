# Committee Review: Figure 2 (Cone Design) and Narrative Bridge from Figure 1

- **Recipients:** Independent parallel reviews from:
  - **Claude Opus 5.5** (`high`, `profile=Advisor - Claude`)
  - **Codex GPT-6.3-Astra** (`high`, `profile=Advisor - Codex` settings with user model override `codex/gpt-6.3-astra`)
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_abf130d2b9ce4603`
- **Primary materials to inspect directly (read-only):**
  - `figure/fig1/figure1.png` (visually inspect the PNG image itself)
  - `figure/fig1/caption.md`
  - `text/result/figure1.md`
  - `figure/fig2/figure2-cone-draft.png` (the user confirmed this cone-design draft is the current main Figure 2; visually inspect the PNG image itself)
  - `figure/fig2/caption_notes_cone_draft.md`
- **Reference context (read-only):**
  - `README.md` (especially lines 90–115 for canonical mathematical notation)
  - `AGENTS.md` (manuscript writing and evidence standards)
  - `artifact/decisions.md` (specifically the 2026-12-17 entry noting that the marginal-scaling simulation figure was renumbered to Figure 4 and Figure 3 is reserved)

---

## Strict Boundaries

1. **No experiments and no checking saved numerical objects:** Do NOT run any R or Python script, do NOT inspect `.rds`, `.csv`, `.json`, or `/data/*` files to check numbers. This is a critical review of the narrative, logic, mathematics, visual design, and bridge between Figure 1 and Figure 2 based strictly on the rendered figures and manuscript/caption text listed above.
2. **Fresh independent judgment:** Do NOT read prior committee review files in `artifact/handoff/` or Lead commentary notes before forming your critique. Your Round 1 review should be completely independent.
3. **Inspect the actual images:** Open both `figure/fig1/figure1.png` and `figure/fig2/figure2-cone-draft.png` directly before making visual or layout claims.

---

## Review Tasks

Act as a rigorous computational-biology / mathematical-methods referee and scientific story editor. Evaluate:

1. **The narrative bridge from Figure 1 (`text/result/figure1.md` + `figure/fig1/figure1.png`) into Figure 2 (`figure/fig2/figure2-cone-draft.png` + `figure/fig2/caption_notes_cone_draft.md`):**
   - Does the ending of `text/result/figure1.md` (and the setup in P1–P4) properly motivate Figure 2? Where are the logical leaps, whiplash moments, missing premises, or terminology mismatches across the Fig. 1 → Fig. 2 boundary?
   - Does Figure 2 answer the question Figure 1 raised, or is there an unstated intermediate question (e.g., why uniform scaling was used originally and what mathematically breaks when departing from it)?
   - What does Figure 2 hand off forward (given that Figure 3 is reserved and Figure 4 holds the marginal-scaling simulation comparisons)?

2. **Critical evaluation of Figure 2 (`figure/fig2/figure2-cone-draft.png` and `figure/fig2/caption_notes_cone_draft.md`):**
   - **Panel-by-panel mathematical, conceptual, and visual audit (Panels A–E):**
     - Does the cone-to-simplex progression (Panels A → B) earn its visual space and clarity for manuscript readers, or does it create redundancy, visual confusion, or bury the core message?
     - Are the logical arrows, equations, notation, and labels across A → B → C → D → E self-consistent and readable without hunting through `README.md` or the caption?
     - Check for mathematical leaps, undefined terms/subscripts, or over-narrow framing (for example, how scaling factors `(D_a, D_b)` vs. target totals `(r, c)` and Sinkhorn–Knopp are presented in A, D, and E; how `Z` is introduced in C; what Panel D actually communicates coming out of Fig. 1's noise failure).
   - **Visual craft & figure–text consistency:** Flag mismatches between `figure1.png`, `text/result/figure1.md`, `figure2-cone-draft.png`, and `caption_notes_cone_draft.md` (including citations, axis symbols, stale figure numbers, and layout/readability issues).

3. **Prioritized verdict and concrete recommendations:**
   - Give an overall verdict on (a) the Fig. 1 → Fig. 2 narrative bridge and (b) the current cone-design Figure 2.
   - Rank your findings by impact (major structural/narrative issues vs. moderate mathematical/visual clarity issues vs. minor polish/housekeeping).
   - Propose concrete, actionable structural options for strengthening both the bridge text (end of Fig. 1 / opening of Fig. 2) and Figure 2 itself.

This is analysis only. Do NOT edit, create, or delete any files. Do NOT write code.
