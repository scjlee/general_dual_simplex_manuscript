# Committee: does Panel 2A explain itself? (Round 2, final: captions and revised versions)

Both reviewers read Round 1 blind. You agreed that Panel 2A shows what is done but not why, and that a reader can infer the reason only from Figure 1, with medium confidence.

All files are in `out/20261223_fig2A_committee/` (repository `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`). Do not open other project files.

**Step 1.** Read `round2/caption_figure1.md` and `round2/caption_2A_draft.md`. Look again at `round1/figure2A_draft.png`.

**Step 2.** Then open `round2/version_P.png` and `round2/version_Q.png`. They share one drawing and differ only in the title and the grey line under each example. They are rough mock-ups; ignore spacing.

## Facts to use

- Expression sums are the identity up to one constant. Matching bars are therefore correct and must stay.
- Under multiplicative noise (Mul), uniform scaling did not harm recovery, and the total noise share fell (Fig. 1F). A label that calls uniform sums harmful in general would be wrong.
- Whether other targets improve recovery is tested in Figure 3, not in Figure 2.
- Panels 2B-2D use the noiseless model V = WH. Panel 2E applies the method to perturbed data, V_obs.
- Later panels colour features brown and samples blue.

## Points the two of you left open

- **Form of the reason.** Reviewer A: one question above the diagram, "Can different target sums reduce the share of variance due to noise at low expression (Fig. 1F)?" Reviewer B: tags on the branches, "Uniform sums (Fig. 1: boosts low-expr. noise)" and "Non-uniform targets (avoid equalizing low-expr. rows)", plus "high → low expr." on the input bars.
- **Input matrix.** Reviewer B would replace V = WH with V_obs. Reviewer A listed the noiseless input as a possible misreading but proposed no change.
- **Colour.** Reviewer A warned that orange and blue bars may be read as W and H from Figure 1A.

## Answer in this order

1. **Caption test.** With the caption, is the original draft (`round1/figure2A_draft.png`) sufficient? Yes or no, and why.
2. **P or Q.** Which conveys the reason better to someone who sees only the image? Name the main flaw of each. "Neither" is allowed.
3. **Final wording.** Give the exact title and the exact line under each example that you would publish. Each must be true for all four noise models and must not promise that an alternative works better.
4. **Input label.** V = WH, V_obs, or something else? Decide, given what Panels 2B-2E use.
5. **Colour.** Do brown and blue remove the W/H misreading? If not, is it serious enough to change?
6. **The other reviewer.** State which of their points you now accept and which you still reject, with the reason.
7. **Remaining risk.** Name the most likely misreading that would survive your final version.

Be critical, including of P, Q and the draft caption. Report any claim in them that you consider false or unclear. Keep the answer under 500 words.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
