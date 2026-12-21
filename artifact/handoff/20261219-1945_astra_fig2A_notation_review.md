# Review request (Codex GPT-6.3-Astra): notation change and second-round edits to Panel 2A

Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (HEAD `ee44730d15199aebe89148efae9a285578ee4542`, with uncommitted work).

Open first: `figure/fig2/figure2_A_simple.png`, `figure/fig2/figure2_B_simple.png`, `figure/fig1/figure1.png`. Notation: `README.md`, "Mathematical Notation". Current use of `V` and `V*`: `text/method/method.md`, `text/result/figure1.md`.

## The user's proposal (verbatim)

> Few notation change that apply to all figure and text:
>   Define V = WH as factorizable non-negative data, and refer perturbed data directly. So we don't let reader have the impression that the method can be used in ideal condition.
>
> Few panel 2A, change:
>   1) Add text underneath expression sums box: "r: row sums; c: column sums; Vss: D_r^-1 V~; Vfs: V~ D_c^-1" to set notations.
>   2) Use a branch "Y" shape with 2 arrow head between V = WH and the 2 sums box. Put "Positive diagonal scalings: Da, Db" and "V~ = DaVDb" on top of the horizontal part of "Y".
>   3) In the uniform sums box, say "Vss = rho Vfs" and "constant scalar relation".
>   4) In the Expression sums, say "DrVss = VfsDc" and "no scalar relation".

We read the goal as: readers should not think the method works *only* in ideal conditions.

Decided, not for review: key messages only; 2B ends on the projection formulas; 2C shows the geometry; CA is not named here.

## Questions

1. Does the notation change reach its goal? What breaks, and which symbol should perturbed data carry?
2. For each of changes 1–4: is it correct, clear and worth its space? Derive the relations in 3 and 4 yourself.
3. Does the revised 2A lead naturally into 2B?
4. Only after answering 1–3, open `artifact/handoff/20261219-1945_lead_fig2A_notation_feedback.md`. For each Lead point: agree, disagree or modify, with a reason. What did the Lead miss?

Answer in at most 450 words, verdict first. End with the exact text you would print in 2A.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
