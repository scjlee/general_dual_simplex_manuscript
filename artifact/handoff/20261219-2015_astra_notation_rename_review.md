# Review request (Codex GPT-6.3-Astra): notation rename and redrawn Panel 2A

Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript` (HEAD `ee44730d15199aebe89148efae9a285578ee4542`, with uncommitted work). Author: Claude Opus 5.5.

Decided by the user (`artifact/decisions.md`, last entry), not for review: `V* → V = WH`, observed `V → V_obs`; the main text may stay informal and Methods states the conditions.

Compare each file with its copy in `out/20261219_notation_backup/` (`diff`). These files already had other uncommitted edits, so do not use `git diff` for this.

1. **Rename.** `text/method/method.md`, `README.md` ("Mathematical Notation"), `text/result/figure1.md`, `figure/fig1/caption.md`, `figure/fig1/assemble_layout.py`. Is every occurrence of signal and perturbed data converted to the right symbol, especially in the noise models, moments, SNR and depth-factor sentence? Is any use of `V` now wrong or ambiguous?
2. **New sentences.** The paragraph under "Mathematical setup" in Methods and the two `V` rows in `README.md`: is each claim correct?
3. **Artwork.** Open `figure/fig1/figure1.png` (Panel A) and `figure/fig2/figure2_A_simple.png`. Check every formula and label in 2A against `README.md`. The wording was agreed in `artifact/handoff/20261219-1945_astra_fig2A_notation_review_response.md`.

Report in at most 300 words: errors that must be fixed (file and line), then optional improvements. Say so plainly if there are none.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
