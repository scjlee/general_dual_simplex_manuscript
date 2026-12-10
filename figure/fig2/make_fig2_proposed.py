"""Draw a separate proposed revision of Figure 2 (does not modify figure2.svg).

Incorporates the review and committee consensus:
- Panel A introduces general positive scaling Ṽ = D_a V D_b = W̃ M H̃ upfront,
  with plain-English simplex geometry and consistent component markers.
- Panel B visually separates observed dots -> data-estimated flat 2D plane ->
  dashed unknown model triangle overlay, keeping Ω M X = Σ_k as the hero
  equation and linking plane vs corner recovery to projection vs deconvolution
  error in Figures 1 and 3.
- Panel C reuses the verified saved projections in figure/fig2/panelC/coordinates.csv
  with consistent component vertex markers and tracked example feature/sample
  observations under one shared link bracket.
- Panel D compresses the workflow to one clean strip aligned with README.md
  notation and ends with the bridge question to Figure 3.

Run from the repository root:
    python3 -B figure/fig2/make_fig2_proposed.py
"""
import csv
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from xml.sax.saxutils import escape

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE))
import schematic as s  # noqa: E402

PT = 25.4 / 72
T5, T52, T55, T6, T65, T7, T8 = (p * PT for p in (5.0, 5.2, 5.5, 6.0, 6.5, 7.0, 8.0))
LINE = 0.45 * PT
THIN = 0.40 * PT
MED = 0.55 * PT
FONT = "font-family:'Liberation Sans',Arial,sans-serif"

BOX_FILL, BOX_STROKE, ARROW = "#f4f4f4", "#595959", "#262626"
CALLOUT_FILL, CALLOUT_STROKE = "#fafafa", "#b3b3b3"
GREY = "#4d4d4d"
MUTED = "#555555"
FEATURE_FILL, FEATURE_STROKE, FEATURE_OPACITY = "#e69f00", "#d98f00", 0.14
SAMPLE_FILL, SAMPLE_STROKE, SAMPLE_OPACITY = "#56b4e9", "#3b9ed4", 0.16
FEATURE_TEXT, SAMPLE_TEXT = "#9a6300", "#1b6ca8"

# Colorblind-safe component accents (high contrast on pale amber, pale blue, and grey).
COMP_COLOURS = ["#d55e00", "#009e73", "#8e44ad"]
COMP_SHAPES = ["circle", "square", "diamond"]

TILDE = "\u0303"
WIDTH = 180.0
HEIGHT = 184.0

# Tracked schematic observations (indices from Figure 1A schematic dots) and
# tracked real noiseless observations from figure/fig2/panelC/coordinates.csv.
TRACK_SCHEMATIC_FEATURE_IDX = 98
TRACK_SCHEMATIC_SAMPLE_IDX = 51
TRACK_DATA_FEATURE_ID = "marker1.34"
TRACK_DATA_SAMPLE_ID = "sample117"

# ---------------------------------------------------------------- schematic geometry from Fig 1A
FIG1 = HERE.parent / "fig1" / "figure1.svg"
FIG1_ELEMENTS = {el.get("id"): el for el in ET.parse(FIG1).iter()
                 if el.get("id", "").startswith("schematicA-")}


def fig1_numbers(element_id):
    d = FIG1_ELEMENTS[f"schematicA-{element_id}"].get("d")
    numbers = [float(x) for x in re.findall(r"-?\d+\.?\d*", d)]
    return list(zip(numbers[::2], numbers[1::2]))


def fig1_dots(kind):
    dots = sorted((id_, el) for id_, el in FIG1_ELEMENTS.items()
                  if re.fullmatch(rf"schematicA-{kind}_dot_\d+", id_))
    return [(float(el.get("cx")), float(el.get("cy"))) for _, el in dots]


def barycentric(point, triangle):
    (x1, y1), (x2, y2), (x3, y3) = triangle
    det = (y2 - y3) * (x1 - x3) + (x3 - x2) * (y1 - y3)
    l1 = ((y2 - y3) * (point[0] - x3) + (x3 - x2) * (point[1] - y3)) / det
    l2 = ((y3 - y1) * (point[0] - x3) + (x1 - x3) * (point[1] - y3)) / det
    return [l1, l2, 1 - l1 - l2]


SAMPLE_SHIFT = (fig1_numbers("sample_origin_to_pink_vertex")[0][0]
                - fig1_numbers("feature_origin_to_pink_vertex")[0][0])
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
    corner = f' rx="{rx:.2f}"' if rx else ""
    return (f'<rect id="{id_}" x="{x:.3f}" y="{y:.3f}" width="{w:.3f}" height="{h:.3f}"{corner} '
            f'style="fill:{fill};stroke:{stroke};stroke-width:{width:.4f}{extra}"/>')


def path(id_, d, stroke="#000000", width=LINE, fill="none", extra=""):
    return f'<path id="{id_}" d="{d}" style="fill:{fill};stroke:{stroke};stroke-width:{width:.4f}{extra}"/>'


def arrowhead(id_, x, y, dx, dy, colour=ARROW, size=0.95):
    norm = (dx * dx + dy * dy) ** 0.5
    ux, uy = dx / norm, dy / norm
    bx, by = x - ux * size, y - uy * size
    px, py = -uy * size * 0.48, ux * size * 0.48
    d = f"M {x:.3f},{y:.3f} L {bx + px:.3f},{by + py:.3f} L {bx - px:.3f},{by - py:.3f} Z"
    return f'<path id="{id_}" d="{d}" style="fill:{colour};stroke:none"/>'


def arrow(id_, points, colour=ARROW, width=LINE, size=0.95):
    (x1, y1), (x2, y2) = points[-2], points[-1]
    norm = ((x2 - x1) ** 2 + (y2 - y1) ** 2) ** 0.5
    trimmed = points[:-1] + [(x2 - (x2 - x1) / norm * size * 0.8,
                              y2 - (y2 - y1) / norm * size * 0.8)]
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
    runs, bold, i, buf = [], False, 0, ""
    while i < len(markup):
        if markup.startswith("**", i):
            runs.append((buf, "", bold))
            buf, bold, i = "", not bold, i + 2
        elif markup[i] in "_^" and markup.startswith("{", i + 1):
            close = markup.index("}", i)
            runs.append((buf, "", bold))
            runs.append((markup[i + 2:close], "sub" if markup[i] == "_" else "sup", bold))
            buf, i = "", close + 1
        else:
            buf += markup[i]
            i += 1
    runs.append((buf, "", bold))
    return [r for r in runs if r[0]]


def text(id_, x, y, markup, size=T6, anchor="middle", bold=False, colour="#1a1a1a",
         rotate=None, italic=False):
    spans = []
    for idx, (content, kind, run_bold) in enumerate(parse(markup), 1):
        style = f"font-weight:{'bold' if (run_bold ^ bold) else 'normal'}"
        if italic:
            style += ";font-style:italic"
        if kind:
            style += f";font-size:{max(T5, 0.78 * size):.4f}px;baseline-shift:{'sub' if kind == 'sub' else 'super'}"
        spans.append(f'<tspan id="{id_}_run{idx}" style="{style}">{escape(content)}</tspan>')
    transform = f' transform="rotate({rotate},{x:.3f},{y:.3f})"' if rotate is not None else ""
    return (f'<text id="{id_}" x="{x:.3f}" y="{y:.3f}"{transform} xml:space="preserve" '
            f'style="{FONT};font-size:{size:.4f}px;text-anchor:{anchor};fill:{colour}">'
            + "".join(spans) + "</text>")


def middle(y_centre, size):
    return y_centre + 0.355 * size


def panel_letter(letter, x, y):
    return text(f"panel_label_{letter}", x, y, letter, T7, "start", bold=True, colour="#000000")


def box(id_, x, y, w, h, lines, size=T55, bold=True, rx=0.7, fill=BOX_FILL,
        stroke=BOX_STROKE, width=LINE, line_gap=1.24, colours=None):
    line_height = line_gap * size
    first = y + h / 2 - (len(lines) - 1) * line_height / 2 + 0.355 * size
    items = [rect(f"{id_}_box", x, y, w, h, fill, stroke, width, rx)]
    for i, line in enumerate(lines, 1):
        c = colours[i - 1] if colours else "#1a1a1a"
        items.append(text(f"{id_}_line{i}", x + w / 2, first + (i - 1) * line_height,
                          line, size, bold=bold, colour=c))
    return group(id_, items)


def comp_marker(id_, x, y, comp_idx, r=0.58, stroke="#ffffff", stroke_width=THIN):
    """Distinct color + shape marker for component 1 (circle), 2 (square), 3 (diamond)."""
    colour = COMP_COLOURS[comp_idx]
    shape = COMP_SHAPES[comp_idx]
    if shape == "circle":
        return (f'<circle id="{id_}" cx="{x:.3f}" cy="{y:.3f}" r="{r:.3f}" '
                f'style="fill:{colour};stroke:{stroke};stroke-width:{stroke_width:.4f}"/>')
    if shape == "square":
        side = r * 1.72
        return rect(id_, x - side / 2, y - side / 2, side, side, colour, stroke, stroke_width)
    # diamond
    d_r = r * 1.28
    d = f"M {x:.3f},{y - d_r:.3f} L {x + d_r:.3f},{y:.3f} L {x:.3f},{y + d_r:.3f} L {x - d_r:.3f},{y:.3f} Z"
    return path(id_, d, stroke, stroke_width, colour)


def tracked_dot(id_, x, y, r=0.55):
    """High-contrast tracked observation marker (dark fill with crisp white outer ring)."""
    return group(id_, [
        f'<circle id="{id_}_halo" cx="{x:.3f}" cy="{y:.3f}" r="{r + 0.28:.3f}" '
        f'style="fill:#ffffff;stroke:#1a1a1a;stroke-width:{THIN:.4f}"/>',
        f'<circle id="{id_}_core" cx="{x:.3f}" cy="{y:.3f}" r="{r * 0.68:.3f}" '
        f'style="fill:#1a1a1a;stroke:none"/>'
    ])


def matrix(id_, colours, x, y, cell, frame=LINE):
    cells = [rect(f"{id_}_r{i}_c{j}", x + (j - 1) * cell, y + (i - 1) * cell,
                  cell, cell, fill, "#ffffff", THIN)
             for i, row in enumerate(colours, 1) for j, fill in enumerate(row, 1)]
    outline = rect(f"{id_}_frame", x, y, len(colours[0]) * cell, len(colours) * cell,
                   "none", "#1a1a1a", frame)
    return group(id_, [group(f"{id_}_cells", cells), outline])


# ---------------------------------------------------------------- shared 3D geometry (Panel A)
PLANE = [(14.189, 27.95), (48.661, 27.95), (61.35, 56.45), (1.5, 56.45)]
ORIGIN = (31.425, 55.025)
AXIS_UP, AXIS_DEPTH = (31.425, 28.9), (34.275, 52.555)
AXIS_LEFT, AXIS_RIGHT = (2.83, 60.44), (53.18, 63.907)


def simplex_3d(prefix, x0, y0, scale, fill, stroke, opacity, plane_text_colour,
               vertex_char, axis_word, triangle, bary, track_idx):
    def p(point):
        return (x0 + (point[0] - 1.5) * scale, y0 + (point[1] - 27.95) * scale)

    def d(points, close=False):
        return "M " + " L ".join(f"{x:.3f},{y:.3f}" for x, y in map(p, points)) + (" Z" if close else "")

    vertices = [p(v) for v in triangle]
    plane_pts = [p(pt) for pt in PLANE]
    items = [path(f"{prefix}_plane", d(PLANE, True), stroke, LINE, fill, f";fill-opacity:{opacity}"),
             text(f"{prefix}_plane_note_l1", plane_pts[0][0] + 0.6, plane_pts[0][1] + 2.4,
                  "simplex", T5, "start", colour=plane_text_colour, italic=True),
             text(f"{prefix}_plane_note_l2", plane_pts[0][0] + 0.6, plane_pts[0][1] + 4.4,
                  "plane", T5, "start", colour=plane_text_colour, italic=True),
             path(f"{prefix}_axis_up", d([ORIGIN, AXIS_UP]), GREY, THIN),
             arrowhead(f"{prefix}_axis_up_head", *p(AXIS_UP), 0, -1, GREY, 0.85)]
    for name, end in [("depth", AXIS_DEPTH), ("left", AXIS_LEFT), ("right", AXIS_RIGHT)]:
        (ox, oy), (ex, ey) = p(ORIGIN), p(end)
        items.append(arrow(f"{prefix}_axis_{name}", [(ox, oy), (ex, ey)], GREY, THIN, 0.85))
    items += [path(f"{prefix}_origin_to_vertex_{i}", d([ORIGIN, v]), "#8c8c8c", THIN,
                   extra=";stroke-dasharray:0.18,0.35")
              for i, v in enumerate(triangle, 1)]
    coords = [combine(b, vertices) for b in bary]
    items.append(group(f"{prefix}_dots", [
        f'<circle id="{prefix}_dot_{i:03d}" cx="{x:.3f}" cy="{y:.3f}" r="0.17" style="fill:{GREY};stroke:none"/>'
        for i, (x, y) in enumerate(coords, 1)]))
    edges = " ".join(f"M {a[0]:.3f},{a[1]:.3f} L {b[0]:.3f},{b[1]:.3f}"
                     for a, b in zip(vertices, vertices[1:] + vertices[:1]))
    items.append(path(f"{prefix}_edges", edges, "#1a1a1a", LINE, extra=";stroke-dasharray:1.0,0.6"))
    # Component-colored markers on the 3 unknown model corners
    items += [comp_marker(f"{prefix}_vertex_marker_{i}", x, y, i - 1, r=0.58)
              for i, (x, y) in enumerate(vertices, 1)]
    # Tracked example observation dot
    tx, ty = coords[track_idx]
    items.append(tracked_dot(f"{prefix}_tracked_dot", tx, ty, r=0.52))
    # Vertex labels outside triangle, inside plane
    left_off = (-1.9, 1.0, "end") if prefix == "A_feature" else (-0.4, -1.7, "middle")
    offsets = [(-0.2, 3.0, "middle"), left_off, (1.5, 1.3, "start")]
    items += [text(f"{prefix}_vertex_{i}", x + dx, y + dy,
                   f"**{vertex_char}{TILDE}**_{{{i}}}", T6, anchor, colour=COMP_COLOURS[i - 1])
              for i, ((x, y), (dx, dy, anchor)) in enumerate(zip(vertices, offsets), 1)]
    (lx, ly), (rx, ry) = p(AXIS_LEFT), p(AXIS_RIGHT)
    items += [text(f"{prefix}_axis_left_label", lx + 0.5, ly + 2.1, f"{axis_word}_{{1}}", T5, "start",
                   colour=GREY, rotate=-10.7),
              text(f"{prefix}_axis_right_label", rx - 0.3, ry + 2.1, f"{axis_word}_{{2}}", T5, "end",
                   colour=GREY, rotate=22.2)]
    return items


# ---------------------------------------------------------------- Panel B 2D plane plot
def ones_matrix(prefix, name, x, y, cell, first, labels):
    """k x k vertex matrix with greyed-out constant-1 column (X) or row (Omega)."""
    items = []
    for i in range(3):
        for j in range(3):
            is_one = (j == 0) if first == "column" else (i == 0)
            fill = "#e6e6e6" if is_one else "#ffffff"
            items.append(rect(f"{prefix}_cell_r{i}_c{j}", x + j * cell, y + i * cell,
                              cell, cell, fill, "#262626", THIN))
    for i in range(3):
        row, col = (i, 0) if first == "column" else (0, i)
        items.append(text(f"{prefix}_one_{i + 1}", x + (col + 0.5) * cell,
                          middle(y + (row + 0.5) * cell, T55), "1", T55, bold=True))
        if first == "column":
            items.append(text(f"{prefix}_row_label_{i + 1}", x + 3 * cell + 0.9,
                              middle(y + (i + 0.5) * cell, T55),
                              f"**{labels}**_{{{i + 1}}}", T55, "start", colour=COMP_COLOURS[i]))
        else:
            items.append(text(f"{prefix}_col_label_{i + 1}", x + (i + 0.5) * cell, y - 0.9,
                              f"**{labels}**_{{{i + 1}}}", T52, colour=COMP_COLOURS[i]))
    # Matrix name (unbolded uppercase per README.md)
    items.append(text(f"{prefix}_name", x - 1.1, middle(y + 1.5 * cell, T55), f"{name} =", T55, "end"))
    return group(prefix, items)


def projection_plot(prefix, x0, y0, w, h, fill, stroke, opacity, plane_text_colour,
                    axis, vertex_char, bary, track_idx, inset):
    """2D data-estimated plane (subtle tinted sheet) + observed dots + dashed model triangle overlay."""
    vertices = [(x0 + w - 5.4, y0 + 0.43 * h), (x0 + 4.4, y0 + h - 3.6), (x0 + 3.2, y0 + 2.4)]
    # Subtle rectangular sheet showing the estimated 2D plane enclosing the dots
    plane_pad_x, plane_pad_y = 0.8, 0.4
    items = [
        rect(f"{prefix}_estimated_plane", x0 + plane_pad_x, y0 + plane_pad_y,
             w - plane_pad_x - 0.4, h - plane_pad_y - 0.8,
             fill, stroke, THIN, rx=0.6, extra=";fill-opacity:0.06;stroke-opacity:0.45"),
        text(f"{prefix}_plane_badge", x0 + w - 1.2, y0 + 3.0, "simplex plane from data",
             T5, "end", colour=plane_text_colour, italic=True),
        arrow(f"{prefix}_axis_x", [(x0, y0 + h), (x0 + w + 0.5, y0 + h)], "#1a1a1a", LINE, 0.85),
        arrow(f"{prefix}_axis_y", [(x0, y0 + h), (x0, y0 - 1.0)], "#1a1a1a", LINE, 0.85),
        text(f"{prefix}_axis_x_label", x0 + w + 1.1, y0 + h + 0.6, f"{axis}_{{2}}", T55, "start"),
        text(f"{prefix}_axis_y_label", x0 - 0.9, y0 + 0.5, f"{axis}_{{3}}", T55, "end"),
        # Dashed unknown model triangle overlay
        path(f"{prefix}_triangle", "M " + " L ".join(f"{x:.3f},{y:.3f}" for x, y in vertices) + " Z",
             "#1a1a1a", LINE, fill, f";fill-opacity:{opacity};stroke-dasharray:1.0,0.6"),
    ]
    coords = [combine(b, vertices) for b in bary]
    items.append(group(f"{prefix}_dots", [
        f'<circle id="{prefix}_dot_{i:03d}" cx="{x:.3f}" cy="{y:.3f}" r="0.17" style="fill:{GREY};stroke:none"/>'
        for i, (x, y) in enumerate(coords, 1)]))
    items += [comp_marker(f"{prefix}_vertex_marker_{i}", x, y, i - 1, r=0.62)
              for i, (x, y) in enumerate(vertices, 1)]
    tx, ty = coords[track_idx]
    items.append(tracked_dot(f"{prefix}_tracked_dot", tx, ty, r=0.55))
    offsets = [(1.4, 0.7, "start"), (1.5, 0.8, "start"), (1.4, -0.5, "start")]
    items += [text(f"{prefix}_vertex_{i}", x + dx, y + dy,
                   f"**{vertex_char}**_{{{i}}}", T6, anchor, colour=COMP_COLOURS[i - 1])
              for i, ((x, y), (dx, dy, anchor)) in enumerate(zip(vertices, offsets), 1)]
    items.append(inset)
    return items


# ---------------------------------------------------------------- Panel A
def panel_a():
    # Legend strip centered symmetrically below the normalization arrows
    leg_y = 48.8
    dx = 1.1
    legend = group("A_visual_key", [
        rect("A_key_box", 46.5, leg_y - 2.3, 87.0, 4.4, CALLOUT_FILL, "#d0d0d0", THIN, rx=0.6),
        comp_marker("A_key_c1", 49.0 + dx, leg_y - 0.1, 0, r=0.62),
        text("A_key_c1_lbl", 50.6 + dx, middle(leg_y - 0.1, T5), "Comp. 1", T5, "start", colour=COMP_COLOURS[0]),
        comp_marker("A_key_c2", 63.2 + dx, leg_y - 0.1, 1, r=0.62),
        text("A_key_c2_lbl", 64.8 + dx, middle(leg_y - 0.1, T5), "Comp. 2", T5, "start", colour=COMP_COLOURS[1]),
        comp_marker("A_key_c3", 77.4 + dx, leg_y - 0.1, 2, r=0.62),
        text("A_key_c3_lbl", 79.0 + dx, middle(leg_y - 0.1, T5), "Comp. 3", T5, "start", colour=COMP_COLOURS[2]),
        path("A_key_sep1", f"M {90.2 + dx:.3f},{leg_y - 1.4:.3f} v 2.6", "#cccccc", THIN),
        tracked_dot("A_key_track", 93.0 + dx, leg_y - 0.1, r=0.48),
        text("A_key_track_lbl", 94.8 + dx, middle(leg_y - 0.1, T5), "Tracked dot", T5, "start"),
        path("A_key_sep2", f"M {111.0 + dx:.3f},{leg_y - 1.4:.3f} v 2.6", "#cccccc", THIN),
        path("A_key_dash", f"M {112.8 + dx:.3f},{leg_y - 0.1:.3f} h 4.2", "#1a1a1a", LINE, extra=";stroke-dasharray:0.9,0.5"),
        text("A_key_dash_lbl", 118.0 + dx, middle(leg_y - 0.1, T5), "Model triangle", T5, "start"),
    ])

    items = [
        panel_letter("A", 2.0, 9.2),
        box("A_title_feature", 8.0, 7.2, 34.0, 6.2,
            ["**Feature simplex**", "each dot is a feature"], T55, bold=False,
            colours=["#1a1a1a", MUTED]),
        box("A_title_sample", 138.0, 7.2, 34.0, 6.2,
            ["**Sample simplex**", "each dot is a sample"], T55, bold=False,
            colours=["#1a1a1a", MUTED]),
        # Center box: general positive scaling + hinge sentence
        rect("A_factorization_box", 46.5, 7.2, 87.0, 20.4, BOX_FILL, BOX_STROKE, LINE, rx=0.8),
        text("A_fact_l1", 90.0, 10.7, "**Noiseless rank-k mixture (V = WH) under any positive row & column scaling**", T52),
        text("A_fact_l2", 90.0, 15.4, f"Ṽ = D_{{a}} V D_{{b}} = W{TILDE} M H{TILDE}", T7),
        text("A_fact_l3", 90.0, 19.3,
             "entries sum to 1  ·  M: component shares of total scaled signal", T52, colour=MUTED),
        text("A_fact_l4", 90.0, 22.8,
             "Positive scaling sets totals (**r**, **c**); for fixed V, feasible totals fix Ṽ.",
             T52, colour="#333333"),
        text("A_fact_l5", 90.0, 25.9,
             "Each normalized profile is a weighted average of the k component corners.",
             T52, colour=MUTED, italic=True),
        # Normalization arrows (plain English)
        arrow("A_normalize_rows", [(86.0, 28.0), (86.0, 32.8), (47.5, 32.8)]),
        arrow("A_normalize_columns", [(94.0, 28.0), (94.0, 32.8), (132.5, 32.8)]),
        text("A_row_normalization", 66.5, 36.0, "Normalize features (rows sum to 1)", T55),
        text("A_col_normalization", 113.5, 36.0, "Normalize samples (columns sum to 1)", T55),
        # Subtle under-plot descriptions
        text("A_feature_points", 2.5, 44.2, "Dots: normalized features", T52, "start", colour="#1a1a1a"),
        text("A_feature_vertices", 2.5, 47.0, f"Model corners: component patterns (rows of H{TILDE})", T52, "start", colour=MUTED),
        text("A_sample_points", 177.5, 44.2, "Dots: normalized samples", T52, "end", colour="#1a1a1a"),
        text("A_sample_vertices", 177.5, 47.0, f"Model corners: component profiles (columns of W{TILDE})", T52, "end", colour=MUTED),
        legend,
    ]
    feature = simplex_3d("A_feature", 2.0, 14.3, 0.67, FEATURE_FILL, FEATURE_STROKE,
                         FEATURE_OPACITY, FEATURE_TEXT, "h", "sample",
                         TRIANGLES["feature"], feature_bary, TRACK_SCHEMATIC_FEATURE_IDX)
    sample = simplex_3d("A_sample", 137.5, 14.3, 0.67, SAMPLE_FILL, SAMPLE_STROKE,
                        SAMPLE_OPACITY, SAMPLE_TEXT, "w", "feature",
                        TRIANGLES["sample"], sample_bary, TRACK_SCHEMATIC_SAMPLE_IDX)
    items += [group("A_feature_simplex", feature), group("A_sample_simplex", sample)]
    return layer("layer_panelA", "Panel A", items)


# ---------------------------------------------------------------- Panel B
def panel_b(y0):
    top = y0 + 15.2
    x_inset = ones_matrix("B_X", "X", 31.3, top + 21.4, 2.85, "column", "x")
    omega_inset = ones_matrix("B_Omega", "Ω", 162.3, top + 21.2, 3.05, "row", "ω")
    feature = projection_plot("B_feature", 6.2, top, 37.5, 32.0, FEATURE_FILL, FEATURE_STROKE,
                              FEATURE_OPACITY, FEATURE_TEXT, "ψ", "x",
                              feature_bary, TRACK_SCHEMATIC_FEATURE_IDX, x_inset)
    sample = projection_plot("B_sample", 136.5, top, 37.5, 32.0, SAMPLE_FILL, SAMPLE_STROKE,
                             SAMPLE_OPACITY, SAMPLE_TEXT, "φ", "ω",
                             sample_bary, TRACK_SCHEMATIC_SAMPLE_IDX, omega_inset)

    # Center explanation cards using the generous center space cleanly (aligned 72 mm stack)
    step_box = group("B_two_steps", [
        rect("B_steps_frame", 54.0, top + 0.8, 72.0, 12.6, CALLOUT_FILL, "#c8c8c8", THIN, rx=0.7),
        text("B_step1_head", 56.8, top + 4.2, "**1. Observed dots → simplex plane**", T55, "start"),
        text("B_step1_sub", 59.0, top + 6.7, "Learned from data alone (projection error in Figs. 1, 3)",
             T5, "start", colour=MUTED),
        text("B_step2_head", 56.8, top + 9.6, "**2. Unknown corners inside both planes**", T55, "start"),
        text("B_step2_sub", 59.0, top + 12.1, "Joint fit via link (end-to-end deconvolution error in Figs. 1, 3)",
             T5, "start", colour=MUTED),
    ])

    link_box = group("B_link_block", [
        rect("B_link_frame", 54.0, top + 15.4, 72.0, 16.2, "#ffffff", "#8c8c8c", LINE, rx=0.8),
        text("B_link_title", 90.0, top + 18.8, "**Linked dual-simplex equation**", T6),
        text("B_link_equation", 90.0, top + 23.8, "Ω M X = Σ_{k}", T8),
        text("B_link_gloss", 90.0, top + 27.5,
             "Ω: sample corners · M: shares · X: feature corners · Σ_{k}: diag. top-k singular values",
             T5, colour=MUTED),
        text("B_link_meaning", 90.0, top + 30.2,
             "In fixed coordinates, one valid vertex matrix fixes the other (noiseless rank k).",
             T5, colour="#333333", italic=True),
        arrow("B_link_feature", [(53.5, top + 23.5), (46.2, top + 23.5)]),
        arrow("B_link_sample", [(126.5, top + 23.5), (133.8, top + 23.5)]),
    ])

    items = [
        panel_letter("B", 2.0, y0 + 2.8),
        # Header box: plain English first, CA in sub-line
        rect("B_header_box", 45.0, y0 + 0.6, 90.0, 12.8, BOX_FILL, BOX_STROKE, LINE, rx=0.8),
        text("B_hdr_l1", 90.0, y0 + 4.3, "**One decomposition of Ṽ estimates both simplex planes**", T6),
        text("B_hdr_l2", 90.0, y0 + 8.0,
             "With 3 components, mixtures have 2 free proportions → observed dots trace a simplex plane.", T52),
        text("B_hdr_l3", 90.0, y0 + 11.4,
             "First coordinate is always 1 (grey cells); axes 2–3 locate points on the plane (CA of Ṽ).",
             T52, colour=MUTED),
        # Vertical arrows from Panel A
        text("B_map_feature", 23.5, y0 + 7.2, "Map to plane", T55, "end"),
        text("B_map_feature_sub", 23.5, y0 + 10.0, "(axes ψ_{2}, ψ_{3})", T5, "end", colour=MUTED),
        arrow("B_map_feature_arrow", [(25.8, y0 + 1.8), (25.8, y0 + 13.6)]),
        text("B_map_sample", 156.5, y0 + 7.2, "Map to plane", T55, "start"),
        text("B_map_sample_sub", 156.5, y0 + 10.0, "(axes φ_{2}, φ_{3})", T5, "start", colour=MUTED),
        arrow("B_map_sample_arrow", [(154.2, y0 + 1.8), (154.2, y0 + 13.6)]),
        group("B_feature_projection", feature),
        group("B_sample_projection", sample),
        step_box,
        link_box,
        text("B_feature_note", 2.5, top + 35.8, "Observed features span plane; corners X unknown",
             T52, "start", colour=MUTED),
        text("B_sample_note", 177.5, top + 35.8, "Observed samples span plane; corners Ω unknown",
             T52, "end", colour=MUTED),
    ]
    return layer("layer_panelB", "Panel B", items)


# ---------------------------------------------------------------- Panel C (saved verified CSV)
def read_projections():
    with (HERE / "panelC" / "coordinates.csv").open() as handle:
        rows = list(csv.DictReader(handle))
    return [(row["marginal"], row["simplex"], row["type"], row["id"],
             float(row["dim2"]), float(row["dim3"]))
            for row in rows]


def data_plot(prefix, x, y, rows, limit, tick, fill, stroke, opacity, axis, track_id):
    """Plot verified Panel C coordinates with component-coded vertices and one tracked dot."""
    size = 20.6

    def project(u, v):
        return (x + size * (0.5 + u / (2 * limit)), y + size * (0.5 - v / (2 * limit)))

    vert_rows = [(rid, u, v) for kind, rid, u, v in rows if kind == "vertex"]
    # Keep deterministic component order 1, 2, 3 from pure_feature1..3 / pure_sample1..3
    vert_rows.sort(key=lambda item: int(re.search(r"(\d+)$", item[0]).group(1)))
    vertices = [project(u, v) for _, u, v in vert_rows]
    triangle = "M " + " L ".join(f"{u:.4f},{v:.4f}" for u, v in vertices) + " Z"

    items = [
        rect(f"{prefix}_plane_bg", x + 0.3, y + 0.3, size - 0.6, size - 0.6,
             fill, "none", THIN, extra=";fill-opacity:0.04"),
        path(f"{prefix}_triangle_fill", triangle, "none", LINE, fill, f";fill-opacity:{opacity}"),
        arrow(f"{prefix}_axis_x", [(x, y + size), (x + size + 0.7, y + size)], size=0.75),
        arrow(f"{prefix}_axis_y", [(x, y + size), (x, y - 0.7)], size=0.75),
        text(f"{prefix}_axis_x_label", x + size / 2, y + size + 5.3, f"{axis}_{{2}}", T5),
        text(f"{prefix}_axis_y_label", x - 1.5, y + 0.4, f"{axis}_{{3}}", T5, "end"),
    ]
    for i, value in enumerate((-tick, 0, tick)):
        tx, ty = project(value, value)
        label = f"{value:g}".replace("-", "\u2212")
        items += [
            path(f"{prefix}_x_tick_{i}", f"M {tx:.3f},{y + size:.3f} v 0.65", ARROW, THIN),
            path(f"{prefix}_y_tick_{i}", f"M {x:.3f},{ty:.3f} h -0.65", ARROW, THIN),
            text(f"{prefix}_x_tick_label_{i}", tx, y + size + 2.7, label, T5),
            text(f"{prefix}_y_tick_label_{i}", x - 1.0, middle(ty, T5), label, T5, "end"),
        ]

    tracked_xy = None
    dot_elements = []
    pt_idx = 0
    for kind, rid, u, v in rows:
        if kind != "point":
            continue
        pt_idx += 1
        px, py = project(u, v)
        if rid == track_id:
            tracked_xy = (px, py)
        dot_elements.append(
            f'<circle id="{prefix}_point_{pt_idx}" cx="{px:.4f}" cy="{py:.4f}" r="0.12" '
            f'style="fill:{GREY};fill-opacity:0.58"/>'
        )
    items.append(group(f"{prefix}_dots", dot_elements))
    items.append(path(f"{prefix}_triangle_outline", triangle, "#262626", LINE,
                      extra=";stroke-dasharray:0.85,0.55"))
    # Component-coded pure-vertex markers matching Panels A & B
    items += [comp_marker(f"{prefix}_vertex_{i}", vx, vy, i - 1, r=0.48)
              for i, (vx, vy) in enumerate(vertices, 1)]
    if tracked_xy is not None:
        items.append(tracked_dot(f"{prefix}_tracked", tracked_xy[0], tracked_xy[1], r=0.42))
    return group(prefix, items)


def panel_c(y0, rows):
    items = [
        panel_letter("C", 2.0, y0 + 2.8),
        text("C_heading", 7.2, y0 + 2.8,
             "**Same noiseless mixture under three scalings: both linked simplices survive**",
             T6, "start"),
        text("C_subtitle", 7.2, y0 + 6.0,
             "Each scaling defines its own simplex-plane axes and corner positions; every pair satisfies the same link equation.",
             T52, "start", colour=MUTED),
    ]
    headings = [
        ("Uniform", ["**Uniform marginals** (used in Fig. 1)", "equal totals: r_{i} = 1/m, c_{j} = 1/n"]),
        ("Expression", ["**Expression marginals** (grand-total scaling)", "observed totals: Ṽ = V/T (classical CA)"]),
        ("Random", ["**Random feasible marginals**", "positive random totals (**r**, **c**)"]),
    ]
    spaces = [
        ("feature", "Feature simplex", FEATURE_FILL, FEATURE_STROKE, FEATURE_OPACITY, "ψ", 0.5, TRACK_DATA_FEATURE_ID),
        ("sample", "Sample simplex", SAMPLE_FILL, SAMPLE_STROKE, SAMPLE_OPACITY, "φ", 0.2, TRACK_DATA_SAMPLE_ID),
    ]
    limits = {
        space: 1.15 * max(max(abs(u), abs(v)) for _, simplex, _, _, u, v in rows if simplex == space)
        for space, *_ in spaces
    }
    for i, (marginal, heading_lines) in enumerate(headings):
        x = 2.0 + i * 60.0
        prefix = f"C_{marginal.lower()}"
        items.append(box(f"{prefix}_heading", x, y0 + 8.0, 56.0, 6.4, heading_lines,
                         size=T52, bold=False, colours=["#1a1a1a", MUTED]))
        for j, (space, label, colour, stroke, opacity, axis, tick, track_id) in enumerate(spaces):
            plot_x = x + 5.3 + j * 28.5
            pts = [(kind, rid, u, v) for choice, sp, kind, rid, u, v in rows
                   if choice == marginal and sp == space]
            items += [
                text(f"{prefix}_{space}_title", plot_x + 10.3, y0 + 17.6, label, T52, bold=True),
                data_plot(f"{prefix}_{space}", plot_x, y0 + 19.3, pts, limits[space], tick,
                          colour, stroke, opacity, axis, track_id),
            ]
    # Shared bracket spanning all 3 scalings
    by = y0 + 46.8
    items += [
        path("C_shared_bracket", f"M 6,{by - 1.2:.3f} L 6,{by:.3f} L 174,{by:.3f} L 174,{by - 1.2:.3f}",
             "#595959", THIN),
        text("C_shared_note", 90.0, by + 3.2,
             "**Same link** (Ω M X = Σ_{k}) **holds for every positive scaling**  —  corner positions, component shares M, and Σ_{k} change together.",
             T52, colour="#1a1a1a"),
    ]
    return layer("layer_panelC", "Panel C", items)


# ---------------------------------------------------------------- Panel D (compact workflow + Fig. 3 bridge)
def panel_d(y0):
    top, h = y0 + 4.4, 8.6
    xs = [28.0, 53.5, 83.5, 110.5]
    widths = [21.5, 26.0, 23.0, 17.0]
    mid = top + h / 2
    items = [
        panel_letter("D", 2.0, y0 + 2.8),
        text("D_heading", 7.2, y0 + 2.8, "**Generalized DualSimplex workflow**", T6, "start"),
        text("D_data_label", 6.75, top + 0.7, "V (data)", T5, bold=True),
        matrix("D_data_grid", s.log_colours(s.V), 4.0, top + 1.4, 1.05, THIN),
        text("D_plus", 12.2, middle(mid + 0.5, T6), "+", T6),
        text("D_marginal_label", 18.4, mid - 0.9, "Target totals", T5),
        text("D_marginal_symbols", 18.4, middle(mid + 0.8, T55), "(**r**, **c**)", T55),
        arrow("D_arrow_in", [(24.6, mid), (xs[0] - 0.3, mid)]),
    ]
    steps = [
        ("scale", ["**Scale to target**", "**totals** (**r**, **c**)"]),
        ("planes", ["**Weight by totals &**", "**estimate planes**"]),
        ("corners", ["**Fit linked corners**", "(Ω, X)"]),
        ("reverse", ["**Undo**", "**scaling**"]),
    ]
    items += [box(f"D_step_{name}", x, top, w, h, lines, size=T52, bold=False)
              for x, w, (name, lines) in zip(xs, widths, steps)]
    items += [arrow(f"D_arrow_{i}", [(xs[i - 1] + widths[i - 1] + 0.4, mid), (xs[i] - 0.3, mid)])
              for i in range(1, len(xs))]
    last_edge = xs[-1] + widths[-1]
    ex, eh = last_edge + 4.2, 10.2
    ew = WIDTH - 2.0 - ex
    ey = mid - eh / 2
    items += [
        arrow("D_arrow_out", [(last_edge + 0.4, mid), (ex - 0.3, mid)]),
        text("D_estimate_title", ex + ew / 2, ey - 0.8, "Estimate", T52, bold=True),
        rect("D_estimate_frame", ex, ey, ew, eh, "none", "#666666", LINE, extra=";stroke-dasharray:0.65,0.45"),
        text("D_estimate_W_label", ex + ew * 0.25, ey + 2.7, "Ŵ (profiles)", T5),
        text("D_estimate_H_label", ex + ew * 0.72, ey + 2.7, "Ĥ (coefficients)", T5),
        matrix("D_estimate_W", s.rank_colours(s.W, s.W_COLOUR), ex + ew * 0.25 - 1.5, ey + 3.4, 0.95, THIN),
        text("D_estimate_times", ex + ew * 0.48, middle(ey + 6.3, T6), "×", T6),
        matrix("D_estimate_H", s.rank_colours(s.H, s.H_COLOUR), ex + ew * 0.72 - 2.4, ey + 4.8, 0.95, THIN),
        # Bridge question to Figure 3
        rect("D_bridge_box", 18.0, top + h + 2.6, 144.0, 5.2, "#f7f7f7", "#d0d0d0", THIN, rx=0.7),
        text("D_bridge_text", 90.0, top + h + 5.9,
             "Noiseless: all positive scalings preserve both simplex planes.  **Under noise, which scaling gives better planes and estimates? → Fig. 3**",
             T52, colour="#1a1a1a"),
    ]
    return layer("layer_panelD", "Panel D", items)


def document(rows):
    body = "\n".join([
        layer("layer_page", "Page", [rect("page_white", 0, 0, WIDTH, HEIGHT, "#ffffff")]),
        layer("layer_title", "Title", [
            text("figure_heading", 2.0, 4.3,
                 "For a noiseless rank-k mixture, positive row and column scaling preserves the dual-simplex link and data-estimable planes",
                 T65, "start", bold=True, colour="#000000")]),
        panel_a(),
        panel_b(53.0),
        panel_c(109.0, rows),
        panel_d(161.5),
    ])
    return (f'<?xml version="1.0" encoding="UTF-8"?>\n'
            f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape" '
            f'id="figure2_proposed" width="{WIDTH:.0f}mm" height="{HEIGHT:.0f}mm" '
            f'viewBox="0 0 {WIDTH:.0f} {HEIGHT:.0f}" version="1.1">\n'
            f'<title id="figure2_proposed_title">Figure 2 (Proposed Revision)</title>\n{body}\n</svg>\n')


def main():
    output = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE / "figure2-proposed.svg"
    rows = read_projections()
    artwork = document(rows)
    output.write_text(artwork, encoding="utf-8")
    print(f"Wrote {output} ({WIDTH:.0f} x {HEIGHT:.0f} mm)")
    print(f"Panel A/B schematic points: {len(feature_bary)} features (tracked #{TRACK_SCHEMATIC_FEATURE_IDX + 1}), "
          f"{len(sample_bary)} samples (tracked #{TRACK_SCHEMATIC_SAMPLE_IDX + 1})")
    print(f"Panel C coordinate rows: {len(rows)} (tracked {TRACK_DATA_FEATURE_ID}, {TRACK_DATA_SAMPLE_ID})")


if __name__ == "__main__":
    main()
