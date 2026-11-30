"""Draw Figure 2 (concept schematic, no data) from the user's draft of 2026-11-30.

Run once from the repository root: python3 -B figure/fig2/make_fig2.py
The SVG is opened with mode "x": after the first hand edit it is the master.

All values are illustrative. A uses W and H from schematic.py (the Figure 1b draws)
with r = c = 1, so W~ = W D_w^-1, H~ = D_h^-1 H, M = D_w D_h and V = W~ M H~.
D reuses the dots and triangles of Figure 1A. The projections in D are linear (affine on
the simplex plane), so each dot keeps its barycentric coordinates in the 3D and GSVD views.
Style follows Figure 1 (figure/fig1/figure1.svg): Liberation Sans, 5-7 pt, grey boxes.
"""
import json
from math import log
import re
import sys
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
w0 = [sum(s.W[i][j] for i in range(m)) for j in range(k)]
h0 = [sum(s.H[j]) for j in range(k)]
Wt = [[s.W[i][j] / w0[j] for j in range(k)] for i in range(m)]
Ht = [[s.H[j][q] / h0[j] for q in range(n)] for j in range(k)]
Mdiag = [w0[j] * h0[j] for j in range(k)]
M = [[Mdiag[i] if i == j else 0.0 for j in range(k)] for i in range(k)]

# D reuses the Figure 1A dots and triangles (figure/fig1/figure1.svg, schematic coordinates).
FIG1 = HERE.parent / "fig1" / "figure1.svg"
FIG1_SVG = FIG1.read_text()


def fig1_numbers(element_id):
    """Coordinate pairs of an absolute path (M x,y x,y ... Z) in the Figure 1A schematic."""
    d = re.search(rf'id="schematicA-{element_id}" d="([^"]+)"', FIG1_SVG)[1]
    numbers = [float(x) for x in re.findall(r"-?\d+\.?\d*", d)]
    return list(zip(numbers[::2], numbers[1::2]))


def fig1_dots(kind):
    return [(float(x), float(y)) for x, y in
            re.findall(rf'<circle id="schematicA-{kind}_dot_\d+" cx="([^"]+)" cy="([^"]+)"', FIG1_SVG)]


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


# ---------------------------------------------------------------- panel A: V = W~ M H~
def panel_a():
    cell, top = 2.5, 9.0
    x_v, x_w, x_m, x_h = 6.0, 25.0, 35.0, 45.5
    items = [panel_letter("A", 2, 2.8)]
    for id_, label, x, cols in [("V", "V", x_v, n), ("Wt", "W" + TILDE, x_w, k),
                                ("M", "M", x_m, k), ("Ht", "H" + TILDE, x_h, n)]:
        items.append(text(f"A_{id_}_label", x + cols * cell / 2, top - 1.2, label, T6, bold=True))
    items += [
        matrix("A_V", s.log_colours(s.V), x_v, top, cell),
        text("A_equals", 21.5, top + m * cell / 2 + 1.0, "=", T7),
        matrix("A_Wt", s.rank_colours(Wt, s.W_COLOUR), x_w, top, cell),
        matrix("A_M", s.diagonal_colours(M, s.M_COLOUR), x_m, top, cell),
        matrix("A_Ht", s.rank_colours(Ht, s.H_COLOUR), x_h, top, cell),
    ]
    # Key properties: header level with the matrix labels, body level with V.
    x_box, w_box, header_h = 60.0, 23.0, 3.6
    y_box = top - header_h - 0.6
    body_top, body_h = top, m * cell
    items += [box("A_key_title", x_box, y_box, w_box, header_h, ["Key properties"], T55),
              rect("A_key_frame", x_box, body_top, w_box, body_h, "#ffffff", BOX_STROKE, LINE)]
    formulas = ["Σ_{i}W" + TILDE + "_{ij} = 1", "Σ_{j}H" + TILDE + "_{ij} = 1", "Σ_{j}M_{jj} = Σ_{ij}V_{ij}"]
    step = body_h / len(formulas)
    items += [text(f"A_key_{number}", x_box + 2.5, middle(body_top + (number - 0.5) * step, T6), formula, T6, "start")
              for number, formula in enumerate(formulas, 1)]
    return layer("layer_panelA", "Panel A", items)


# ---------------------------------------------------------------- panel B: workflow
def panel_b():
    bx = 86.0
    top, bottom, h = 4.0, 17.5, 9.0
    xs = [bx + 21.0, bx + 45.5, bx + 70.0]
    w = 21.0
    items = [panel_letter("B", 84, 2.8),
             text("B_data_label", bx, top + h / 2 + 0.7, "V (data)", T55, "start", bold=True),
             matrix("B_data_grid", s.log_colours(s.V), bx + 9.6, top + h / 2 - 3.3, 1.1, THIN),
             box("B_step_scale", xs[0], top, w, h, ["Scale to", "prescribed", "marginals"]),
             box("B_step_standardize", xs[1], top, w, h, ["Marginal", "standardization"]),
             box("B_step_subspace", xs[2], top, w, h, ["Subspace", "estimation"]),
             box("B_step_solution", xs[2], bottom, w, h, ["Find", "solution"]),
             box("B_step_reverse", xs[1], bottom, w, h, ["Reverse", "scaling"]),
             arrow("B_arrow_1", [(bx + 16.0, top + h / 2), (xs[0] - 0.3, top + h / 2)]),
             arrow("B_arrow_2", [(xs[0] + w + 0.4, top + h / 2), (xs[1] - 0.3, top + h / 2)]),
             arrow("B_arrow_3", [(xs[1] + w + 0.4, top + h / 2), (xs[2] - 0.3, top + h / 2)]),
             arrow("B_arrow_4", [(xs[2] + w / 2, top + h + 0.4), (xs[2] + w / 2, bottom - 0.3)]),
             arrow("B_arrow_5", [(xs[2] - 0.4, bottom + h / 2), (xs[1] + w + 0.3, bottom + h / 2)]),
             arrow("B_arrow_6", [(xs[1] - 0.4, bottom + h / 2), (bx + 38.8, bottom + h / 2)])]
    ex, ey, ew, eh = bx + 0.5, bottom - 0.2, 38.0, 9.8
    items += [text("B_estimate_title", ex + ew / 2, ey - 0.9, "Estimate", T55, bold=True),
              rect("B_estimate_frame", ex, ey, ew, eh, "none", "#666666", LINE,
                   extra=";stroke-dasharray:0.65,0.45"),
              text("B_estimate_W_label", ex + 9.5, ey + 2.4, "W (profiles)", T5),
              text("B_estimate_H_label", ex + 28.0, ey + 2.4, "H (proportions)", T5),
              matrix("B_estimate_W", s.rank_colours(s.W, s.W_COLOUR), ex + 8.0, ey + 3.1, 1.0, THIN),
              text("B_estimate_times", ex + 18.5, ey + 6.5, "×", T6),
              matrix("B_estimate_H", s.rank_colours(s.H, s.H_COLOUR), ex + 25.5, ey + 4.6, 1.0, THIN)]
    return layer("layer_panelB", "Panel B", items)


# ---------------------------------------------------------------- panel C: standardization and GSVD
ACCENT, MID, LIGHT = s.M_COLOUR, "#a6a6a6", "#e6e6e6"
Z_STOPS = ["#efe8f6", "#9f86c4", "#4a2c80"]   # Z gets its own scale so it does not look like V~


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
    labels = [("Vt", "**Ṽ** (scaled)", x_vt, n), ("Z", "**Z**", x_z, n), ("St", "**S^{T}**", x_st, n), ("Sigma", "**Σ**", x_sig, n),
              ("R", "**R**", x_r, n), ("Phi", "**Φ**", x_phi, m), ("Psi", "**Ψ**", x_psi, n)]
    items += [text(f"C_{id_}_label", x + cols * cell / 2, top - 1.3, label, T6) for id_, label, x, cols in labels]
    z_mid = top + m * cell / 2
    arrow_x0, arrow_x1 = x_vt + n * cell + 2.0, x_z - 2.0
    sigma = [rect(f"C_Sigma_r{i + 1}_c{j + 1}", x_sig + j * cell, top + i * cell, cell, cell,
                  tier(i) if i == j else "#ffffff", "#ffffff", THIN) for i in range(n) for j in range(n)]
    sigma += [text(f"C_Sigma_value_{i + 1}", x_sig + (i + 0.5) * cell, middle(top + (i + 0.5) * cell, T6), value, T6, bold=True)
              for i, value in [(0, "1")] + [(i, "0") for i in range(k, n)]]
    sigma.append(rect("C_Sigma_frame", x_sig, top, n * cell, n * cell, "none", "#000000", LINE))
    keep_y = top + k * cell / 2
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
        text("C_keep_label", (x_r + n * cell + x_phi) / 2, keep_y - 1.4, "rows 1..k", T5),
        strip_matrix("C_Phi", k, m, x_phi, top, cell, lambda i, j: tier(i), "row", "1^{T}", 2.0),
        strip_matrix("C_Psi", k, n, x_psi, top, cell, lambda i, j: tier(i), "row", "1^{T}", 2.0),
        text("C_Phi_formula", x_phi + m * cell / 2, top + k * cell + 3.4, "Φ = S_{1..k,*} D_{a}^{−1/2}", T6),
        text("C_Psi_formula", x_psi + n * cell / 2, top + k * cell + 3.4, "Ψ = R_{1..k,*} D_{b}^{−1/2}", T6),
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
    offsets = [(-0.3, 3.0, "middle"), (-1.0, 0.9, "end"), (1.4, 1.4, "start")]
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
    vertices = [(x0 + w - 4.0, y0 + 0.43 * h), (x0 + 4.5, y0 + h - 2.0), (x0 + 3.0, y0 + 2.0)]
    items = [arrow(f"{prefix}_axis_x", [(x0, y0 + h), (x0 + w, y0 + h)], "#000000", LINE, 0.9),
             arrow(f"{prefix}_axis_y", [(x0, y0 + h), (x0, y0 - 1.0)], "#000000", LINE, 0.9),
             text(f"{prefix}_axis_x_label", x0 + w + 0.8, y0 + h + 0.8, f"{axis}_{{2}}", T6, "start"),
             text(f"{prefix}_axis_y_label", x0 + 1.0, y0 - 0.2, f"{axis}_{{3}}", T6, "start"),
             path(f"{prefix}_triangle", "M " + " L ".join(f"{x:.3f},{y:.3f}" for x, y in vertices) + " Z",
                  "#404040", LINE, fill, f";fill-opacity:{opacity};stroke-dasharray:1.0,0.6")]
    items.append(group(f"{prefix}_dots", [
        f'<circle id="{prefix}_dot_{i:03d}" cx="{x:.3f}" cy="{y:.3f}" r="0.17" style="fill:{GREY};stroke:none"/>'
        for i, (x, y) in enumerate((combine(b, vertices) for b in bary), 1)]))
    offsets = [(1.0, 0.8, "start"), (1.3, 0.4, "start"), (1.6, -0.4, "start")]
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
            items.append(text(f"{prefix}_row_label_{i + 1}", x + 3 * cell + 0.6, y + (i + 0.5) * cell + 0.7,
                              f"{labels}_{{{i + 1}}}", T6, "start"))
        else:
            items.append(text(f"{prefix}_col_label_{i + 1}", x + (i + 0.5) * cell, y - 0.6,
                              f"{labels}_{{{i + 1}}}", T6))
    items.append(text(f"{prefix}_name", x - 0.8, y + 1.5 * cell + 0.75, f"**{name}** =", T6, "end"))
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
    cell = 3.0
    x_inset = ones_matrix("D_X", "X", fx + plot_w - 11.4, plot_top + plot_h - 10.4, cell, "column", "x")
    omega_inset = ones_matrix("D_Omega", "Ω", sx + plot_w - 9.2, plot_top + plot_h - 9.4, cell, "row", "ω")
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


# ---------------------------------------------------------------- panel E: re-weighting by the marginal choice
SCALINGS = [("Uniform", "−1"), ("Expression", "−1/2"), ("Landa", "−1/2"), ("Homoskedastic", "0")]


def panel_e(y0):
    x, first_w, cw, rh = 8.0, 24.0, 22.0, 3.6
    y = y0 + 9.0
    items = [panel_letter("E", 2, y0 + 2.8),
             text("E_relation", x, y0 + 6.6, "**Z**_{ij} ≈ κ C_{ij}^{p} **V**_{ij}", T7, "start")]
    rows = [("Scaling", [name for name, _ in SCALINGS], True), ("Exponent p", [p for _, p in SCALINGS], False)]
    for r, (head, values, header) in enumerate(rows):
        top = y + r * rh
        items += [rect(f"E_table_r{r}_c0_cell", x, top, first_w, rh, BOX_FILL, "#666666", LINE),
                  text(f"E_table_r{r}_c0", x + first_w / 2, middle(top + rh / 2, T5), head, T5, bold=True)]
        for c, value in enumerate(values, 1):
            left = x + first_w + (c - 1) * cw
            size = T5 if header else T6
            items += [rect(f"E_table_r{r}_c{c}_cell", left, top, cw, rh, BOX_FILL if header else "#ffffff", "#666666", LINE),
                      text(f"E_table_r{r}_c{c}", left + cw / 2, middle(top + rh / 2, size), value, size, bold=header)]
    x_def = x + first_w + 4 * cw + 6.0
    definitions = ["ρ_{i}, γ_{j}: row and column sums of V", "C_{ij} = ρ_{i}γ_{j}", "κ > 0: a constant"]
    note_y = y + 2 * rh + 2.8
    baselines = [middle(y + rh / 2, T6), middle(y + 1.5 * rh, T6), note_y]
    items += [text(f"E_definition_{number}", x_def, baseline, line, T6, "start")
              for number, (baseline, line) in enumerate(zip(baselines, definitions), 1)]
    items.append(text("E_exactness", x, note_y,
                      "Exact for Expression and Homoskedastic (non-negative V with connected support), "
                      "and for all four choices when V has rank one.", T5, "start", colour="#404040"))
    return layer("layer_panelE", "Panel E", items), y + 2 * rh + 4.0


# ---------------------------------------------------------------- assemble
def document(panel_c, panel_e):
    """Stack the panels."""
    panel_c_layer, c_bottom = panel_c(34.0)
    panel_d_layer, d_bottom = panel_d(c_bottom)
    panel_e_layer, e_bottom = panel_e(d_bottom + 2.5)
    height = round(e_bottom + 1.0, 1)
    body = "\n".join([
        layer("layer_page", "Page", [rect("page_white", 0, 0, WIDTH, height, "#ffffff")]),
        panel_a(), panel_b(), panel_c_layer, panel_d_layer, panel_e_layer])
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
        "note": "Illustrative values only; no data. A uses schematic.py W and H with r = c = 1.",
        "W": s.W, "H": s.H, "V": s.V, "w": w0, "h": h0, "Wtilde": Wt, "Htilde": Ht, "M_diagonal": Mdiag,
        "D_source": "figure/fig1/figure1.svg (Figure 1A schematic dots and true simplices)",
        "D_triangles_feature_frame": TRIANGLES, "D_sample_shift": SAMPLE_SHIFT,
        "feature_barycentric": feature_bary, "sample_barycentric": sample_bary}, indent=1) + "\n")
    s.write_package_commit(HERE / "package_commit.txt")
    product = [[sum(Wt[i][j] * Mdiag[j] * Ht[j][q] for j in range(k)) for q in range(n)] for i in range(m)]
    print(f"page {WIDTH} x {height} mm; m={m} k={k} n={n}; A uses r = c = 1")
    print(f"max |V - W~ M H~| = {max(abs(x - y) for x, y in zip(s.entries(s.V), s.entries(product))):.1e}")
    print(f"column sums of W~: {[round(sum(Wt[i][j] for i in range(m)), 15) for j in range(k)]}")
    print(f"row sums of H~: {[round(sum(row), 15) for row in Ht]}")
    print(f"trace(M) = {sum(Mdiag):.12f}, sum(V) = {sum(s.entries(s.V)):.12f}")
    outside = {kind: sum(min(b) < 0 for b in bary) for kind, bary in [("feature", feature_bary), ("sample", sample_bary)]}
    print(f"D: Figure 1A dots, {len(feature_bary)} features and {len(sample_bary)} samples; sample shift {SAMPLE_SHIFT}; "
          f"dots outside the triangle: {outside}; each dot keeps its barycentric coordinates in the 3D and GSVD views")


if __name__ == "__main__":
    main()
