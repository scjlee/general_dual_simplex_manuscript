# Review request (Codex GPT-6.3-Astra): user's hand-drawn Panels 2A–2B

Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (HEAD `ee44730d15199aebe89148efae9a285578ee4542`, with uncommitted work).

## User's instructions

- 2A covers narrative Steps 1 and 2. 2B covers Step 3.
- Show only the key messages. Do not place every detail in the figure.
- Do not credit correspondence analysis (CA) at Step 3. A dedicated figure and text will connect them later. This is decided; do not reopen it. Do flag wording that would become misleading because of it.

Steps: (1) under uniform row and column sums, the row-normalized view `V_ss` and column-normalized view `V_fs` are proportional, so one ordinary SVD serves both simplex planes; (2) when sums vary they are generally not proportional, so that shortcut fails; (3) one marginal-weighted SVD gives projections for both planes.

## Read in this order

1. Open `out/20261219_fig2_hand_drawing/drawing.png` (the user's drawing; ignore the crossed-out sketch at top left). Form and write down your own verdict first.
2. Open `figure/fig2/figure2_AB_proposed.png` (current proposed version) and `figure/fig1/figure1.png` (the preceding figure).
3. Check notation against `README.md`, "Mathematical Notation". Full step wording: `artifact/handoff/20261219-1511_committee_fig2_new_narrative_arc_response.md`, section 3 (its CA advice is overridden).
4. Only then read the Lead's feedback: `artifact/handoff/20261219-1905_lead_fig2_hand_drawing_feedback.md`.

## Transcription of the drawing (correct it if you read it differently)

- A: matrix `V = WH`, with arrows to two boxes. "Uniform Sum": small matrix with equal row and column bars. "Expression Sum": small matrix with unequal bars. The right half of each box is empty.
- B: arrow into "Marginal-weighted SVD", `D_r^{-1/2} Ṽ D_c^{-1/2} = S^T Σ R`; arrow into "Projections", `Φ = S D_r^{-1/2}`, `Ψ = R D_c^{-1/2}`.

## Questions

1. Does the drawing alone deliver Steps 1–3 to a computational biology reader? What is the least that must be added, and what can still be removed?
2. Is anything in the drawing mathematically wrong, undefined or misleading?
3. For each numbered Lead point: agree, disagree or modify, with a reason. In particular: do the `∝` / `not ∝` tiles (point 1) and the triangles (point 3) earn their space, or do they bring back the detail the user wants gone? Is leaving `Ω M X = Σ` out of 2B right?
4. What did the Lead miss?

Answer in at most 500 words: verdict first, then the points by importance, then a one-paragraph description of the panel you would draw.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
