# Figure 2 redesign review

Recipient: Claude (profile=Advisor - Claude).
Repository: /workspace/dual_simplex_functional/general_dual_simplex_manuscript
Workspace ID: wks_abf130d2b9ce4603

Read-only review. Check the revised Figure 2 against the user draft at
/home/paseo/.paseo/uploads/upload_e5cef7fd-dcba-4d4b-9d23-099b16339173/261209_figure2_draft.pdf.
The rendered artwork is out/fig2-redesign/final.png and the SVG is
out/fig2-redesign/final.svg. Read README.md notation and figure/fig2/panelC/project.R.
The artwork uses the updated notation, drops “scaled” in the A axis labels,
replaces C placeholders with the three real paired simplex plots, merges the
two D boxes, and excludes the caption. Review the formulas and data, including
vertex recovery from pure cases, axes, RNG (one set.seed(1), row draws followed
by column draws), normalization, and whether the SVG plots use the exported
data. Panel C source is the current Figure 3 balanced-population archive. A
source extract is in out/fig2-redesign/noiseless-seed1.rds and the archive hash
is in out/fig2-redesign/archive.sha256. A full generator rerun is underway, so
use the small extract for your checks. It contains V and misc$true_vertices.
Report findings with severity and file/line, plus a verdict. Please do not edit
files, stage, commit, or run the full archive read.
