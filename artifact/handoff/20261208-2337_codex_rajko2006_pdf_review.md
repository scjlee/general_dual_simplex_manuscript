# Independent review of Rajkó (2006) PDF verification and edits

Recipient: Codex reviewer (`codex/gpt-6.2-sol`, `profile=Advisor - Codex`, mode `auto-review`, thinking `high`).
Repository: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
Workspace ID: `wks_a9130a49be88dc2e` ("Literature Review")
Role: Reviewer. Read-only. Do not edit files or commit.

## Context

Read `AGENTS.md` and `README.md`. The user uploaded the full PDF of Rajkó (2006) at `/home/paseo/.paseo/uploads/upload_aa0321e9-cfc4-4f55-9e22-f1090b991ed0/Rajkó - 2006 - Natural duality in minimal constrained self modeling curve resolution.pdf` and asked us to verify our claims and update the literature note.

After inspecting all six pages of the PDF, we updated:
- `artifact/20261208_dual_simplex_trifactorization_literature.md` (First-read #6, Comparison Table Topic 4 row, Topic 4 intro and item 4, and Scope & verification note)
- `artifact/20261208_dual_simplex_trifactorization_literature.bib` (`rajko2006duality` annotation)

## What to review

Check our Rajkó (2006) updates rigorously, read-only, directly against the uploaded PDF:

1. **Exactness of Rajkó (2006) equations, page numbers, and geometric claims:**
   - Verify Section 2 Eqs. (1)–(3) (pp. 165–166), Section 3 Eqs. (4)–(9) (pp. 166–167), and the Henry dataset example (Eqs. 10–12, Table 1, Fig. 3, pp. 167–168).
   - Verify whether our account of the $\mathbf{D}^{-1}$-weighted polar-cone duality (inner cone in $V$-space polar to outer cone in $U$-space, and vice versa; normalized cross-sections giving inner/outer polygons/polytopes) matches the PDF without overclaiming or omitting key caveats (including any typos or subtleties in Rajkó's printed equations).
   - Verify our comparison against generalized DualSimplex (unweighted SVD, no $\widetilde{W} M \widetilde{H}$ tri-factorization, no prescribed-marginal Sinkhorn scaling, no diagonal component mass matrix $M$, and bounding feasible regions vs. coupled simplex-vertex optimization).
2. **Consistency across `.md`, `.bib`, and previous reviews:**
   - Check that First-read #6, Comparison Table Topic 4 row, Topic 4 intro & item 4, Scope & verification note, and `rajko2006duality` in `.bib` are mutually consistent and obey the `2026-12-08` house rule.
   - Check whether Rajkó (2006) still belongs in the 6-paper `first-read` list or if Sawall et al. (2017) is a better primary entry point for Topic 4.

## Output format

Return directly in your final message:
- **Verdict** (ready as-is / minor revisions / major revisions)
- **Findings** ordered by priority, with exact file and line numbers
- **Open questions** (if any)

## Review outcome

Codex (`codex/gpt-6.2-sol`, `profile=Advisor - Codex`, high thinking; agent `2d7e4c6a-d682-4707-b80a-421a868decdc`) returned a verdict of **Minor revisions** confirming the weighted polar-cone duality and recommending keeping Rajkó (2006) as first-read #6 paired with Sawall et al. (2017). The four minor refinements applied were: (1) state the exact rank-$N$ positive-singular-value assumption, distinguish half-space inequalities from facets, and specify the one-to-one correspondence between distinct extreme rays and facets (and exact page numbers: Eqs. 1–2 p. 165; Eqs. 3–9 p. 166; polarity conclusion p. 167); (2) separate inner/outer profile bounds from joint factorization feasibility (a single invertible $T$ giving two nonnegative factors in Eq. 3), qualify the mass-normalized $\widetilde{W}M\widetilde{H}$ form as a survey rewrite assuming positive component sums, and move affine slicing out of the table's pre-SVD scaling cell; (3) attribute the worked $3 \times 5$, $N=2$ dataset specifically to Table 1 of Henry (1987, ref. 23, distinct from Henry 2005, ref. 19) with exact pages (Eqs. 10–12 and Table 1 on p. 167; Fig. 3 on p. 168) and note the two printed slips in Table 1; and (4) align the `.bib` annotation and Scope & verification note. Full response saved verbatim in `artifact/handoff/20261208-2337_codex_rajko2006_pdf_review_response.md`; reviewer agent archived.
