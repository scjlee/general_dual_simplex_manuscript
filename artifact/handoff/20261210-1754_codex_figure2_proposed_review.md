# Independent Review: Separate Proposed Figure 2 Revision

Recipient: Reviewer (`codex/gpt-6.2-sol`, high, `profile=Advisor - Codex`)
Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
Workspace ID: `wks_abf130d2b9ce4603`

## Scope (read-only)

Review the separate proposed revision of Figure 2 created without modifying the active `figure/fig2/figure2.svg` master:

1. Rendered 600 dpi PNG: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/figure2-proposed.png`
2. Master SVG: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/figure2-proposed.svg`
3. Generator: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/make_fig2_proposed.py`
4. Draft caption & provenance: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/caption_notes_proposed.md`
5. References for consistency:
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/README.md` (lines 90–115)
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/panelC/coordinates.csv` and `figure/fig2/panelC/project.R`
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/figure/fig2/figure2.png` (existing active version for comparison)

## What to verify

1. **Mathematical & notation accuracy:** Check every formula, symbol, bolding rule, and claim in `figure2-proposed.png`, `make_fig2_proposed.py`, and `caption_notes_proposed.md` against `README.md` (lines 90–115). Specifically check:
   - Panel A (`V = WH`, `Ṽ = D_a V D_b = W̃ M H̃`, hinge sentence, component corners `H̃`/`W̃`)
   - Panel B (`Ω M X = Σ_k`, constant first coordinate = 1, `"one valid triangle fixes the other (noiseless rank k)"`, projection vs deconvolution error mapping to Figs. 1 and 3, Correspondence Analysis framing in caption)
   - Panel C (headers, shared bracket note, caption description of `Uniform`, `Expression`, `Random feasible marginals`)
   - Panel D (workflow steps, `(r, c)`, `Ŵ, Ĥ`, bridge to Fig. 3)
2. **Data fidelity (Panel C & A→B tracking):** Verify that `make_fig2_proposed.py` reads `figure/fig2/panelC/coordinates.csv` accurately (no new simulation/analysis run), that component vertices 1, 2, 3 (`pure_feature1..3`, `pure_sample1..3`) match consistently across Panels A, B, and C, and that the tracked observations (`marker1.34`, `sample117` in Panel C; `feature_dot_099`, `sample_dot_052` in A→B) sit at their true positions.
3. **Visual / SVG quality:** Inspect `figure2-proposed.png` for any clipped, cramped, overlapping, or misaligned text/markers, and verify no files in `figure/fig2/figure2.*` or `panelC/` were altered.
4. **Target-journal communication:** Briefly verify whether Key Message 1 (dual simplex link survives any positive scaling) and Key Message 2 (affine planes can be estimated from data) read clearly for *Nature Methods / Nature Communications / Genome Biology* without unnecessary jargon.

## Output format

Return a concise **Verdict** (approve / approve with minor revisions / revise), **Findings** (with file and line or panel ID), and **Open questions**.

Read-only review. Do NOT edit, create, or delete any files, and do NOT run simulations or experiments.
