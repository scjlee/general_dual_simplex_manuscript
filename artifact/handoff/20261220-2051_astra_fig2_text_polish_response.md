# Fresh Astra Text-Polishing Response: `text/result/figure2.md`

- **Request handoff:** `artifact/handoff/20261220-2051_astra_fig2_text_polish.md`
- **Reviewer:** Fresh **Codex GPT-6.3-Astra** (`high`, `profile=Advisor - Astra 6.3`, agent `21c55795-89f4-4bf3-9617-f7e682e212f2`; read-only, full output read via `get_agent_activity`, archived)
- **Visuals opened:** `figure/fig2/figure2.png` (active review target; editable master `figure/fig2/figure2.svg` not opened) and `figure/fig1/figure1.png` (Panels B and E).
- **Applied:** Drop-in polished text applied verbatim to `text/result/figure2.md` for final verification by a fresh Opus reviewer.

## Key Wording Improvements Applied
- Smoothed prose-to-math transitions across every section (splitting stacked sentences, introducing biological/profile concepts before equations, moving `Z\sqrt{\mathbf c}=\sqrt{\mathbf r}, Z^T\sqrt{\mathbf r}=\sqrt{\mathbf c}` into a clean display, and breaking the dense weighted-distance sentence into three crystal-clear sentences).
- Fixed scope precision on the Fig. 1B vs. 1E bridge (*"In the comparison shown in Fig. 1E... These were also the models in which recovery was poor in parts of the simulation sweep (Fig. 1B)."*).
- Tightened the SVD reconstruction sentence (*"The SVD therefore reconstructs $Z$ exactly using $k$ singular vectors on each side"* so it does not suggest singular vectors alone suffice without singular values).
- Preserved every hard constraint: notation-first opening, declarative bridge, step-by-step motivation for $Z$, zero em dashes, compressed 1-sentence coupling transition, zero noise/noiseless/perturbation/residual/real-data/CA wording, and exact mathematical qualifiers.

## Claim Flags Carried Forward to Fresh Opus Final Verification
- L4 feasibility assumption (covered in `text/method/method.md:5`).
- L48 minor looseness (*"weighting its squared contribution to $Z$ by $r_i$"* vs. squared norm on rescaled axes — check in scientific verification).
- Incomplete `text/method/method.md` stubs for Methods pointers (coupling derivation, weighted-distance identity, connected-support requirement, least-squares scale fit).
- Unverified Panel D archive identity (`figure/fig2/figure2_sources.md`) and primary text of `#ref:Idel&`.
