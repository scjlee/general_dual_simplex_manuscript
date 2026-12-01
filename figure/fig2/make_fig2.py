"""Draw Figure 2 (concept schematic) from the user's drafts of 2026-11-30 and 2026-12-01.

Run once from the repository root: python3 -B figure/fig2/make_fig2.py
The SVG is opened with mode "x": after the first hand edit it is the master.

All values in A-D and the E table are illustrative. The E empirical trend is drawn from
panelE/binned.csv and panelE/trend.csv, written by panelE/empirical_trend.R from simulation archives. B and C use the schematic.py matrices: W and H are the
Figure 1b draws, V = WH, and V~ = D_r V D_c has prescribed Dirichlet(4) marginals (README notation).
D reuses the dots and triangles of Figure 1A. The projections in D are linear (affine on
the simplex plane), so each dot keeps its barycentric coordinates in the 3D and GSVD views.
Style follows Figure 1 (figure/fig1/figure1.svg): Liberation Sans, 5-7 pt, grey boxes.
"""
import json
from math import log
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from xml.sax.saxutils import escape

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE))
import schematic as s  # noqa: E402

PT = 25.4 / 72
T5, T55, T6, T7 = 5 * PT, 5.5 * PT, 6 * PT, 7 * PT
LINE = 0.45 * PT
THIN = 0.4 * PT
FONT = "font-family:'Liberation Sans',Arial,sans-serif"
BOX_FILL, BOX_STROKE, ARROW = "#f2f2f2", "#595959", "#262626"
GREY = "#4d4d4d"
FEATURE_FILL, FEATURE_STROKE, FEATURE_OPACITY = "#e69f00", "#e59f00", 0.16
SAMPLE_FILL, SAMPLE_STROKE, SAMPLE_OPACITY = "#56b4e9", "#56b4e9", 0.18
TILDE = "̃"
WIDTH, HEIGHT = 180, 150

# ---------------------------------------------------------------- illustrative values
m, k, n = s.m, s.k, s.n

# D reuses the Figure 1A dots and triangles (figure/fig1/figure1.svg, schematic coordinates).
FIG1 = HERE.parent / "fig1" / "figure1.svg"
FIG1_ELEMENTS = {el.get("id"): el for el in ET.parse(FIG1).iter() if el.get("id", "").startswith("schematicA-")}


def fig1_numbers(element_id):
    """Coordinate pairs of an absolute path (M x,y x,y ... Z) in the Figure 1A schematic."""
    d = FIG1_ELEMENTS[f"schematicA-{element_id}"].get("d")
    numbers = [float(x) for x in re.findall(r"-?\d+\.?\d*", d)]
    return list(zip(numbers[::2], numbers[1::2]))


def fig1_dots(kind):
    dots = sorted((id_, el) for id_, el in FIG1_ELEMENTS.items() if re.fullmatch(rf"schematicA-{kind}_dot_\d+", id_))
    return [(float(el.get("cx")), float(el.get("cy"))) for _, el in dots]


def barycentric(point, triangle):
    (x1, y1), (x2, y2), (x3, y3) = triangle
    det = (y2 - y3) * (x1 - x3) + (x3 - x2) * (y1 - y3)
    l1 = ((y2 - y3) * (point[0] - x3) + (x3 - x2) * (point[1] - y3)) / det
    l2 = ((y3 - y1) * (point[0] - x3) + (x1 - x3) * (point[1] - y3)) / det
    return [l1, l2, 1 - l1 - l2]


# Figure 1A triangles list the pink (left), green (top) and blue (right) vertices; D numbers them
# 1 right, 2 left, 3 top. The sample panel is the feature panel shifted right by SAMPLE_SHIFT.
SAMPLE_SHIFT = fig1_numbers("sample_origin_to_pink_vertex")[0][0] - fig1_numbers("feature_origin_to_pink_vertex")[0][0]
TRIANGLES = {}
for kind, shift in [("feature", 0.0), ("sample", SAMPLE_SHIFT)]:
    pink, green, blue = fig1_numbers(f"{kind}_true_simplex")
    TRIANGLES[kind] = [(x - shift, y) for x, y in (blue, pink, green)]
feature_bary = [barycentric(dot, TRIANGLES["feature"]) for dot in fig1_dots("feature")]
sample_bary = [barycentric((x - SAMPLE_SHIFT, y), TRIANGLES["sample"]) for x, y in fig1_dots("sample")]


def combine(bary, vertices):
    return [sum(b * v[d] for b, v in zip(bary, vertices)) for d in (0, 1)]


# ---------------------------------------------------------------- SVG primitives
def attrs(**kw):
    return " ".join(f'{key.rstrip("_").replace("_", "-")}="{value}"' for key, value in kw.items())


def rect(id_, x, y, w, h, fill="none", stroke="none", width=LINE, rx=0, extra=""):
    corner = f' rx="{rx}"' if rx else ""
    return (f'<rect id="{id_}" x="{x:.3f}" y="{y:.3f}" width="{w:.3f}" height="{h:.3f}"{corner} '
            f'style="fill:{fill};stroke:{stroke};stroke-width:{width:.4f}{extra}"/>')


def path(id_, d, stroke="#000000", width=LINE, fill="none", extra=""):
    return f'<path id="{id_}" d="{d}" style="fill:{fill};stroke:{stroke};stroke-width:{width:.4f}{extra}"/>'


def arrowhead(id_, x, y, dx, dy, colour=ARROW, size=1.0):
    """Filled triangle with its tip at (x, y), pointing along (dx, dy)."""
    norm = (dx * dx + dy * dy) ** 0.5
    ux, uy = dx / norm, dy / norm
    bx, by = x - ux * size, y - uy * size
    px, py = -uy * size * 0.5, ux * size * 0.5
    d = f"M {x:.3f},{y:.3f} L {bx + px:.3f},{by + py:.3f} L {bx - px:.3f},{by - py:.3f} Z"
    return f'<path id="{id_}" d="{d}" style="fill:{colour};stroke:none"/>'


def arrow(id_, points, colour=ARROW, width=LINE, size=1.0):
    """Polyline whose last segment ends in an arrowhead."""
    (x1, y1), (x2, y2) = points[-2], points[-1]
    norm = ((x2 - x1) ** 2 + (y2 - y1) ** 2) ** 0.5
    trimmed = points[:-1] + [(x2 - (x2 - x1) / norm * size * 0.8, y2 - (y2 - y1) / norm * size * 0.8)]
    d = "M " + " L ".join(f"{x:.3f},{y:.3f}" for x, y in trimmed)
    return group(id_, [path(f"{id_}_line", d, colour, width),
                       arrowhead(f"{id_}_head", x2, y2, x2 - x1, y2 - y1, colour, size)])


def group(id_, items, transform=None):
    placement = f' transform="{transform}"' if transform else ""
    return f'<g id="{id_}"{placement}>\n' + "\n".join(items) + "\n</g>"


def layer(id_, label, items):
    return f'<g id="{id_}" inkscape:groupmode="layer" inkscape:label="{label}">\n' + "\n".join(items) + "\n</g>"


def parse(markup):
    """Runs of (text, kind, bold): _{..} subscript, ^{..} superscript, ** toggles bold."""
    runs, bold, i, buffer = [], False, 0, ""
    while i < len(markup):
        if markup.startswith("**", i):
            runs.append((buffer, "", bold))
            buffer, bold, i = "", not bold, i + 2
        elif markup[i] in "_^" and markup.startswith("{", i + 1):
            close = markup.index("}", i)
            runs.append((buffer, "", bold))
            runs.append((markup[i + 2:close], "sub" if markup[i] == "_" else "sup", bold))
            buffer, i = "", close + 1
        else:
            buffer += markup[i]
            i += 1
    runs.append((buffer, "", bold))
    return [run for run in runs if run[0]]


def text(id_, x, y, markup, size=T6, anchor="middle", bold=False, colour="#000000", rotate=None):
    spans = []
    for number, (content, kind, run_bold) in enumerate(parse(markup), 1):
        style = f"font-weight:{'bold' if (run_bold ^ bold) else 'normal'}"
        if kind:
            style += f";font-size:{max(T5, 0.75 * size):.4f}px;baseline-shift:{'sub' if kind == 'sub' else 'super'}"
        spans.append(f'<tspan id="{id_}_run{number}" style="{style}">{escape(content)}</tspan>')
    transform = f' transform="rotate({rotate},{x:.3f},{y:.3f})"' if rotate is not None else ""
    return (f'<text id="{id_}" x="{x:.3f}" y="{y:.3f}"{transform} xml:space="preserve" '
            f'style="{FONT};font-size:{size:.4f}px;text-anchor:{anchor};fill:{colour}">' + "".join(spans) + "</text>")


def middle(y_centre, size):
    """Baseline that centres capitals and digits of this size on y_centre."""
    return y_centre + 0.358 * size


def panel_letter(letter, x, y):
    return text(f"panel_label_{letter}", x, y, letter, T7, "start", bold=True)


def box(id_, x, y, w, h, lines, size=T55, bold=True, rx=0.6):
    """Figure 1 step box: grey fill, rounded, bold centred lines."""
    line_height = 1.2 * size
    first = y + h / 2 - (len(lines) - 1) * line_height / 2 + 0.36 * size
    items = [rect(f"{id_}_box", x, y, w, h, BOX_FILL, BOX_STROKE, LINE, rx)]
    items += [text(f"{id_}_line{i}", x + w / 2, first + (i - 1) * line_height, line, size, bold=bold)
              for i, line in enumerate(lines, 1)]
    return group(id_, items)


def matrix(id_, colours, x, y, cell, frame=LINE):
    cells = [rect(f"{id_}_r{i}_c{j}", x + (j - 1) * cell, y + (i - 1) * cell, cell, cell, fill, "#ffffff", THIN)
             for i, row in enumerate(colours, 1) for j, fill in enumerate(row, 1)]
    outline = rect(f"{id_}_frame", x, y, len(colours[0]) * cell, len(colours) * cell, "none", "#000000", frame)
    return group(id_, [group(f"{id_}_cells", cells), outline])


# ---------------------------------------------------------------- panel A: workflow (one row)
def panel_a():
    top, h, w, step = 4.5, 9.0, 20.0, 23.5
    xs = [28.5 + i * step for i in range(5)]
    mid = top + h / 2
    items = [panel_letter("A", 2, 2.8),
             text("A_data_label", 6.75, top + 0.9, "V (data)", T5, bold=True),
             matrix("A_data_grid", s.log_colours(s.V), 4.0, top + 1.6, 1.1, THIN),
             text("A_plus", 12.6, middle(mid + 0.6, T6), "+", T6),
             text("A_marginal_label", 18.6, mid - 1.0, "Marginal choice", T5),
             text("A_marginal_symbols", 18.6, middle(mid + 0.6, T6), "(**a**, **b**)", T6),
             arrow("A_arrow_in", [(24.4, mid), (xs[0] - 0.3, mid)])]
    steps = [("scale", ["Scale to", "prescribed", "marginals"]), ("standardize", ["Marginal", "standardization"]),
             ("subspace", ["Subspace", "estimation"]), ("solution", ["Find", "solution"]),
             ("reverse", ["Reverse", "scaling"])]
    items += [box(f"A_step_{name}", x, top, w, h, lines) for x, (name, lines) in zip(xs, steps)]
    items += [arrow(f"A_arrow_{i}", [(xs[i - 1] + w + 0.4, mid), (xs[i] - 0.3, mid)]) for i in range(1, 5)]
    ex, ew, eh = xs[4] + w + 4.5, 0.0, 9.8
    ew = WIDTH - 2.0 - ex
    ey = mid - eh / 2
    items += [arrow("A_arrow_out", [(xs[4] + w + 0.4, mid), (ex - 0.3, mid)]),
              text("A_estimate_title", ex + ew / 2, ey - 0.9, "Estimate", T55, bold=True),
              rect("A_estimate_frame", ex, ey, ew, eh, "none", "#666666", LINE, extra=";stroke-dasharray:0.65,0.45"),
              text("A_estimate_W_label", ex + ew * 0.25, ey + 2.4, "W (profiles)", T5),
              text("A_estimate_H_label", ex + ew * 0.73, ey + 2.4, "H (proportions)", T5),
              matrix("A_estimate_W", s.rank_colours(s.W, s.W_COLOUR), ex + ew * 0.25 - 1.5, ey + 3.1, 1.0, THIN),
              text("A_estimate_times", ex + ew * 0.49, middle(ey + 6.1, T6), "×", T6),
              matrix("A_estimate_H", s.rank_colours(s.H, s.H_COLOUR), ex + ew * 0.73 - 2.5, ey + 4.6, 1.0, THIN)]
    return layer("layer_panelA", "Panel A", items)


# ---------------------------------------------------------------- panel B: scaling and factorization of V~
BAR = "#8c8c8c"


def panel_b(y0):
    cell, top = 2.5, y0 + 7.5
    x_v, x_vt, x_w, x_m, x_h = 8.0, 58.0, 90.0, 100.0, 110.5
    height = m * cell
    items = [panel_letter("B", 2, y0 + 2.8)]
    for id_, label, x, cols in [("V", "**V**", x_v, n), ("Vt", "**Ṽ** (scaled)", x_vt, n), ("Wt", "**W" + TILDE + "**", x_w, k),
                                ("M", "**M**", x_m, k), ("Ht", "**H" + TILDE + "**", x_h, n)]:
        items.append(text(f"B_{id_}_label", x + cols * cell / 2, top - 1.3, label, T6))
    arrow_x0, arrow_x1 = x_v + n * cell + 2.0, x_vt - 2.0
    centre = (arrow_x0 + arrow_x1) / 2
    items += [matrix("B_V", s.log_colours(s.V), x_v, top, cell),
              arrow("B_scaling_arrow", [(arrow_x0, top + height / 2), (arrow_x1, top + height / 2)]),
              text("B_scaling_label_1", centre, top + height / 2 - 3.6, "Find scaling matrices D_{r}, D_{c}", T5),
              text("B_scaling_label_2", centre, top + height / 2 - 1.4, "(Sinkhorn algorithm)", T5),
              text("B_scaling_formula", centre, top + height / 2 + 3.4, "Ṽ = D_{r} V D_{c}", T6),
              matrix("B_Vt", s.log_colours(s.Vtilde), x_vt, top, cell)]
    # marginal bars: row sums a to the right of V~, column sums b below it
    bar_gap, bar_max, thick = 0.8, 3.0, cell * 0.7
    a_max, b_max = max(s.a), max(s.b)
    row_bars = [rect(f"B_row_sum_{i + 1}", x_vt + n * cell + bar_gap, top + i * cell + (cell - thick) / 2,
                     bar_max * value / a_max, thick, BAR) for i, value in enumerate(s.a)]
    col_bars = [rect(f"B_col_sum_{j + 1}", x_vt + j * cell + (cell - thick) / 2, top + height + bar_gap,
                     thick, bar_max * value / b_max, BAR) for j, value in enumerate(s.b)]
    items += [group("B_row_sums", row_bars), group("B_col_sums", col_bars),
              text("B_row_sum_label", x_vt + n * cell + bar_gap, top - 1.3, "row sums: **a**", T5, "start"),
              text("B_col_sum_label", x_vt + n * cell / 2, top + height + bar_gap + bar_max + 2.4,
                   "column sums: **b**^{T}", T5),
              text("B_equals", x_vt + n * cell + bar_gap + bar_max + (x_w - x_vt - n * cell - bar_gap - bar_max) / 2,
                   middle(top + height / 2, T7), "=", T7),
              matrix("B_Wt", s.rank_colours(s.Wtilde, s.W_COLOUR), x_w, top, cell),
              matrix("B_M", s.diagonal_colours(s.M, s.M_COLOUR), x_m, top, cell),
              matrix("B_Ht", s.rank_colours(s.Htilde, s.H_COLOUR), x_h, top, cell)]
    # key properties
    x_box, w_box, header_h, line_step = 130.0, 28.5, 3.6, 3.3
    properties = ["**a** = Ṽ**1**_{n},  **b** = Ṽ^{T}**1**_{m}", "Columns of **W" + TILDE + "** sum to 1",
                  "Rows of **H" + TILDE + "** sum to 1", "Diagonal of **M** sums to 1"]
    y_box = top - header_h - 0.6
    body_h = len(properties) * line_step + 1.4
    items += [box("B_key_title", x_box, y_box, w_box, header_h, ["Key properties"], T55),
              rect("B_key_frame", x_box, top, w_box, body_h, "#ffffff", BOX_STROKE, LINE)]
    for number, line in enumerate(properties, 1):
        baseline = middle(top + 0.7 + (number - 0.5) * line_step, T6)
        items += [text(f"B_key_{number}_bullet", x_box + 2.0, baseline, "•", T6),
                  text(f"B_key_{number}", x_box + 3.8, baseline, line, T6, "start")]
    bottom = max(top + height + bar_gap + bar_max + 3.4, top + body_h)
    return layer("layer_panelB", "Panel B", items), bottom + 1.5


# ---------------------------------------------------------------- panel C: standardization and GSVD
ACCENT, MID, LIGHT = s.M_COLOUR, "#a6a6a6", "#e6e6e6"
Z_STOPS = ["#ffffff", "#404040"]   # Z: white to dark grey, so it does not look like V~


def z_colours(values):
    """Linear in log(value) between the matrix's own min and max, on Z_STOPS."""
    low, high = log(min(s.entries(values))), log(max(s.entries(values)))
    return [[s.gradient(Z_STOPS, (log(x) - low) / (high - low)) for x in row] for row in values]


def strip_matrix(id_, rows, cols, x, y, cell, colour_of, strip, label, gap, size=T6):
    """Matrix whose first row ("row") or column ("column") is one accent strip:
    a label on a line across the whole strip, as in "--- (sqrt b)^T ---".
    gap: half the label width plus padding, in mm."""
    cells = [rect(f"{id_}_r{i + 1}_c{j + 1}", x + j * cell, y + i * cell, cell, cell, colour_of(i, j), "#ffffff", THIN)
             for i in range(rows) for j in range(cols) if (i if strip == "row" else j) > 0]
    w, h = (cols * cell, cell) if strip == "row" else (cell, rows * cell)
    cx, cy = x + w / 2, y + h / 2
    if strip == "row":
        rule = f"M {x + 0.5:.3f},{cy:.3f} H {cx - gap:.3f} M {cx + gap:.3f},{cy:.3f} H {x + w - 0.5:.3f}"
    else:
        rule = f"M {cx:.3f},{y + 0.5:.3f} V {cy - gap:.3f} M {cx:.3f},{cy + gap:.3f} V {y + h - 0.5:.3f}"
    items = [group(f"{id_}_cells", cells),
             rect(f"{id_}_strip", x, y, w, h, ACCENT, "#ffffff", THIN),
             path(f"{id_}_strip_rule", rule, "#000000", THIN),
             text(f"{id_}_strip_label", cx, middle(cy, size), label, size, bold=True),
             rect(f"{id_}_frame", x, y, cols * cell, rows * cell, "none", "#000000", LINE)]
    return group(id_, items)


def panel_c(y0):
    """Z = S^T Sigma R as blocks. Accent: the leading triplet and the first rows of ones in Phi and Psi;
    grey: components 2..k; light grey: components k+1..n (sigma = 0 without noise). V~ and Z use the
    schematic.py matrices; the S, Sigma and R shades are schematic."""
    cell, top = 3.0, y0 + 7.5
    tier = lambda index: ACCENT if index == 0 else (MID if index < k else LIGHT)  # noqa: E731
    x_vt, x_z, x_st, x_sig, x_r, x_phi, x_psi = 8.0, 50.5, 72.0, 89.0, 106.0, 140.0, 162.0
    items = [panel_letter("C", 2, y0 + 2.8)]
    labels = [("Vt", "**Ṽ**", x_vt, n), ("Z", "**Z**", x_z, n), ("St", "**S^{T}**", x_st, n), ("Sigma", "**Σ**", x_sig, n),
              ("R", "**R**", x_r, n)]
    items += [text(f"C_{id_}_label", x + cols * cell / 2, top - 1.3, label, T6) for id_, label, x, cols in labels]
    # "GSVD coordinates" box: its top lines up with the cap tops of the labels above; Phi and Psi sit below it.
    title_top, title_h = top - 1.3 - 0.72 * T6, 3.4
    top_k = title_top + title_h + 4.0
    items += [box("C_gsvd_title", x_phi, title_top, x_psi + n * cell - x_phi, title_h, ["GSVD coordinates"], T55)]
    items += [text(f"C_{id_}_label", x + cols * cell / 2, top_k - 1.3, label, T6)
              for id_, label, x, cols in [("Phi", "**Φ**", x_phi, m), ("Psi", "**Ψ**", x_psi, n)]]
    z_mid = top + m * cell / 2
    arrow_x0, arrow_x1 = x_vt + n * cell + 2.0, x_z - 2.0
    sigma = [rect(f"C_Sigma_r{i + 1}_c{j + 1}", x_sig + j * cell, top + i * cell, cell, cell,
                  tier(i) if i == j else "#ffffff", "#ffffff", THIN) for i in range(n) for j in range(n)]
    sigma += [text(f"C_Sigma_value_{i + 1}", x_sig + (i + 0.5) * cell, middle(top + (i + 0.5) * cell, T6), value, T6, bold=True)
              for i, value in [(0, "1")] + [(i, "0") for i in range(k, n)]]
    sigma.append(rect("C_Sigma_frame", x_sig, top, n * cell, n * cell, "none", "#000000", LINE))
    keep_y = top_k + k * cell / 2
    items += [
        matrix("C_Vt", s.log_colours(s.Vtilde), x_vt, top, cell),
        arrow("C_standardize_arrow", [(arrow_x0, z_mid), (arrow_x1, z_mid)]),
        text("C_standardize_label", (arrow_x0 + arrow_x1) / 2, z_mid - 1.4, "Marginal standardization", T5),
        text("C_standardize_formula", (arrow_x0 + arrow_x1) / 2, z_mid + 3.4, "Z = D_{a}^{−1/2} Ṽ D_{b}^{−1/2}", T6),
        matrix("C_Z", z_colours(s.Z), x_z, top, cell),
        text("C_svd_word", (x_z + n * cell + x_st) / 2, z_mid - 2.2, "SVD", T5),
        text("C_svd_equals", (x_z + n * cell + x_st) / 2, middle(z_mid, T7), "=", T7),
        strip_matrix("C_St", m, n, x_st, top, cell, lambda i, j: tier(j), "column", "√a", 1.7, T5),
        group("C_Sigma", sigma),
        strip_matrix("C_R", n, n, x_r, top, cell, lambda i, j: tier(i), "row", "(√b)^{T}", 3.0),
        arrow("C_keep_arrow", [(x_r + n * cell + 3.0, keep_y), (x_phi - 3.0, keep_y)]),
        text("C_keep_label", (x_r + n * cell + x_phi) / 2, keep_y - 1.4, "1..k components", T5),
        strip_matrix("C_Phi", k, m, x_phi, top_k, cell, lambda i, j: tier(i), "row", "1^{T}", 2.0),
        strip_matrix("C_Psi", k, n, x_psi, top_k, cell, lambda i, j: tier(i), "row", "1^{T}", 2.0),
        text("C_Phi_formula", x_phi + m * cell / 2, top_k + k * cell + 3.4, "Φ = S_{1..k,*} D_{a}^{−1/2}", T6),
        text("C_Psi_formula", x_psi + n * cell / 2, top_k + k * cell + 3.4, "Ψ = R_{1..k,*} D_{b}^{−1/2}", T6),
    ]
    legend_y = top + m * cell + 3.2
    swatches = [(ACCENT, "leading singular triplet"), (MID, "components 2..k"),
                (LIGHT, "components k+1..n (σ = 0 without noise)")]
    x = x_st
    for number, (colour, words) in enumerate(swatches, 1):
        items += [rect(f"C_legend_{number}_swatch", x, legend_y - 1.0, 2.0, 2.0, colour, "#000000", THIN),
                  text(f"C_legend_{number}_text", x + 2.8, middle(legend_y, T5), words, T5, "start")]
        x += 2.8 + [22.5, 16.5, 0][number - 1]
    return layer("layer_panelC", "Panel C", items), legend_y + 3.5


# ---------------------------------------------------------------- panel D: simplices and projections
# Feature simplex geometry from Figure 1A (schematic coordinates), scaled into place.
PLANE = [(14.189, 27.95), (48.661, 27.95), (61.35, 56.45), (1.5, 56.45)]
ORIGIN = (31.425, 55.025)
AXIS_UP, AXIS_DEPTH = (31.425, 28.9), (34.275, 52.555)   # up axis runs above the plane, as in 1A
AXIS_LEFT, AXIS_RIGHT = (2.83, 60.44), (53.18, 63.907)


def simplex_3d(prefix, x0, y0, scale, fill, stroke, opacity, vertex, axis_word, triangle, bary):
    def p(point):
        return (x0 + (point[0] - 1.5) * scale, y0 + (point[1] - 27.95) * scale)

    def d(points, close=False):
        return "M " + " L ".join(f"{x:.3f},{y:.3f}" for x, y in map(p, points)) + (" Z" if close else "")

    vertices = [p(v) for v in triangle]
    items = [path(f"{prefix}_plane", d(PLANE, True), stroke, LINE, fill, f";fill-opacity:{opacity}"),
             path(f"{prefix}_axis_up", d([ORIGIN, AXIS_UP]), GREY, THIN),
             arrowhead(f"{prefix}_axis_up_head", *p(AXIS_UP), 0, -1, GREY, 0.9)]
    for name, end in [("depth", AXIS_DEPTH), ("left", AXIS_LEFT), ("right", AXIS_RIGHT)]:
        (ox, oy), (ex, ey) = p(ORIGIN), p(end)
        items.append(arrow(f"{prefix}_axis_{name}", [(ox, oy), (ex, ey)], GREY, THIN, 0.9))
    items += [path(f"{prefix}_origin_to_vertex_{i}", d([ORIGIN, v]), "#808080", THIN, extra=";stroke-dasharray:0.15,0.35")
              for i, v in enumerate(triangle, 1)]
    items.append(group(f"{prefix}_dots", [
        f'<circle id="{prefix}_dot_{i:03d}" cx="{x:.3f}" cy="{y:.3f}" r="0.17" style="fill:{GREY};stroke:none"/>'
        for i, (x, y) in enumerate((combine(b, vertices) for b in bary), 1)]))
    edges = " ".join(f"M {a[0]:.3f},{a[1]:.3f} L {b[0]:.3f},{b[1]:.3f}"
                     for a, b in zip(vertices, vertices[1:] + vertices[:1]))
    items.append(path(f"{prefix}_edges", edges, "#000000", LINE, extra=";stroke-dasharray:1.0,0.6"))
    # Each label sits outside the triangle (no dots) and inside the plane.
    # Vertex 2 of the sample simplex is near the plane edge: its label goes above the vertex instead.
    left = (-1.8, 0.9, "end") if prefix == "D_feature" else (-0.2, -1.6, "middle")
    offsets = [(-0.3, 3.0, "middle"), left, (1.4, 1.4, "start")]
    items += [text(f"{prefix}_vertex_{i}", x + dx, y + dy, f"**{vertex}{TILDE}**_{{{i}}}", T6, anchor)
              for i, ((x, y), (dx, dy, anchor)) in enumerate(zip(vertices, offsets), 1)]
    (lx, ly), (rx, ry) = p(AXIS_LEFT), p(AXIS_RIGHT)
    items += [text(f"{prefix}_axis_left_label", lx + 0.6, ly + 2.2, f"scaled {axis_word}₁", T5, "start",
                   colour=GREY, rotate=-10.7),
              text(f"{prefix}_axis_right_label", rx - 0.4, ry + 2.2, f"scaled {axis_word}₂", T5, "end",
                   colour=GREY, rotate=22.2)]
    return items, p(ORIGIN)


def projection_plot(prefix, x0, y0, w, h, fill, opacity, axis, vertex_name, bary, inset):
    """Coordinates 2 and 3 of the projection; vertex 1 right, 2 bottom left, 3 top left (as in the draft)."""
    vertices = [(x0 + w - 4.0, y0 + 0.43 * h), (x0 + 4.5, y0 + h - 3.5), (x0 + 3.0, y0 + 2.0)]
    items = [arrow(f"{prefix}_axis_x", [(x0, y0 + h), (x0 + w, y0 + h)], "#000000", LINE, 0.9),
             arrow(f"{prefix}_axis_y", [(x0, y0 + h), (x0, y0 - 1.0)], "#000000", LINE, 0.9),
             text(f"{prefix}_axis_x_label", x0 + w + 0.8, y0 + h + 0.8, f"{axis}_{{2}}", T6, "start"),
             text(f"{prefix}_axis_y_label", x0 - 1.0, y0 + 0.6, f"{axis}_{{3}}", T6, "end"),
             path(f"{prefix}_triangle", "M " + " L ".join(f"{x:.3f},{y:.3f}" for x, y in vertices) + " Z",
                  "#404040", LINE, fill, f";fill-opacity:{opacity};stroke-dasharray:1.0,0.6")]
    items.append(group(f"{prefix}_dots", [
        f'<circle id="{prefix}_dot_{i:03d}" cx="{x:.3f}" cy="{y:.3f}" r="0.17" style="fill:{GREY};stroke:none"/>'
        for i, (x, y) in enumerate((combine(b, vertices) for b in bary), 1)]))
    offsets = [(1.2, 0.8, "start"), (1.4, 0.9, "start"), (1.6, -0.4, "start")]
    items += [text(f"{prefix}_vertex_{i}", x + dx, y + dy, f"**{vertex_name}**_{{{i}}}", T6, anchor)
              for i, ((x, y), (dx, dy, anchor)) in enumerate(zip(vertices, offsets), 1)]
    items.append(inset)
    return items, vertices


def ones_matrix(prefix, name, x, y, cell, first, labels):
    """k x k frame with ones in the first column (X) or first row (Omega)."""
    items = [rect(f"{prefix}_cell_r{i}_c{j}", x + j * cell, y + i * cell, cell, cell, "#ffffff", "#000000", THIN)
             for i in range(3) for j in range(3)]
    for i in range(3):
        row, col = (i, 0) if first == "column" else (0, i)
        items.append(text(f"{prefix}_one_{i + 1}", x + (col + 0.5) * cell, middle(y + (row + 0.5) * cell, T6), "1", T6,
                          bold=True))
        if first == "column":
            items.append(text(f"{prefix}_row_label_{i + 1}", x + 3 * cell + 1.0, y + (i + 0.5) * cell + 0.7,
                              f"{labels}_{{{i + 1}}}", T6, "start"))
        else:
            items.append(text(f"{prefix}_col_label_{i + 1}", x + (i + 0.5) * cell, y - 1.0,
                              f"{labels}_{{{i + 1}}}", T6))
    items.append(text(f"{prefix}_name", x - 1.2, y + 1.5 * cell + 0.75, f"**{name}** =", T6, "end"))
    return group(prefix, items)


def panel_d(y0):
    scale = 0.66
    left_x, right_x, plot_top, plot_h, plot_w = 3.0, 137.0, y0 + 10.5, 33.0, 36.0
    fx, sx = 49.0, 93.0
    items = [panel_letter("D", 2, y0 + 2.8),
             box("D_title_feature", 8.0, y0 + 4.2, 26.0, 3.6, ["Feature simplex"], T55),
             box("D_title_gsvd", fx - 2.0, y0 + 4.2, sx + plot_w - fx + 4.0, 3.6,
                 ["(k − 1)-dimensional non-trivial GSVD coordinates"], T55),
             box("D_title_sample", right_x + 9.0, y0 + 4.2, 26.0, 3.6, ["Sample simplex"], T55)]
    feature, feature_origin = simplex_3d("D_feature", left_x, y0 + 11.0, scale, FEATURE_FILL, FEATURE_STROKE, FEATURE_OPACITY,
                         "h", "sample", TRIANGLES["feature"], feature_bary)
    sample, sample_origin = simplex_3d("D_sample", right_x, y0 + 11.0, scale, SAMPLE_FILL, SAMPLE_STROKE, SAMPLE_OPACITY,
                        "w", "feature", TRIANGLES["sample"], sample_bary)
    # X and Omega: same size and the same place in their plots, clear of the axes.
    cell, inset_dx, inset_dy = 3.2, plot_w - 11.5, plot_h - 10.8
    x_inset = ones_matrix("D_X", "X", fx + inset_dx, plot_top + inset_dy, cell, "column", "x")
    omega_inset = ones_matrix("D_Omega", "Ω", sx + inset_dx, plot_top + inset_dy, cell, "row", "ω")
    feature_plot, _ = projection_plot("D_feature_gsvd", fx, plot_top, plot_w, plot_h, FEATURE_FILL, FEATURE_OPACITY,
                                      "ψ", "x", feature_bary, x_inset)
    sample_plot, _ = projection_plot("D_sample_gsvd", sx, plot_top, plot_w, plot_h, SAMPLE_FILL, SAMPLE_OPACITY,
                                     "φ", "ω", sample_bary, omega_inset)
    # Elbow arrows drop from below each 3D origin and point at the lower outer corner of the plots.
    drop_y, elbow_y = y0 + 38.0, plot_top + plot_h - 2.0
    left_tip, right_tip = fx - 0.8, sx + plot_w + 6.0
    items += [group("D_feature_simplex", feature), group("D_sample_simplex", sample),
              group("D_feature_projection_plot", feature_plot), group("D_sample_projection_plot", sample_plot),
              arrow("D_feature_projection_arrow", [(feature_origin[0], drop_y), (feature_origin[0], elbow_y),
                                                   (left_tip, elbow_y)]),
              text("D_feature_projection_label", (feature_origin[0] + left_tip) / 2, elbow_y + 3.2,
                   "Projection:  X^{T} = ΨH" + TILDE + "^{T}", T6),
              arrow("D_sample_projection_arrow", [(sample_origin[0], drop_y), (sample_origin[0], elbow_y),
                                                  (right_tip, elbow_y)]),
              text("D_sample_projection_label", (sample_origin[0] + right_tip) / 2, elbow_y + 3.2,
                   "Projection:  Ω = ΦW" + TILDE, T6),
              text("D_linked_equation", 90.0, elbow_y + 9.5,
                   "Linked dual simplex equation:  **ΩMX** = ΦW" + TILDE + "MH" + TILDE + "Ψ^{T} = ΦṼΨ^{T} = "
                   "S_{1..k,*} Z R_{1..k,*}^{T} = **Σ**_{k}", T6)]
    return layer("layer_panelD", "Panel D", items), elbow_y + 9.5


# ---------------------------------------------------------------- panel E: the three marginal choices tested
# (name, marginals a and b, exponent p). Uniform: package targets 1/m and 1/n (a has m entries). Expression:
# a = rho/sum(rho) and b = gamma/sum(gamma) (Liberation Sans has no proportional-to sign). Landa: a = l^2,
# b = h^2 for the leading singular vectors (l, h) of the bi-whitened matrix (ScaleDSO, GeneralDualSimplex 0.44.0).
SCALINGS = [("Uniform§", "a_{i} = 1/m,  b_{j} = 1/n", "−1"),
            ("Expression‡", "a_{i} = ρ_{i}/Σρ,  b_{j} = γ_{j}/Σγ", "−1/2"),
            ("Landa†", "a_{i} = l_{i}^{2},  b_{j} = h_{j}^{2}", "−1/2")]
# Empirical trend: figure/fig2/panelE/empirical_trend.R (the user's 261201_figure2.Rmd) writes these files.
TREND_DIR = HERE / "panelE"
TREND_ORDER = [("uniform", "Uniform", "#D55E00", ""),        # Figure 1 colour for Sinkhorn (After)
               ("expression", "Expression", "#009E73", ""),  # Figure 1 colour for expression (Before)
               ("Landa", "Landa", "#0072B2", ";stroke-dasharray:0.9,0.6")]
TREND_WIDTH = {"uniform": 0.6 * PT, "expression": 1.1 * PT, "Landa": 0.5 * PT}


def read_csv(name):
    import csv
    with open(TREND_DIR / name) as handle:
        return list(csv.DictReader(handle))


def nice_ticks(low, high):
    step = next(s for s in (0.1, 0.2, 0.25, 0.5, 1.0, 2.0) if (high - low) / s <= 5)
    first = -(-low // step) * step
    return [round(first + i * step, 6) for i in range(int((high - first) / step + 1e-9) + 1)]


def tick_label(value):
    return f"{value:g}".replace("-", "−")


def trend_plot(x0, y0, w, h):
    """log10(Z/V) against log10(1/(rho gamma)): binned means, 5-95% band and the OLS line per marginal."""
    binned, trend = read_csv("binned.csv"), {row["MARGINAL"]: row for row in read_csv("trend.csv")}
    lg = lambda v: log(float(v), 10)  # noqa: E731
    xs = [lg(r["inv_rg"]) for r in binned]
    ys = [lg(r[key]) for r in binned for key in ("lower_y", "upper_y")]
    ys += [lg(t["kappa"]) + float(t["slope"]) * lg(t[end]) for t in trend.values() for end in ("min_x", "max_x")]
    pad_x, pad_y = 0.03 * (max(xs) - min(xs)), 0.05 * (max(ys) - min(ys))
    xlo, xhi, ylo, yhi = min(xs) - pad_x, max(xs) + pad_x, min(ys) - pad_y, max(ys) + pad_y
    X = lambda v: x0 + (v - xlo) / (xhi - xlo) * w  # noqa: E731
    Y = lambda v: y0 + h - (v - ylo) / (yhi - ylo) * h  # noqa: E731
    items = [path("E_trend_axis_x", f"M {x0:.3f},{y0 + h:.3f} L {x0 + w:.3f},{y0 + h:.3f}", "#000000", LINE),
             path("E_trend_axis_y", f"M {x0:.3f},{y0:.3f} L {x0:.3f},{y0 + h:.3f}", "#000000", LINE)]
    for v in nice_ticks(xlo, xhi):
        items += [path(f"E_trend_xtick_{tick_label(v)}", f"M {X(v):.3f},{y0 + h:.3f} v 0.6", "#000000", THIN),
                  text(f"E_trend_xtick_label_{tick_label(v)}", X(v), y0 + h + 2.4, tick_label(v), T5)]
    for v in nice_ticks(ylo, yhi):
        items += [path(f"E_trend_ytick_{tick_label(v)}", f"M {x0:.3f},{Y(v):.3f} h -0.6", "#000000", THIN),
                  text(f"E_trend_ytick_label_{tick_label(v)}", x0 - 0.9, Y(v) + 0.6, tick_label(v), T5, "end")]
    items += [text("E_trend_x_label", x0 + w / 2, y0 + h + 5.0, "log_{10}(1/(ρ_{i}γ_{j}))", T55),
              text("E_trend_y_label", x0 - 6.0, y0 + h / 2, "log_{10}(Z_{ij}/V_{ij})", T55, rotate=-90)]
    layers = {"band": [], "means": [], "fit": []}
    for key, name, colour, dash in TREND_ORDER:
        rows = sorted((r for r in binned if r["MARGINAL"] == key), key=lambda r: float(r["inv_rg"]))
        upper = [(X(lg(r["inv_rg"])), Y(lg(r["upper_y"]))) for r in rows]
        lower = [(X(lg(r["inv_rg"])), Y(lg(r["lower_y"]))) for r in rows][::-1]
        band = "M " + " L ".join(f"{x:.3f},{y:.3f}" for x, y in upper + lower) + " Z"
        layers["band"].append(path(f"E_trend_{key}_band", band, "none", 0, colour, ";fill-opacity:0.15"))
        layers["means"].append(group(f"E_trend_{key}_means", [
            f'<circle id="E_trend_{key}_mean_{i:03d}" cx="{X(lg(r["inv_rg"])):.3f}" cy="{Y(lg(r["mean_y"])):.3f}" '
            f'r="0.15" style="fill:{colour};fill-opacity:0.5;stroke:none"/>' for i, r in enumerate(rows, 1)]))
        t = trend[key]
        ends = [(X(lg(t[e])), Y(float(t["intercept"]) + float(t["slope"]) * lg(t[e]))) for e in ("min_x", "max_x")]
        layers["fit"].append(path(f"E_trend_{key}_fit", f"M {ends[0][0]:.3f},{ends[0][1]:.3f} L {ends[1][0]:.3f},{ends[1][1]:.3f}",
                                  colour, TREND_WIDTH[key], extra=dash + ";stroke-linecap:butt"))
    # Bands, then binned means, then fitted lines; Expression is wide and solid under the dashed Landa line.
    items += [group(f"E_trend_{kind}s", layers[kind]) for kind in ("band", "means", "fit")]
    # Inset (top left, empty): the fitted constants. Legend (bottom right, empty): marginal names.
    ix, iy, iw, row = x0 + 1.0, y0 + 0.4, 23.5, 2.2
    inset = [rect("E_fit_frame", ix, iy, iw, 1.3 + 4 * row, "#ffffff", BOX_STROKE, THIN, 0.4),
             text("E_fit_title", ix + 1.0, iy + 2.2, "Fit: Z_{ij}/V_{ij} = κ(ρ_{i}γ_{j})^{p}", T5, "start", bold=True)]
    legend = []
    for number, (key, name, colour, dash) in enumerate(TREND_ORDER, 1):
        t, yy = trend[key], iy + 2.2 + number * row
        inset += [path(f"E_fit_{key}_swatch", f"M {ix + 1.0:.3f},{yy - 0.6:.3f} h 2.6", colour, TREND_WIDTH[key], extra=dash),
                  text(f"E_fit_{key}_equation", ix + 4.4, yy,
                       f"κ = {float(t['kappa']):.2g},  p = {float(t['p']):.2f}".replace("-", "−"), T5, "start")]
        ly = y0 + h - 1.2 - (3 - number) * row
        legend += [path(f"E_legend_{key}_swatch", f"M {x0 + w - 15.5:.3f},{ly - 0.6:.3f} h 2.6", colour,
                        TREND_WIDTH[key], extra=dash),
                   text(f"E_legend_{key}_name", x0 + w - 12.4, ly, name, T5, "start")]
    items += [group("E_fit_inset", inset), group("E_trend_legend", legend)]
    return items


def panel_e(y0):
    x, first_w, cw, rh = 8.0, 20.0, 29.0, 3.8
    y = y0 + 9.0
    items = [panel_letter("E", 2, y0 + 2.8),
             text("E_relation", x, y0 + 6.6, "Scaling:  Z_{ij}/V_{ij} ≈ κ(ρ_{i}γ_{j})^{p}", T7, "start", bold=True)]
    rows = [("Marginal", [name for name, _, _ in SCALINGS], True),
            ("Target a, b", [marginals for _, marginals, _ in SCALINGS], False),
            ("Exponent p", [p for _, _, p in SCALINGS], False)]
    for r, (head, values, header) in enumerate(rows):
        top = y + r * rh
        items += [rect(f"E_table_r{r}_c0_cell", x, top, first_w, rh, BOX_FILL, "#666666", LINE),
                  text(f"E_table_r{r}_c0", x + first_w / 2, middle(top + rh / 2, T5), head, T5, bold=True)]
        for c, value in enumerate(values, 1):
            left = x + first_w + (c - 1) * cw
            size = T5 if header else T6
            items += [rect(f"E_table_r{r}_c{c}_cell", left, top, cw, rh, BOX_FILL if header else "#ffffff", "#666666", LINE),
                      text(f"E_table_r{r}_c{c}", left + cw / 2, middle(top + rh / 2, size), value, size, bold=header)]
    notes = ["ρ_{i}, γ_{j}: row and column means of V",
             "κ: a positive constant",
             "§ Z reproduces the Sinkhorn scaling used in Figure 1.",
             "‡ The SVD of Z is correspondence analysis of Ṽ with the trivial dimension kept.",
             "† Z reproduces Landa's bi-whitening of Poisson data; l, h: leading singular vectors of this bi-whitened matrix."]
    note_top = y + 3 * rh + 2.8
    items += [text(f"E_note_{number}", x, note_top + (number - 1) * 2.5, line, T5, "start",
                   colour="#000000" if number <= 2 else "#404040")
              for number, line in enumerate(notes, 1)]
    px, pw, ph = 131.0, 47.0, 22.0
    items += [box("E_trend_title", px - 7.0, y0 + 4.2, pw + 7.0, 3.6, ["Empirical trend"], T55)]
    items += trend_plot(px, y0 + 9.5, pw, ph)
    bottom = max(note_top + (len(notes) - 1) * 2.5 + 1.5, y0 + 9.5 + ph + 6.0)
    return layer("layer_panelE", "Panel E", items), bottom


# ---------------------------------------------------------------- assemble
def document(panel_c, panel_e):
    """Stack the panels."""
    panel_b_layer, b_bottom = panel_b(17.0)
    panel_c_layer, c_bottom = panel_c(b_bottom)
    panel_d_layer, d_bottom = panel_d(c_bottom)
    panel_e_layer, e_bottom = panel_e(d_bottom + 2.5)
    height = round(e_bottom + 1.0, 1)
    body = "\n".join([
        layer("layer_page", "Page", [rect("page_white", 0, 0, WIDTH, height, "#ffffff")]),
        panel_a(), panel_b_layer, panel_c_layer, panel_d_layer, panel_e_layer])
    return (f'<?xml version="1.0" encoding="UTF-8"?>\n'
           f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape" '
           f'xmlns:sodipodi="http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd" id="figure2" '
           f'width="{WIDTH}mm" height="{height}mm" viewBox="0 0 {WIDTH} {height}" version="1.1">\n'
           f'<title id="figure2_title">Figure 2</title>\n'
           f'<sodipodi:namedview id="figure2_view" inkscape:document-units="mm" pagecolor="#ffffff"/>\n'
           f'{body}\n</svg>\n'), height


def main():
    svg, height = document(panel_c, panel_e)
    with open(HERE / "figure2.svg", "x") as handle:
        handle.write(svg)
    (HERE / "input_data.json").write_text(json.dumps({
        "note": "Illustrative values only; no data. B and C use the schematic.py matrices (prescribed marginals).",
        "W": s.W, "H": s.H, "V": s.V, "a": s.a, "b": s.b, "Vtilde": s.Vtilde, "Wtilde": s.Wtilde,
        "M_diagonal": [s.M[j][j] for j in range(k)], "Htilde": s.Htilde, "Z": s.Z,
        "D_source": "figure/fig1/figure1.svg (Figure 1A schematic dots and true simplices)",
        "D_triangles_feature_frame": TRIANGLES, "D_sample_shift": SAMPLE_SHIFT,
        "feature_barycentric": feature_bary, "sample_barycentric": sample_bary}, indent=1) + "\n")
    s.write_package_commit(HERE / "package_commit.txt")
    with open(HERE / "package_commit.txt", "a") as handle:
        handle.write("Exception: the E empirical trend is computed from simulation archives; "
                     "see panelE/package_commit.txt.\n")
    mu = [s.M[j][j] for j in range(k)]
    print(f"page {WIDTH} x {height} mm; m={m} k={k} n={n}")
    s.print_properties()
    print(f"B: max |a - W~ mu| = {max(abs(s.a[i] - sum(s.Wtilde[i][j] * mu[j] for j in range(k))) for i in range(m)):.1e}, "
          f"max |b - H~^T mu| = {max(abs(s.b[q] - sum(s.Htilde[j][q] * mu[j] for j in range(k))) for q in range(n)):.1e}")
    outside = {kind: sum(min(b) < 0 for b in bary) for kind, bary in [("feature", feature_bary), ("sample", sample_bary)]}
    print(f"D: Figure 1A dots, {len(feature_bary)} features and {len(sample_bary)} samples; sample shift {SAMPLE_SHIFT}; "
          f"dots outside the triangle: {outside}; each dot keeps its barycentric coordinates in the 3D and GSVD views")


if __name__ == "__main__":
    main()
