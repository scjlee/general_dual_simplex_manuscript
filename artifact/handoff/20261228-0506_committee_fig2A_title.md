# Committee request: a clear title for Figure 2A (Round 1)

Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`, Paseo workspace `wks_abf130d2b9ce4603`.

## Problem

The author wants the title of Figure 2A to say **why** we move away from uniform marginals, so that a reader coming from Figure 1 sees the connection at once. The author finds every title so far unclear:

1. "Row and column marginals need not be uniform" (says the result, not the reason)
2. "Uniform marginals can upweight low-expression noise, so we allow others" (now in the draft image)
3. "Uniform marginals can upweight noise, so we allow other choices"
4. "Why go beyond uniform marginals?"

The author did not say what exactly is unclear. Work that out first.

## Open these images

In `out/20261228_fig2A_title_committee/`:

- `figure1.png`: the figure the reader has just seen
- `figure2A_draft.png`: the panel
- `figure2_draft.png`: the whole Figure 2 draft

Sources: `text/result/figure1.md`, `text/result/figure2.md` (first section), `figure/fig1/caption.md` if present, `figure/fig2/caption.md`. The Figure 2 text and caption still say "sums" where the draft artwork says "marginals". Earlier discussion of this panel: `artifact/handoff/20261223-1445_committee_fig2A_what_vs_why_response.md`. Read it only after forming your own view.

## Constraints

- One line, bold 7 pt Liberation Sans, at most about 95 mm (roughly 70 characters).
- Readers: computational biologists who have seen Figure 1 but may not know the word "marginals".
- Must be true. At SNR 10, low-expression noise dominated observed variance after uniform scaling under clipped normal, Poisson and negative binomial noise, but not under multiplicative noise. Variance also moved to low-expression features without any noise.
- Must not claim that other marginals improve recovery; that evidence is in Figure 3. Must not suggest that Expression marginals are the recommended fix.
- The artwork uses "marginals" for row and column sums. You may argue against using the word in this title.
- Other panel titles: B "Any feasible marginals, one SVD for both simplices"; C "Geometry of generalized DualSimplex"; D "Both simplices remain recognizable under different scalings"; E "Generalized DualSimplex (GDS) workflow".

## Questions

1. What makes titles 1–4 unclear to this reader? Be specific about words and logic.
2. Brainstorm at least six titles that differ in approach, not only in wording.
3. Rank your best three. For each, say what a reader would understand from the title alone, whether it is accurate, and its main weakness.
4. Can a title alone carry the "why"? If not, name the smallest change to the panel's labels or notes that would, and give the exact wording. The grey note under "Uniform marginals" and the arrow label "Choose marginals (r, c)" may change.

Keep it under 600 words.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
