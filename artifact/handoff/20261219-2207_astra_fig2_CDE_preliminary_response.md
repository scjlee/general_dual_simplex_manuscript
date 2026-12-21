# Preliminary Figure 2C–E review — Codex GPT-6.3-Astra

This reviewer was launched before the user specified that Claude Opus 5.5 and Gemini 4 Neon should form the committee. The preliminary review is archived here separately.

Agent `af1c5de2-d3c9-4a2a-b01c-b8852bfc1aef`.

**Keep paired cones in C, two paired examples in D, and the compact workflow in E.** The main correction is to make C a drawing in projected coordinates. The main scientific risk is simplifying away the link between the two simplices.

### C — Show why the first coordinate is constant

**Mathematical requirement.** The sketch mixes original measurement axes, projection directions and reconstructed vertices. Under unequal sums, the rows of \(\Psi\) and \(\Phi\) generally lack ordinary Euclidean orthogonality. Kleverov’s layout therefore needs adaptation.

**Drawable design.**

- Left, warm triangle, **Features**, dots representing rows of \(V_{\rm ss}\Psi^\top\), corners representing rows of \(X\).
- Right, blue triangle, **Samples**, dots representing columns of \(\Phi V_{\rm fs}\), corners representing columns of \(\Omega\).
- In each, draw an origin below an oblique, lightly filled triangle, three faint rays to its corners, and a prominent axis 1 meeting its interior. Add a right-angle marker and short in-plane axes 2 and 3 at the intersection. Keep all dots on the triangular face.
- Between them, **“Same first coordinate”**. Caption the height \(1/\sqrt T\) and explain that the remaining \(k-1\) coordinates locate each point.

Borrow the weighted figure’s styling. Its \(\sqrt{\mathbf c}\) normal belongs to weighted ambient coordinates. In projected coordinates the normal is axis 1. Omit the original measurement axes, central equation block and back-transforms.

I would base the hand drawing on one realizable paired geometry. Independently invented triangles can violate the link. Identify C as schematic unless it actually depicts D’s data.

### D — Preserve the generalization

**Prefer Uniform + Expression.** They close A’s comparison directly. The archived random example looks strikingly similar to Uniform. Its distinct contribution is demonstrating a user-prescribed nonuniform target, which a short separate arrow can communicate more economically.

- **Prescribe feasible row and column sums → Sinkhorn–Knopp → scaled matrix.** Keep this separate from Expression, which preserves relative sums directly. Remove the CA callout.
- Retain both simplex plots per case, common \(T\), and common axis limits within each space.
- Show once **“For every positive diagonal scaling, \(\Omega M X=\Sigma\)”**, using B’s compact notation. Define \(M\) as diagonal component masses and the corner matrices in the caption.

The identity persists while its individual matrices can change. The examples illustrate the result. Their dashed triangles join known pure observations, so they must not suggest successful corner estimation. Keep all three cases only if demonstrating custom targets visually is itself a priority.

### E — Restart with perturbed data

**\(V_{\rm obs}\), rank \(k\), scaling choice → Scale → Marginal-weighted SVD → Fit linked corners → Reconstruct factors and undo scaling → \(\widehat W,\widehat H\).**

Prescribed feasible sums are one route. Keep filtering and connected-support conditions in Methods. Avoid promising an exact link for every solver or exact recovery under noise. The constant first coordinate itself persists under noise with the stipulated leading pair.

**Do not cut** the diagonal link, the feasibility qualifier, or the distinction between estimating planes and estimating corners. Those carry the scientific argument.

### Evidence and limits

I opened both current A/B review PNGs, `figure/extra/rnaseq_gene_view/fig4_weighted.png`, `figure/fig2/backup_20261218/figure2-cone-draft.png`, and both supplied attachments (Kleverov crop and hand sketch). All requested images were available.

I checked archived `panelC/project.R` at `3a434f8eba7fca2a5d2e31ce939b04efd6a75ea5` and current `GeneralDualSimplex` 0.49.0 scaling, projection and optimization sources at `69f2b577787720e0595f7cd17d2318c22e84a67e`. The original archive identity remains unresolved per `todo.md`. Final-size C–E legibility is unverified. No edits or experiments.
