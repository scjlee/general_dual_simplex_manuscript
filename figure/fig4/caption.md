**Figure 4 | With Expression sums, GDS adds corners to the map of correspondence analysis.**

**A**, Counts of who does 13 household tasks (1,744 in total). Each row and column sum divided by the total ($n$) is called a mass in correspondence analysis (CA). The masses are the Expression sums of GDS, the scaling followed from here on.

**B**, Counts expected if tasks and performers were independent (left), and departures from this expectation (right). CA analyzes the same residuals divided by $\sqrt n$.

**C**, The marginal-weighted matrix $Z$ of GDS (Fig. 2B) holds both parts, in its own weighting: the first component is the expectation under independence, the others are the association that CA analyzes. $\mathbf r$ and $\mathbf c$ are the masses; $\mathbf s_i$ and $\mathbf r_i$ are singular vectors, with $\mathbf r_i$ unrelated to $\mathbf r$. The equation is exact if $k$ is the rank of $Z$ (4 for this table) and an approximation for the $k=3$ used in D and E.

**D**, Positions of tasks and performers. CA and GDS with Expression sums give the same coordinates, so one set of points is shown. Axis labels give the share of the association (inertia). The axis not shown holds 11%, mostly for Alternating and Official, whose positions should not be read as mixtures.

**E**, The same maps with the three corners fitted by GDS (open circles). Equal numbers mark the same component in both maps. Points inside a triangle are approximate mixtures of its corners, except Alternating and Official (see D). Points can lie outside, as Repairs does, because the fit is approximate.

<!--
Lead's draft, 2026-12-27; Figure 4 had no caption before.
Sources: figure/fig4/README.md, extract_data.R and data/. Inertia 48.7, 39.9 and 11.4%. Repairs: share -0.11 for corner 1; Laundry and Holidays are slightly outside (-0.03).
To check before submission: the counts, and what one response means, in the original publication (figure/fig4/README.md).
-->
