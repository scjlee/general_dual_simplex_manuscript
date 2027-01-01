# Code shared by several figures

- `simulation_helpers.R`: reads the simulation archives (Figures 1, 2D, 3 and the reports of Figures 1 and 3). Moved from `figure/fig1/` on 2027-01-01.
- `svg_master.py`: reads generated plots and adds labels and layers to a master SVG (Figures 1 and 3).
- `svg_plot.py`: converts an svglite plot to mm with house line weights (Figure 5, Supplementary Figures X and X5).

A change here affects every figure listed: rebuild them in a separate folder and compare before committing.
