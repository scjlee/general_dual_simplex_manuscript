# Committee: does the revised Figure 2 tell its story without text?

## Part 1. Images only (sent as the first prompt; repeated here for the record)

Open `out/20261223_story_committee/figure1.png`, then `figure2.png`, before reading any file. Answer from the images alone:

1. The story of Figure 2 in at most four sentences, as you would tell a colleague.
2. For each panel A–E: its message in one sentence, confidence (high, medium, low), and what it takes from the panel before.
3. Why does this figure change the row and column sums? Which marks told you?
4. Panel D: what differs between the three examples, what stays the same, and why does that matter? What do the strips, numbers and magenta outlines mean to you?
5. Where did you stop, guess or misread first?
6. What do you expect Figure 3 to show?

## Part 2. After Part 1 is written down

Read `figure/fig2/caption.md`. Then, as needed: `text/method/method.md` (first two sections), `figure/fig2/README.md`, `figure/fig2/figure2_sources.md`, `figure/fig2/panelD/project_arbitrary.R` and its two CSV files.

7. Which of your Part 1 problems does the caption solve? Which remain?
8. Panel D was changed because the three earlier examples looked alike. The third example used random sums, which gave nearly the same simplices as Uniform. It now gives 10-fold larger sums to features and samples to which component 3 contributes most.
   - Is "Arbitrary feasible sums (10× for component 3)" honest and clear, or does it look designed or cherry-picked?
   - Is the title "Different sums reshape both simplices, but the link holds" supported by what is drawn? The link itself is a mathematical identity, not something the plots prove.
   - The user considered Landa scaling (Poisson bi-whitening) here. On these data its points move by at most 0.015 from Expression, against 0.07 for Uniform and 0.84 for a similar component-weighted choice. Landa is introduced in Figure 3. Agree or disagree with leaving it out of Panel D?
9. Check Panel D's data by reading the script: reconstruction of `V` from the archived coordinates, the choice of boosted rows and columns, the scaling, the axis signs, and the caption's description.
10. Panel E now points to Panels A–C and says "target sums (r, c)". Is that right for a method such as Landa, whose sums follow from the scaling instead of being set first?

## Part 3. Decision

11. Is the figure ready? Answer for the story as a whole and for each panel (ready, minor change, major change).
12. At most five changes, ranked, each marked "must fix" or "optional", with exact wording or marks and the space it costs. The page is already at the 185 mm height limit and the caption has 294 of 300 words, so say what gives way.
13. The strongest argument against this version.

Be critical and do not invent problems. Under 800 words in total.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.
