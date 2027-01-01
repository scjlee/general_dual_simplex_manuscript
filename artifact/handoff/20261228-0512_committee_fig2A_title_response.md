# Committee response: a clear title for Figure 2A

- **Requests:** `20261228-0506_committee_fig2A_title.md` (Round 1) and `20261228-0512_committee_fig2A_title_round2.md` (Round 2, final), both in `artifact/handoff/`.
- **Reviewers (both archived, outputs read in full):** Codex GPT-6.3-Astra (`f5cf1527-5fc6-4f45-b683-e7cca08b40fa`) and Gemini 4 Neon (`0c6565b8-7f2b-46f5-9523-8af3376c578e`). Lead: Claude Opus 5.6.
- **Images:** `out/20261228_fig2A_title_committee/` (ignored scratch). Both state that they opened all three.

## Agreed after two rounds

1. Start from Figure 1's words ("uniform scaling"), not "marginals".
2. Give the reason and what the panel shows (a choice of marginals) in one title.
3. Avoid "upweight", "low-expression noise", "relax", "others" and "other choices".
4. Arrow label: "Choose marginals" above, "row and column sums (r, c)" below. This uses "sums" once as a definition and needs the author's approval.
5. Both dropped their Round 1 titles.

## Not agreed

| Topic | Astra | Neon |
|---|---|---|
| Title | "Noise can dominate after uniform scaling, so we vary the marginals" | "Uniform scaling can let noise dominate variance, so we choose marginals" |
| Grey note | "Low-expression rows gain weight (Fig. 1E–F)" | "Can shift variance to low-expression rows (Fig. 1E–F)" |

## Lead synthesis (exact wording not reviewed by the committee)

- Title: "Noise can dominate after uniform scaling, so we choose the marginals". Astra's sentence with Neon's verb, which matches the arrow; "vary" could suggest a parameter sweep.
- Grey note: Neon's, because it names variance, the quantity in Figure 1E–F.
- Arrow: as agreed.

Limits: two AI reviewers, not human readers.

Status: awaiting the author's choice. No figure, caption or manuscript file changed; a preview is in the image folder.
