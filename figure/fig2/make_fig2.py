"""Draw Figure 2 layout matching the promoted revision.

Note: figure/fig2/figure2.svg is now the hand-edited Inkscape master (with the
user's split Panel 2A box title from commit 7fb56d6); do not overwrite it by
running this script without an explicit output path argument.

Incorporates the streamlined 2026-12-10 layout and constraints:
- Lean, non-wordy text across Panels A–D while preserving noiseless rank-k
  precision and README.md notation.
- Monochrome vertices (no distracting vertex colors) and no tracked dot.
- Panel B coordinate axes cross near the interior center of each simplex plane
  so they do not imply positive-only coordinates, with corrected GSVD/CA
  projection formulas matching README.md lines 108–114.
- Panel C reads the verified seed-1000 projections in figure/fig2/panelC/coordinates.csv.

Run from the repository root (pass a scratch path to avoid overwriting figure2.svg):
    python3 -B figure/fig2/make_fig2.py out/figure2_check.svg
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
T5, T52, T55, T58, T6, T62, T65, T7, T8 = (p * PT for p in (5.0, 5.2, 5.5, 5.8, 6.0, 6.2, 6.5, 7.0, 8.0))
LINE = 0.45 * PT
THIN = 0.40 * PT
FONT = "font-family:'Liberation Sans',Arial,sans-serif"

BOX_FILL, BOX_STROKE, ARROW = "#f4f4f4", "#595959", "#262626"
GREY = "#4d4d4d"
MUTED = "#555555"
FEATURE_FILL, FEATURE_STROKE, FEATURE_OPACITY = "#e69f00", "#d98f00", 0.14
SAMPLE_FILL, SAMPLE_STROKE, SAMPLE_OPACITY = "#56b4e9", "#3b9ed4", 0.16
FEATURE_TEXT, SAMPLE_TEXT = "#9a6300", "#1b6ca8"

TILDE = "\u0303"
WIDTH = 180.0
HEIGHT = 182.0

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
               vertex_char, axis_word, triangle, bary):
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
    # Corner labels: bold column vectors (w̃_i), regular weight for row labels (h̃_i) per README.md
    left_off = (-1.6, 0.9, "end") if prefix == "A_feature" else (-0.3, -1.5, "middle")
    offsets = [(-0.2, 2.9, "middle"), left_off, (1.3, 1.3, "start")]
    v_bold = (vertex_char == "w")
    items += [text(f"{prefix}_vertex_{i}", x + dx, y + dy,
                   f"{vertex_char}{TILDE}_{{{i}}}", T6, anchor, bold=v_bold, colour="#1a1a1a")
              for i, ((x, y), (dx, dy, anchor)) in enumerate(zip(vertices, offsets), 1)]
    (lx, ly), (rx, ry) = p(AXIS_LEFT), p(AXIS_RIGHT)
    items += [text(f"{prefix}_axis_left_label", lx + 0.5, ly + 2.1, f"{axis_word}_{{1}}", T5, "start",
                   colour=GREY, rotate=-10.7),
              text(f"{prefix}_axis_right_label", rx - 0.3, ry + 2.1, f"{axis_word}_{{2}}", T5, "end",
                   colour=GREY, rotate=22.2)]
    return items


# ---------------------------------------------------------------- Panel B 2D plane plot (centered axes)
def ones_matrix(prefix, name, x, y, cell, first, labels, coord_symbol):
    """k x k vertex matrix with greyed-out constant-1 column (X) or row (Omega),
    plus coordinate labels (ψ1..ψ3 on X columns; φ1..φ3 on Omega rows)."""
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
            # Row labels: feature corners x1..x3; Column labels: coordinates ψ1..ψ3
            items.append(text(f"{prefix}_row_label_{i + 1}", x + 3 * cell + 0.85,
                              middle(y + (i + 0.5) * cell, T52),
                              f"{labels}_{{{i + 1}}}", T52, "start", colour="#1a1a1a"))
            items.append(text(f"{prefix}_col_label_{i + 1}", x + (i + 0.5) * cell, y - 0.9,
                              f"{coord_symbol}_{{{i + 1}}}", T5, colour=MUTED))
        else:
            # Column labels: sample corners ω1..ω3 (bold column vectors); Row labels: coordinates φ1..φ3
            items.append(text(f"{prefix}_col_label_{i + 1}", x + (i + 0.5) * cell, y - 0.9,
                              f"**{labels}**_{{{i + 1}}}", T52, colour="#1a1a1a"))
            items.append(text(f"{prefix}_row_label_{i + 1}", x + 3 * cell + 0.85,
                              middle(y + (i + 0.5) * cell, T5),
                              f"{coord_symbol}_{{{i + 1}}}", T5, "start", colour=MUTED))
    items.append(text(f"{prefix}_name", x - 1.1, middle(y + 1.5 * cell, T55), f"{name} =", T55, "end"))
    return group(prefix, items)


def projection_plot(prefix, x0, y0, w, h, fill, stroke, opacity, plane_text_colour,
                    axis, vertex_char, bary, inset):
    """2D simplex plane with axes crossing near the interior center (no positive-only implication)."""
    # Vertices sit inside the tinted plane; vertex 1 sits cleanly above the horizontal axis.
    vertices = [(x0 + w - 5.4, y0 + 0.36 * h), (x0 + 4.4, y0 + h - 3.6), (x0 + 3.6, y0 + 2.8)]
    # Crossing origin near the triangle centroid (1/3 sum of vertices ~ x0+13.4, y0+14.3),
    # placed at (x0+14.0, y0+15.6) so horizontal axis clears vertex 1 above and inset matrix below.
    cx, cy = x0 + 14.0, y0 + 15.6
    plane_pad_x, plane_pad_y = 0.6, 0.4
    items = [
        rect(f"{prefix}_estimated_plane", x0 + plane_pad_x, y0 + plane_pad_y,
             w - plane_pad_x - 0.4, h - plane_pad_y - 0.6,
             fill, stroke, THIN, rx=0.6, extra=";fill-opacity:0.06;stroke-opacity:0.45"),
        text(f"{prefix}_plane_badge", x0 + w - 1.2, y0 + 3.0, "simplex plane from data",
             T5, "end", colour=plane_text_colour, italic=True),
        # Dashed triangle fill sits below centered coordinate axes and dots
        path(f"{prefix}_triangle_fill", "M " + " L ".join(f"{x:.3f},{y:.3f}" for x, y in vertices) + " Z",
             "none", LINE, fill, f";fill-opacity:{opacity}"),
        # Centered crossing axes (extended coordinate 3 so ψ3/φ3 sit cleanly above the plane border)
        arrow(f"{prefix}_axis_x", [(x0 - 0.4, cy), (x0 + w + 1.2, cy)], "#404040", THIN, 0.85),
        arrow(f"{prefix}_axis_y", [(cx, y0 + h + 0.4), (cx, y0 - 4.0)], "#404040", THIN, 0.85),
        text(f"{prefix}_axis_x_label", x0 + w + 1.9, middle(cy, T55), f"{axis}_{{2}}", T55, "start"),
        text(f"{prefix}_axis_y_label", cx - 1.3, y0 - 1.9, f"{axis}_{{3}}", T55, "end"),
        path(f"{prefix}_triangle_outline", "M " + " L ".join(f"{x:.3f},{y:.3f}" for x, y in vertices) + " Z",
             "#1a1a1a", LINE, "none", extra=";stroke-dasharray:1.0,0.6"),
    ]
    coords = [combine(b, vertices) for b in bary]
    items.append(group(f"{prefix}_dots", [
        f'<circle id="{prefix}_dot_{i:03d}" cx="{x:.3f}" cy="{y:.3f}" r="0.17" style="fill:{GREY};stroke:none"/>'
        for i, (x, y) in enumerate(coords, 1)]))
    offsets = [(1.2, 0.7, "start"), (1.3, 0.8, "start"), (1.2, -0.5, "start")]
    v_bold = (vertex_char == "ω")
    items += [text(f"{prefix}_vertex_{i}", x + dx, y + dy,
                   f"{vertex_char}_{{{i}}}", T6, anchor, bold=v_bold, colour="#1a1a1a")
              for i, ((x, y), (dx, dy, anchor)) in enumerate(zip(vertices, offsets), 1)]
    items.append(inset)
    return items


# ---------------------------------------------------------------- Panel A
def panel_a(y0=0.0):
    items = [
        panel_letter("A", 2.0, y0 + 4.4),
        box("A_title_feature", 7.5, y0 + 2.4, 33.5, 6.2,
            ["**Feature simplex**", "each dot is a feature"], T55, bold=False,
            colours=["#1a1a1a", MUTED]),
        box("A_title_sample", 139.0, y0 + 2.4, 33.5, 6.2,
            ["**Sample simplex**", "each dot is a sample"], T55, bold=False,
            colours=["#1a1a1a", MUTED]),
        # Center box matches Panel B header box width (93.0 mm) with larger fonts
        rect("A_factorization_box", 43.5, y0 + 2.6, 93.0, 18.4, BOX_FILL, BOX_STROKE, LINE, rx=0.8),
        text("A_fact_l1", 90.0, y0 + 6.8,
             "**Noiseless nonnegative rank-k signal V = WH under positive row and column scaling**", T58),
        text("A_fact_l2", 90.0, y0 + 12.6, f"Ṽ = D_{{a}} V D_{{b}} = W{TILDE} M H{TILDE}", T8),
        text("A_fact_l3", 90.0, y0 + 17.8,
             "∑_{ij} Ṽ_{ij} = 1;  row sums **r**;  column sums **c**", T65, colour="#333333"),
        # Normalization arrows
        arrow("A_normalize_rows", [(86.0, y0 + 21.5), (86.0, y0 + 26.8), (47.5, y0 + 26.8)]),
        arrow("A_normalize_columns", [(94.0, y0 + 21.5), (94.0, y0 + 26.8), (132.5, y0 + 26.8)]),
        text("A_row_normalization", 66.5, y0 + 30.2, "Normalize features (rows sum to 1)", T58),
        text("A_col_normalization", 113.5, y0 + 30.2, "Normalize samples (columns sum to 1)", T58),
        # Concise under-plot descriptions
        text("A_feature_points", 2.5, y0 + 38.4, "Dots: normalized features", T52, "start", colour="#1a1a1a"),
        text("A_feature_vertices", 2.5, y0 + 41.2, f"Corners: rows of H{TILDE}", T52, "start", colour=MUTED),
        text("A_sample_points", 177.5, y0 + 38.4, "Dots: normalized samples", T52, "end", colour="#1a1a1a"),
        text("A_sample_vertices", 177.5, y0 + 41.2, f"Corners: columns of W{TILDE}", T52, "end", colour=MUTED),
    ]
    feature = simplex_3d("A_feature", 2.0, y0 + 9.5, 0.67, FEATURE_FILL, FEATURE_STROKE,
                         FEATURE_OPACITY, FEATURE_TEXT, "h", "sample",
                         TRIANGLES["feature"], feature_bary)
    sample = simplex_3d("A_sample", 137.5, y0 + 9.5, 0.67, SAMPLE_FILL, SAMPLE_STROKE,
                        SAMPLE_OPACITY, SAMPLE_TEXT, "w", "feature",
                        TRIANGLES["sample"], sample_bary)
    items += [group("A_feature_simplex", feature), group("A_sample_simplex", sample)]
    return layer("layer_panelA", "Panel A", items)


# ---------------------------------------------------------------- Panel B
def panel_b(y0):
    top = y0 + 21.8
    # Left plot at x0=5.2 (w=37.5 -> right=42.7, axis label ends ~47.5);
    # Right plot at x0=135.5 (w=37.5 -> right=173.0, axis label ends ~177.8).
    x_inset = ones_matrix("B_X", "X", 29.4, top + 21.4, 3.05, "column", "x", "ψ")
    omega_inset = ones_matrix("B_Omega", "Ω", 159.0, top + 21.4, 3.05, "row", "ω", "φ")
    feature = projection_plot("B_feature", 5.2, top, 37.5, 32.0, FEATURE_FILL, FEATURE_STROKE,
                              FEATURE_OPACITY, FEATURE_TEXT, "ψ", "x", feature_bary, x_inset)
    sample = projection_plot("B_sample", 135.5, top, 37.5, 32.0, SAMPLE_FILL, SAMPLE_STROKE,
                             SAMPLE_OPACITY, SAMPLE_TEXT, "φ", "ω", sample_bary, omega_inset)

    # Larger center link box positioned so midpoint arrows clear ψ2/φ2 cleanly
    link_top = top + 11.2
    arrow_y = link_top + 9.1
    link_box = group("B_link_block", [
        rect("B_link_frame", 51.5, link_top, 77.0, 18.2, "#ffffff", "#8c8c8c", LINE, rx=0.8),
        text("B_link_title", 90.0, link_top + 4.4, "**Linked dual-simplex equation**", T7),
        text("B_link_equation", 90.0, link_top + 10.3, "Ω M X = Φ Ṽ Ψ^{T} = Σ_{k}", T8),
        text("B_link_gloss", 90.0, link_top + 15.4,
             f"Ω = ΦW{TILDE};  X = H{TILDE}Ψ^{{T}};  Σ_{{k}}: diag. top-k singular values",
             T58, colour=MUTED),
        arrow("B_link_feature", [(51.0, arrow_y), (44.6, arrow_y)]),
        arrow("B_link_sample", [(129.0, arrow_y), (134.8, arrow_y)]),
    ])

    items = [
        panel_letter("B", 2.0, y0 + 2.8),
        # Header box matches Panel A center box width (93.0 mm) with larger fonts
        rect("B_header_box", 43.5, y0 + 0.6, 93.0, 16.0, BOX_FILL, BOX_STROKE, LINE, rx=0.8),
        text("B_hdr_l1", 90.0, y0 + 4.9, "**One decomposition of Ṽ estimates both simplex planes**", T7),
        text("B_hdr_l2", 90.0, y0 + 9.8,
             "Z = D_{r}^{−1/2} Ṽ D_{c}^{−1/2} = S^{T} Σ R  (SVD of marginal-weighted matrix)", T62),
        text("B_hdr_l3", 90.0, y0 + 14.3,
             "Φ = S_{1..k,*} D_{r}^{−1/2};  Ψ = R_{1..k,*} D_{c}^{−1/2}  (projection matrices)",
             T62, colour="#333333"),
        # Vertical map arrows cleared of extended ψ3/φ3 axis tips (at x=19.2 and x=149.5)
        text("B_map_feature", 23.8, y0 + 8.0, "Map to plane", T55, "end"),
        text("B_map_feature_sub", 23.8, y0 + 10.8, "(axes ψ_{2}, ψ_{3})", T5, "end", colour=MUTED),
        arrow("B_map_feature_arrow", [(26.2, y0 + 1.8), (26.2, y0 + 15.6)]),
        text("B_map_sample", 157.8, y0 + 8.0, "Map to plane", T55, "start"),
        text("B_map_sample_sub", 157.8, y0 + 10.8, "(axes φ_{2}, φ_{3})", T5, "start", colour=MUTED),
        arrow("B_map_sample_arrow", [(155.4, y0 + 1.8), (155.4, y0 + 15.6)]),
        group("B_feature_projection", feature),
        group("B_sample_projection", sample),
        link_box,
    ]
    return layer("layer_panelB", "Panel B", items)


# ---------------------------------------------------------------- Panel C (seed-1000 verified CSV)
def read_projections():
    with (HERE / "panelC" / "coordinates.csv").open() as handle:
        rows = list(csv.DictReader(handle))
    return [(row["marginal"], row["simplex"], row["type"], row["id"],
             float(row["dim2"]), float(row["dim3"]))
            for row in rows]


def data_plot(prefix, x, y, rows, limit, tick, fill, opacity, axis):
    """Plot verified Panel C coordinates with monochrome neutral pure-case vertices (no tracked dot)."""
    size = 20.6

    def project(u, v):
        return (x + size * (0.5 + u / (2 * limit)), y + size * (0.5 - v / (2 * limit)))

    vert_rows = [(rid, u, v) for kind, rid, u, v in rows if kind == "vertex"]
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

    dot_elements = []
    pt_idx = 0
    for kind, rid, u, v in rows:
        if kind != "point":
            continue
        pt_idx += 1
        px, py = project(u, v)
        dot_elements.append(
            f'<circle id="{prefix}_point_{pt_idx}" cx="{px:.4f}" cy="{py:.4f}" r="0.12" '
            f'style="fill:{GREY};fill-opacity:0.58"/>'
        )
    items.append(group(f"{prefix}_dots", dot_elements))
    items.append(path(f"{prefix}_triangle_outline", triangle, "#262626", LINE,
                      extra=";stroke-dasharray:0.85,0.55"))
    return group(prefix, items)


def panel_c(y0, rows):
    items = [
        panel_letter("C", 2.0, y0 + 2.8),
        # Sinkhorn-Knopp hook restored and symmetrically centered at top of Panel C
        text("C_scaling_input", 34.4, y0 + 7.4, "V + feasible (**r**, **c**)", T65),
        arrow("C_scaling_arrow", [(52.0, y0 + 6.6), (94.0, y0 + 6.6)]),
        text("C_scaling_method", 73.0, y0 + 4.9, "Sinkhorn–Knopp algorithm", T55),
        text("C_scaling_find", 73.0, y0 + 9.9, "Find D_{a} and D_{b}", T52, colour="#333333"),
        text("C_scaling_output", 127.6, y0 + 7.4,
             "D_{a} V D_{b} = Ṽ with row sums **r** and column sums **c**", T65),
    ]
    headings = [
        ("Uniform", ["**Uniform marginals** (used in Fig. 1)", "equal totals: r_{i} = 1/m, c_{j} = 1/n"]),
        ("Expression", ["**Expression marginals** (grand-total scaling)", "observed totals: Ṽ = V/T (classical CA)"]),
        ("Random", ["**Random feasible marginals**", "positive random totals (**r**, **c**)"]),
    ]
    spaces = [
        ("feature", "Feature simplex", FEATURE_FILL, FEATURE_OPACITY, "ψ", 0.5),
        ("sample", "Sample simplex", SAMPLE_FILL, SAMPLE_OPACITY, "φ", 0.2),
    ]
    limits = {
        space: 1.15 * max(max(abs(u), abs(v)) for _, simplex, _, _, u, v in rows if simplex == space)
        for space, *_ in spaces
    }
    for i, (marginal, heading_lines) in enumerate(headings):
        x = 2.0 + i * 60.0
        prefix = f"C_{marginal.lower()}"
        items.append(box(f"{prefix}_heading", x, y0 + 13.0, 56.0, 6.4, heading_lines,
                         size=T52, bold=False, colours=["#1a1a1a", MUTED]))
        for j, (space, label, colour, opacity, axis, tick) in enumerate(spaces):
            plot_x = x + 5.3 + j * 28.5
            pts = [(kind, rid, u, v) for choice, sp, kind, rid, u, v in rows
                   if choice == marginal and sp == space]
            items += [
                text(f"{prefix}_{space}_title", plot_x + 10.3, y0 + 22.6, label, T52, bold=True),
                data_plot(f"{prefix}_{space}", plot_x, y0 + 24.3, pts, limits[space], tick,
                          colour, opacity, axis),
            ]
    # Concise shared bracket
    by = y0 + 51.8
    items += [
        path("C_shared_bracket", f"M 6,{by - 1.2:.3f} L 6,{by:.3f} L 174,{by:.3f} L 174,{by - 1.2:.3f}",
             "#595959", THIN),
        text("C_shared_note", 90.0, by + 3.2,
             "**Same link** (Ω M X = Σ_{k}) **holds for every positive scaling**",
             T52, colour="#1a1a1a"),
    ]
    return layer("layer_panelC", "Panel C", items)


# ---------------------------------------------------------------- Panel D (bigger matrices, compact Estimate box)
def panel_d(y0):
    top, h = y0 + 5.6, 10.0
    xs = [33.0, 62.0, 97.5, 128.5]
    widths = [24.5, 31.0, 26.5, 18.0]
    mid = top + h / 2
    cell = 1.55
    items = [
        panel_letter("D", 2.0, y0 + 2.8),
        text("D_heading", 7.2, y0 + 2.8, "**Generalized DualSimplex workflow**", T6, "start"),
        text("D_data_label", 3.2 + 2.5 * cell, top - 0.1, "V (data)", T55, bold=True),
        matrix("D_data_grid", s.log_colours(s.V), 3.2, top + 0.6, cell, THIN),
        text("D_plus", 13.8, middle(mid + 0.2, T65), "+", T65),
        text("D_marginal_label", 21.0, mid - 1.0, "Target totals", T55),
        text("D_marginal_symbols", 21.0, middle(mid + 1.0, T6), "(**r**, **c**)", T6),
        arrow("D_arrow_in", [(28.5, mid), (xs[0] - 0.3, mid)]),
    ]
    steps = [
        ("scale", ["**Scale to target**", "**totals** (**r**, **c**)"]),
        ("planes", ["**Weight by totals &**", "**estimate planes**"]),
        ("corners", ["**Fit linked corners**", "(Ω, X)"]),
        ("reverse", ["**Undo**", "**scaling**"]),
    ]
    items += [box(f"D_step_{name}", x, top, w, h, lines, size=T58, bold=False)
              for x, w, (name, lines) in zip(xs, widths, steps)]
    items += [arrow(f"D_arrow_{i}", [(xs[i - 1] + widths[i - 1] + 0.4, mid), (xs[i] - 0.3, mid)])
              for i in range(1, len(xs))]
    last_edge = xs[-1] + widths[-1]
    ex, ew, eh = last_edge + 5.5, 25.5, 13.6
    ey = mid - 6.3
    w_x, h_x = ex + 3.2, ex + 14.3
    w_top = ey + 3.4
    h_top = w_top + 1.5 * cell
    items += [
        arrow("D_arrow_out", [(last_edge + 0.4, mid), (ex - 0.3, mid)]),
        text("D_estimate_title", ex + ew / 2, ey - 1.0, "Estimate", T58, bold=True),
        rect("D_estimate_frame", ex, ey, ew, eh, "none", "#666666", LINE, extra=";stroke-dasharray:0.65,0.45"),
        text("D_estimate_W_label", w_x + 1.5 * cell, ey + 2.5, "Ŵ", T58, bold=False),
        text("D_estimate_H_label", h_x + 2.5 * cell, ey + 2.5, "Ĥ", T58, bold=False),
        matrix("D_estimate_W", s.rank_colours(s.W, s.W_COLOUR), w_x, w_top, cell, THIN),
        text("D_estimate_times", ex + 11.0, middle(w_top + 3.0 * cell, T7), "×", T7),
        matrix("D_estimate_H", s.rank_colours(s.H, s.H_COLOUR), h_x, h_top, cell, THIN),
    ]
    return layer("layer_panelD", "Panel D", items)


def document(rows):
    body = "\n".join([
        layer("layer_page", "Page", [rect("page_white", 0, 0, WIDTH, HEIGHT, "#ffffff")]),
        panel_a(0.0),
        panel_b(44.5),
        panel_c(103.5, rows),
        panel_d(162.5),
    ])
    return (f'<?xml version="1.0" encoding="UTF-8"?>\n'
            f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape" '
            f'id="figure2" width="{WIDTH:.0f}mm" height="{HEIGHT:.0f}mm" '
            f'viewBox="0 0 {WIDTH:.0f} {HEIGHT:.0f}" version="1.1">\n'
            f'<title id="figure2_title">Figure 2</title>\n{body}\n</svg>\n')


def main():
    if len(sys.argv) < 2:
        raise SystemExit(
            "Pass an explicit proof output path (e.g. /tmp/figure2-proof.svg); "
            "figure2.svg is the hand-edited Inkscape master."
        )
    output = Path(sys.argv[1])
    if output.resolve() == (HERE / "figure2.svg").resolve():
        raise SystemExit("Refusing to overwrite hand-edited master figure2.svg; write to a proof path instead.")
    rows = read_projections()
    artwork = document(rows)
    output.write_text(artwork, encoding="utf-8")
    print(f"Wrote {output} ({WIDTH:.0f} x {HEIGHT:.0f} mm)")
    print(f"Panel A/B schematic points: {len(feature_bary)} features, {len(sample_bary)} samples")
    print(f"Panel C coordinate rows: {len(rows)}")


if __name__ == "__main__":
    main()
