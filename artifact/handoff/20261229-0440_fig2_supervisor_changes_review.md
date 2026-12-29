# Review of the Figure 2 notation changes (2026-12-29)

Reviewer: Paseo profile "Advisor - Astra 6.3" (`codex/gpt-6.3-astra`; it named itself "GPT-6 Codex"). It opened the current and previous `figure2.png` and two zooms, and inspected both SVG sources, the edit script, the caption and README diffs, and `text/result/figure2.md`.

- Passed: every rewritten formula keeps the original inverses, square roots, marginals, order and transposes; no `M`, `D_r` or `D_c` is left in the artwork or caption by mistake; no visible overlap, clipping or misalignment.
- Theorem: `text/result/figure2.md` lines 71–86 derive the link correctly, but no named theorem gathers the assumptions and conclusion. The reconstruction identities in 2C and the mutual determination claim (line 84) have no explicit proof. Open.
- Notation: the Results still use `M`. Open.
- Caption C: give the size of `D` to separate it from `D_a`, `D_b` and `D_x`. Applied (`k × k`).
- Caption B: say in words what `D_x = diag(x)` means. Not applied, to stay under 300 words.
