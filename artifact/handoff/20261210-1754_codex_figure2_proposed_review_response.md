# Review Response: Separate Proposed Figure 2 Revision (Codex)

Reviewer: Codex (`codex/gpt-6.2-sol`, high, `profile=Advisor - Codex`, archived agent `92506d74-d06d-4267-9b52-62222a7d86a1`).
Handoff: `artifact/handoff/20261210-1754_codex_figure2_proposed_review.md`.

## Verdict

**Revise.** The proposed layout makes the distinction between estimating the planes and fitting the corners clear. The rendered markers match their sources. Before adopting the figure, state the noiseless rank condition in the headline and clarify what positive scaling preserves.

## Findings

- **Panel A and headline** (`figure2-proposed.svg`, `figure_heading`, `A_fact_l1–l5`). Add "noiseless rank-k" and specify positive row and column scaling in the headline. In the caption, "for a fixed V" makes the claim that feasible totals fix Ṽ precise. Bold lowercase vectors and all-ones vector per README. Define corner labels explicitly as rows of H̃ and columns of W̃.
- **Panel B** (`B_hdr_l2–l3`, `B_link_gloss`, `B_link_meaning`, `caption_notes_proposed.md:9`). Specify `Σ_k` as the diagonal matrix of leading singular values. Clarify that uniqueness of the other vertex matrix holds in fixed coordinates with ordered vertices ("one valid vertex matrix determines the other"). In the CA sentence, attach uniqueness up to sign specifically to the leading singular-vector pair (repeated nontrivial singular values allow rotations within their shared subspace).
- **Panel B error labels and Panel D** (`B_step1_sub`, `B_step2_sub`, `D_estimate_H_label`, `caption_notes_proposed.md:11`). Call deconvolution RMSE end-to-end factor error (includes plane estimation). Use "coefficients" for `Ĥ` unless explicitly normalized to proportions.
- **Panel C** (`C_subtitle`, `C_shared_note`, `caption_notes_proposed.md:10,15`). Replace "keeps the same linked triangles" with "every pair satisfies the same link equation". Qualify "no reweighting" as "grand-total scaling" (CA still uses marginal weights). All six SVG plots match the saved CSV point coordinates, vertex numbering, and tracked IDs; A→B rings match designated schematic dots. Give the CSV commit in full (`516d87a3cce239d3acfdb87a6098f8fe5f0fc492`) and identify `337174d0...` as the reader and scaling build (archive generating commit unknown).
- **Visual and repository checks.** No text extends beyond canvas or main callout boxes; `ω₁` (`B_sample_vertex_1`) slightly crossed the right tinted plane border. No changes to active `figure/fig2/figure2.*` or `panelC/`.

## Open questions

- Should A–B and C share the same ring symbol? State explicitly in the caption that schematic and simulated panels track different observations.
- Does the workflow return `Ĥ` normalized to proportions, and under which convention?
