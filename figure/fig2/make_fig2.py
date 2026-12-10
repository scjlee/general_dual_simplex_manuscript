"""Draw the editable Figure 2 from the 2026-12-10 draft.

Run from the repository root. An optional output path lets you generate a proof
without overwriting the master. Panel C uses the saved CA coordinates.
"""
import csv
import json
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
WIDTH = 180

# ---------------------------------------------------------------- illustrative values
# A and B reuse the Figure 1A dots and triangles (figure/fig1/figure1.svg, schematic coordinates).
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


# Figure 1A triangles list the pink (left), green (top) and blue (right) vertices; A and B number them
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


# ---------------------------------------------------------------- shared simplex geometry for A and B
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
    left = (-1.8, 0.9, "end") if prefix == "A_feature" else (-0.2, -1.6, "middle")
    offsets = [(-0.3, 3.0, "middle"), left, (1.4, 1.4, "start")]
    items += [text(f"{prefix}_vertex_{i}", x + dx, y + dy, f"**{vertex}{TILDE}**_{{{i}}}", T6, anchor)
              for i, ((x, y), (dx, dy, anchor)) in enumerate(zip(vertices, offsets), 1)]
    (lx, ly), (rx, ry) = p(AXIS_LEFT), p(AXIS_RIGHT)
    items += [text(f"{prefix}_axis_left_label", lx + 0.6, ly + 2.2, f"{axis_word}₁", T5, "start",
                   colour=GREY, rotate=-10.7),
              text(f"{prefix}_axis_right_label", rx - 0.4, ry + 2.2, f"{axis_word}₂", T5, "end",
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


def panel_a():
    items = [panel_letter("A", 2, 8.1),
             box("A_title_feature", 9, 7.2, 31, 4.1, ["Feature simplex"]),
             box("A_title_sample", 140, 7.2, 31, 4.1, ["Sample simplex"]),
             box("A_factorization", 51, 9.2, 78, 16.7,
                 ["**Noiseless non-negative data V = WH**",
                  f"Ṽ = V/T = W{TILDE}MH{TILDE}     (T = ∑_{{ij}} V_{{ij}})",
                  "∑_{ij} Ṽ_{ij} = 1,   **r** = Ṽ**1**,   **c** = Ṽ^{T}**1**"], T6, bold=False),
             arrow("A_normalize_rows", [(87, 27.4), (87, 33), (49.5, 33)]),
             arrow("A_normalize_columns", [(93, 27.4), (93, 33), (130.5, 33)]),
             text("A_row_normalization", 68.5, 36.1, "Normalize rows:  D_{r}^{−1}Ṽ", T6),
             text("A_col_normalization", 111.5, 36.1, "Normalize columns:  ṼD_{c}^{−1}", T6),
             text("A_feature_points", 3, 40.8, "Points: rows of D_{r}^{−1}Ṽ (sum to 1)", T6, "start"),
             text("A_feature_vertices", 3, 43.9, f"Vertices: rows of H{TILDE}", T6, "start"),
             text("A_sample_points", 177, 40.8, "Points: columns of ṼD_{c}^{−1} (sum to 1)", T6, "end"),
             text("A_sample_vertices", 177, 43.9, f"Vertices: columns of W{TILDE}", T6, "end")]
    feature, _ = simplex_3d("A_feature", 2, 11.9, 0.68, FEATURE_FILL, FEATURE_STROKE,
                            FEATURE_OPACITY, "h", "sample", TRIANGLES["feature"], feature_bary)
    sample, _ = simplex_3d("A_sample", 137, 11.9, 0.68, SAMPLE_FILL, SAMPLE_STROKE,
                           SAMPLE_OPACITY, "w", "feature", TRIANGLES["sample"], sample_bary)
    items += [group("A_feature_simplex", feature), group("A_sample_simplex", sample)]
    return layer("layer_panelA", "Panel A", items)


def panel_b(y0):
    top = y0 + 13.8
    x_inset = ones_matrix("B_X", "X", 32.3, top + 22, 2.9, "column", "x")
    omega_inset = ones_matrix("B_Omega", "Ω", 163.3, top + 22, 2.9, "row", "ω")
    feature, _ = projection_plot("B_feature", 6, top, 38, 32, FEATURE_FILL, FEATURE_OPACITY,
                                 "ψ", "x", feature_bary, x_inset)
    sample, _ = projection_plot("B_sample", 137, top, 37, 32, SAMPLE_FILL, SAMPLE_OPACITY,
                                "φ", "ω", sample_bary, omega_inset)
    items = [panel_letter("B", 2, y0 + 2.8),
             box("B_correspondence_analysis", 47, y0 + 0.6, 86, 14.1,
                 ["**Correspondence analysis estimates the subspaces (Φ, Ψ)**",
                  "Z = D_{r}^{−1/2}ṼD_{c}^{−1/2}",
                  "ΦṼΨ^{T} = Σ_{k}  (top k singular values of Z)"], T6, bold=False),
             text("B_project_feature", 17.8, y0 + 7.1, "Projection to Ψ"),
             text("B_project_sample", 162.0, y0 + 7.1, "Projection to Φ"),
             arrow("B_project_feature_arrow", [(32.8, y0 + 2.2), (32.8, y0 + 12.3)]),
             arrow("B_project_sample_arrow", [(147.2, y0 + 2.2), (147.2, y0 + 12.3)]),
             group("B_feature_projection", feature), group("B_sample_projection", sample),
             text("B_link_title", 90, y0 + 28.5, "Linked dual simplex equation", T7, bold=True),
             text("B_link_equation", 90, y0 + 33.1, "**ΩMX** = ΦṼΨ^{T} = **Σ**_{k}", T7),
             arrow("B_link_feature", [(62, y0 + 30.4), (51, y0 + 30.4)]),
             arrow("B_link_sample", [(118, y0 + 30.4), (129, y0 + 30.4)]),
             text("B_feature_points", 3, top + 36, "Points: rows of D_{r}^{−1}ṼΨ^{T}", T6, "start"),
             text("B_feature_vertices", 3, top + 39.1, f"Vertices: rows of X = H{TILDE}Ψ^{{T}}", T6, "start"),
             text("B_sample_points", 178, top + 36, "Points: columns of ΦṼD_{c}^{−1}", T6, "end"),
             text("B_sample_vertices", 178, top + 39.1, f"Vertices: columns of Ω = ΦW{TILDE}", T6, "end")]
    return layer("layer_panelB", "Panel B", items)


def read_projections():
    with (HERE / "panelC" / "coordinates.csv").open() as handle:
        rows = list(csv.DictReader(handle))
    return [(row["marginal"], row["simplex"], row["type"], float(row["dim2"]), float(row["dim3"]))
            for row in rows]


def data_plot(prefix, x, y, rows, limit, tick, fill, opacity, axis):
    """Use the same limits and aspect ratio for each marginal within a simplex space."""
    size = 20.6

    def project(u, v):
        return (x + size * (0.5 + u / (2 * limit)), y + size * (0.5 - v / (2 * limit)))

    vertices = [project(u, v) for kind, u, v in rows if kind == "vertex"]
    triangle = "M " + " L ".join(f"{u:.4f},{v:.4f}" for u, v in vertices) + " Z"
    items = [path(f"{prefix}_triangle_fill", triangle, "none", LINE, fill, f";fill-opacity:{opacity}"),
             arrow(f"{prefix}_axis_x", [(x, y + size), (x + size + 0.8, y + size)], size=0.75),
             arrow(f"{prefix}_axis_y", [(x, y + size), (x, y - 0.7)], size=0.75),
             text(f"{prefix}_axis_x_label", x + size / 2, y + size + 5.6, f"{axis}_{{2}}", T5),
             text(f"{prefix}_axis_y_label", x - 1.6, y + 0.4, f"{axis}_{{3}}", T5, "end")]
    for i, value in enumerate((-tick, 0, tick)):
        tx, ty = project(value, value)
        label = f"{value:g}".replace("-", "−")
        items += [path(f"{prefix}_x_tick_{i}", f"M {tx:.3f},{y + size:.3f} v 0.7", ARROW, THIN),
                  path(f"{prefix}_y_tick_{i}", f"M {x:.3f},{ty:.3f} h -0.7", ARROW, THIN),
                  text(f"{prefix}_x_tick_label_{i}", tx, y + size + 2.8, label, T5),
                  text(f"{prefix}_y_tick_label_{i}", x - 1.1, middle(ty, T5), label, T5, "end")]
    items.append(group(f"{prefix}_dots", [
        f'<circle id="{prefix}_point_{i}" cx="{u:.4f}" cy="{v:.4f}" r="0.12" '
        f'style="fill:{GREY};fill-opacity:0.62"/>'
        for i, (u, v) in enumerate((project(u, v) for kind, u, v in rows if kind == "point"), 1)]))
    items.append(path(f"{prefix}_triangle_outline", triangle, GREY, LINE, extra=";stroke-dasharray:0.85,0.55"))
    items.extend(
        f'<circle id="{prefix}_vertex_{i}" cx="{u:.4f}" cy="{v:.4f}" r="0.31" '
        f'style="fill:{fill};stroke:{GREY};stroke-width:{THIN:.4f}"/>'
        for i, (u, v) in enumerate(vertices, 1))
    return group(prefix, items)


def panel_c(y0, rows):
    items = [panel_letter("C", 2, y0 + 2.8),
             text("C_scaling_input", 19.8, y0 + 7.6, "V + (**r**, **c**)", T7),
             arrow("C_scaling_arrow", [(35, y0 + 6.8), (83, y0 + 6.8)]),
             text("C_scaling_method", 59, y0 + 5.1, "Sinkhorn–Knopp algorithm", T6),
             text("C_scaling_find", 59, y0 + 10.2, "Find D_{a} and D_{b}", T55),
             text("C_scaling_output", 130, y0 + 7.6, "D_{a}VD_{b} = Ṽ with row sums **r** and column sums **c**", T7)]
    headings = [("Uniform", "Uniform marginals (r_{i} = 1/m, c_{j} = 1/n)"),
                ("Expression", "Expression marginals (Ṽ = V/T)"),
                ("Random", "Random marginals (r, c)")]
    spaces = [("feature", "Feature simplex", FEATURE_FILL, FEATURE_OPACITY, "ψ", 0.5),
              ("sample", "Sample simplex", SAMPLE_FILL, SAMPLE_OPACITY, "φ", 0.2)]
    limits = {space: 1.15 * max(max(abs(u), abs(v)) for _, simplex, _, u, v in rows if simplex == space)
              for space, *_ in spaces}
    for i, (marginal, heading) in enumerate(headings):
        x = 2 + i * 60
        prefix = f"C_{marginal.lower()}"
        items.append(box(f"{prefix}_heading", x, y0 + 13.3, 56, 4.0, [heading]))
        for j, (space, label, colour, opacity, axis, tick) in enumerate(spaces):
            plot_x = x + 5.3 + j * 28.5
            points = [(kind, u, v) for choice, kind_space, kind, u, v in rows
                      if choice == marginal and kind_space == space]
            items += [text(f"{prefix}_{space}_title", plot_x + 10.3, y0 + 21, label, T55, bold=True),
                      data_plot(f"{prefix}_{space}", plot_x, y0 + 23.1, points, limits[space], tick, colour, opacity, axis)]
    return layer("layer_panelC", "Panel C", items)


# ---------------------------------------------------------------- panel D: workflow (one row)
def panel_d(y0):
    top, h = y0 + 5.0, 9.0
    xs = [28.5, 53.0, 91.0, 115.0]
    widths = [20.0, 33.5, 19.5, 19.5]
    mid = top + h / 2
    items = [panel_letter("D", 2, y0 + 2.8),
             text("D_data_label", 6.75, top + 0.9, "V (data)", T5, bold=True),
             matrix("D_data_grid", s.log_colours(s.V), 4.0, top + 1.6, 1.1, THIN),
             text("D_plus", 12.6, middle(mid + 0.6, T6), "+", T6),
             text("D_marginal_label", 18.6, mid - 1.0, "Marginal choice", T5),
             text("D_marginal_symbols", 18.6, middle(mid + 0.6, T6), "(**r**, **c**)", T6),
             arrow("D_arrow_in", [(24.9, mid), (xs[0] - 0.3, mid)])]
    steps = [("scale", ["Scale to", "prescribed", "marginals"]),
             ("subspace", ["Marginal standardization", "and subspace estimation"]), ("solution", ["Find", "solution"]),
             ("reverse", ["Reverse", "scaling"])]
    items += [box(f"D_step_{name}", x, top, w, h, lines) for x, w, (name, lines) in zip(xs, widths, steps)]
    items += [arrow(f"D_arrow_{i}", [(xs[i - 1] + widths[i - 1] + 0.4, mid), (xs[i] - 0.3, mid)]) for i in range(1, len(xs))]
    last_edge = xs[-1] + widths[-1]
    ex, eh = last_edge + 4.5, 9.8
    ew = WIDTH - 2.0 - ex
    ey = mid - eh / 2
    items += [arrow("D_arrow_out", [(last_edge + 0.4, mid), (ex - 0.3, mid)]),
              text("D_estimate_title", ex + ew / 2, ey - 0.9, "Estimate", T55, bold=True),
              rect("D_estimate_frame", ex, ey, ew, eh, "none", "#666666", LINE, extra=";stroke-dasharray:0.65,0.45"),
              text("D_estimate_W_label", ex + ew * 0.25, ey + 2.4, "W (profiles)", T5),
              text("D_estimate_H_label", ex + ew * 0.73, ey + 2.4, "H (proportions)", T5),
              matrix("D_estimate_W", s.rank_colours(s.W, s.W_COLOUR), ex + ew * 0.25 - 1.5, ey + 3.1, 1.0, THIN),
              text("D_estimate_times", ex + ew * 0.49, middle(ey + 6.1, T6), "×", T6),
              matrix("D_estimate_H", s.rank_colours(s.H, s.H_COLOUR), ex + ew * 0.73 - 2.5, ey + 4.6, 1.0, THIN)]
    return layer("layer_panelD", "Panel D", items)


def document(rows):
    height = 174
    body = "\n".join([
        layer("layer_page", "Page", [rect("page_white", 0, 0, WIDTH, height, "#ffffff")]),
        layer("layer_title", "Title", [
            text("figure_heading", 2, 3.8, "Any positive row and column scaling preserves linked dual simplices",
                 T7, "start", bold=True)]),
        panel_a(), panel_b(47), panel_c(103, rows), panel_d(156)])
    return (f'<?xml version="1.0" encoding="UTF-8"?>\n'
            f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape" '
            f'id="figure2" width="{WIDTH}mm" height="{height}mm" viewBox="0 0 {WIDTH} {height}" version="1.1">\n'
            f'<title id="figure2_title">Figure 2</title>\n{body}\n</svg>\n')


def main():
    output = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE / "figure2.svg"
    rows = read_projections()
    artwork = document(rows)
    with output.open("x") as handle:
        handle.write(artwork)
    print(f"Panel A and B schematic points: {len(feature_bary)} features and {len(sample_bary)} samples")
    print(f"Panel C coordinate rows: {len(rows)}")


if __name__ == "__main__":
    main()
