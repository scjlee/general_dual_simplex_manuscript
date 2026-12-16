# Committee Verification: Lab Presentation & CA Geometry Summary

- **Recipients:** Committee — Claude Opus 5.5 (`high`, profile `Advisor - Claude`) and Codex GPT-6.3-Astra (`high`, `Advisor - Codex` settings with user model override `codex/gpt-6.3-astra`).
- **Repository:** `/workspace/dual_simplex_functional/general_dual_simplex_manuscript`
- **Workspace ID:** `wks_f1fc0452fbbda285`
- **Role:** Read-only committee verification. Do NOT run any experiments, scripts, or computations. Do NOT edit, create, or delete any files. Do NOT write code.

## 1. Document to Verify

Please read and verify line by line:
`/workspace/dual_simplex_functional/general_dual_simplex_manuscript/artifact/20261215_lab_presentation_ca_geometry_summary.md`

## 2. Reference Sources (Read-Only)

Cross-check the summary against:
1. Canonical notation: `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/README.md` (lines 90–115)
2. Prior committee consensus responses:
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/artifact/handoff/20261215-2139_committee_ca_geometry_review_response.md`
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/artifact/handoff/20261215-2220_committee_weight_intuition_and_next_step_response.md`
3. Duality note & method draft (as needed):
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/artifact/20261215_dual_simplex_duality_and_figure2.md`
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/artifact/20261206_method.md`
4. Scratch data/assets cited in the summary (optional spot-check):
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/out/slides_261216/geom_examples/data.json`
   - `/workspace/dual_simplex_functional/general_dual_simplex_manuscript/out/slides_261216/text.txt`

## 3. Verification Checklist

1. **Mathematical & algebraic accuracy:**
   - Verify every formula, coordinate relation, rank/dimension statement, and matrix identity (`V_ss`, `V_fs`, `U`, `Z`, `V_ss Ψ^T = Φ^T Σ_k`, `Φ V_fs = Σ_k Ψ`, `Ω M X = Σ_k`, `ΩM = Σ_k X⁻¹`, `Z√c = √r`, `Z^T√r = √c`, `Z − (√r)(√c)^T`, Frobenius error, truncation).
   - **Pay special attention to Section 2 Step 3 ("Why the weight enters as a square root")**, which adds a new **Pythagoras / orthogonal rotation in row space** explanation that was NOT in the previous two committee briefs! Check whether that statement is 100% rigorous (including the exact scaling by total count `1/√N` if `r_i = count_i / N`, what happens to left vs. right singular vectors under orthogonal row rotation, and non-integer `r_i`!).
2. **Fidelity to prior committee consensus:**
   - Did the summary accurately preserve every correction and guardrail from both prior committee responses without introducing regressions, overclaims, or contradictions (e.g., between Section 1's slide notes and Section 3's guardrails)?
3. **Numerical & factual accuracy:**
   - Check every cited number (`13 tasks`, `1,744`, `176/165/160/96`, `43%/47%/9%/1%`, `26%/21%/14%`, `42%/20%`, `0.403/0.342/0.256`, `1.58/1.71/1.98`, `0.703/0.297`, `45°/33°/23°`, `100/10`, `0.827`, `41°/58°/63°`, `11.4%`, `σ_4 = 0.356`) and every file path listed in Section 5.
4. **Clarity & self-consistency:**
   - Any wording that could still confuse biologists or bioinformaticians, or contradict another section of the same summary?

## 4. Required Output

Return a concise, structured verification report:
- **Verdict:** Approved as-is / Approved with minor fixes / Needs revision.
- **Findings** (with line numbers in `artifact/20261215_lab_presentation_ca_geometry_summary.md`), split into **Must fix** and **Minor polish**.
- **Open questions** (if any).

This is analysis only. Do NOT edit, create, or delete any files. Do NOT write code.
