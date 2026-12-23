# Committee: would an additional panel help explain why Figure 2 changes the row and column sums?

You are a critical reviewer for a computational biology methods journal. You skim figures before reading any text.

Images are in `out/20261223_newpanel_committee/` (repository `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`). Open only the files named below, in the order given. Do not open README files, manuscript text, the decision log or other handoff notes. This overrides the usual instruction to read `README.md` first. Declare any prior knowledge of the project.

## Step 1. Read the current story, without the new panel

Open `figure1_relabelled.png`, then `figure2A_version_R.png` (rough mock-up of the opening panel of Figure 2).

1. In one or two sentences: why does Panel 2A change the row and column sums? Say which marks told you, and give your confidence (high, medium or low).
2. What, if anything, did you have to supply yourself?

Write these answers before opening anything else.

## Step 2. See the candidate panel

Open `new_panel_schematic.png` (rough mock-up, illustrative numbers).

3. Does it change or sharpen your answer to question 1? Say exactly what it adds that Fig. 1E, Fig. 1F and Panel 2A do not already show.
4. Is anything in it wrong, misleading or likely to be over-read?

## Step 3. Judge the cost and placement

Open `figure2_current.png` (Panels A and B are being replaced; C-E stay) and `figure3.png`.

Facts to use:

- Figure 1 is 180 x 151 mm with a 487-word caption. Figure 2 is 180 x 185 mm with a 290-word caption. The journal's artwork guide allows a height of about 185 mm for captions under 300 words, 210 mm under 150 words, at a width of 180 mm.
- Uniform scaling multiplies each row and each column by a positive constant. A row multiplier leaves that row's signal-to-noise ratio unchanged; column multipliers can change it.
- Under multiplicative noise (Mul), the total noise share fell after uniform scaling and recovery stayed accurate.
- Panel 2A is meant to say that the row and column sums are a choice. Figure 3 compares the choices under noise.

Options:

- **N**: no new panel. Use the relabelled Figure 1 and Panel 2A as shown.
- **F1**: add the schematic to Figure 1. Say where, and what gives way.
- **F2**: add it to Figure 2 as a separate panel before 2A. Say what gives way.
- **M**: merge the idea into Panel 2A or an existing Figure 1 panel without adding a panel. Say how.
- **O**: a different additional panel, in either figure. Describe it in at most three sentences.

5. Rank all five options, with one reason each.
6. Give the strongest argument against your first choice.
7. For your first choice, give the exact change: marks, title and wording. Every statement must hold for all four noise models or name its exceptions.
8. What result from a test on a new reader would change your mind?

Be critical. Do not favour adding a panel because one was proposed, or favour leaving it out because it costs space. Keep the answer under 700 words.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
