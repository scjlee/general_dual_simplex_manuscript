#!/usr/bin/env python3
"""Generate Figures 0 and 1 (schematic only) of the 5-slide CA geometry build.

Outputs under figure/extra/ca_geometry/:
    fig0_cone.svg  (Step 0 starter: 13 tasks in cone, no projection rays)
    fig1_cone.svg  (Step 1 transition: adds 2 green dashed projection rays)

WARNING: This script writes complete SVG files. Per AGENTS.md, once any SVG is
hand-edited in Inkscape it becomes the master — do NOT rerun this script over
hand-edited SVGs.

Slide titles, right-side callout text, and footnotes live separately in
figure/extra/ca_geometry/slide_text.md for editing in LibreOffice.

Shared 3D orthonormal orthographic camera across Figures 0-4 (100 x 80 mm):
    Husband (up, smallest marginal c_H = 0.256 -> stretches 1.98x on Figs. 3-4),
    Jointly (middle-right, c_J = 0.342 -> stretches 1.71x),
    Wife (lower-right, front, largest marginal c_W = 0.403 -> stretches 1.58x).
Canonical (W, H, J) coordinate triple ordering throughout.

Run from the repository root:
    python3 -B figure/extra/ca_geometry/make_fig1_cone.py
"""
import json
import math
from pathlib import Path
from xml.sax.saxutils import escape

HERE = Path(__file__).parent
DATA = json.loads((HERE / "input_data.json").read_text())

PT = 25.4 / 72.0  # 1 typographic point in mm (user units)
WIDTH = 100.0
HEIGHT = 80.0

FONT_FAMILY = "font-family:'Liberation Sans',Arial,sans-serif"
AXIS_FONT_PT = 7.8
LABEL_FONT_PT = 6.2

# Colour palette: purple = simplex/normal, green = data/weighted-center
COL_BG = "#ffffff"
COL_INK = "#1f2937"
COL_AXIS_DASH = "#7c8594"
COL_PURPLE = "#7b2d8e"
COL_SIMPLEX_FILL = "#e8c4f2"
COL_GREEN = "#237338"
COL_GREEN_DARK = "#1a592b"
COL_RAY = "#3f8f54"

# Shared 3D orthonormal camera geometry locked across Figures 0-4
ALPHA_DEG = 60.0
PHI_DEG = 18.0
ORIGIN = (26.0, 60.5)   # mm on 100 x 80 schematic canvas
UNIT_SCALE = 25.5       # mm per 1.0 unit in 3D (fits 1.98x stretched Husband cleanly)
CONE_RADIAL_MULT = 6.8  # uniform scale on Vtilde so 6.8*r_i in [0.23, 0.74] < 1


class OrthoCamera:
    """Exact orthonormal 3D-to-2D parallel projection with H vertical up."""

    def __init__(self, alpha_deg, phi_deg, origin_mm, scale_mm):
        a = math.radians(alpha_deg)
        p = math.radians(phi_deg)
        self.right = (math.cos(a), 0.0, math.sin(a))
        self.up = (-math.sin(p) * math.sin(a), math.cos(p), math.sin(p) * math.cos(a))
        self.view = (math.cos(p) * math.sin(a), math.sin(p), -math.cos(p) * math.cos(a))
        self.ox, self.oy = origin_mm
        self.scale = scale_mm

    def project(self, pt):
        sx = sum(a * b for a, b in zip(pt, self.right))
        sy = sum(a * b for a, b in zip(pt, self.up))
        return (self.ox + sx * self.scale, self.oy - sy * self.scale)

    def depth(self, pt):
        """Larger value = closer to viewer."""
        return sum(a * b for a, b in zip(pt, self.view))


def fmt_pt(pt):
    return f"{pt[0]:.3f},{pt[1]:.3f}"


def svg_line(id_, p0, p1, stroke, sw_pt, dash=None, opacity=1.0, marker_end=None):
    style = [
        "fill:none",
        f"stroke:{stroke}",
        f"stroke-width:{sw_pt * PT:.4f}",
        "stroke-linecap:round",
    ]
    if dash:
        style.append(f"stroke-dasharray:{dash}")
    if opacity < 1.0:
        style.append(f"stroke-opacity:{opacity:.3f}")
    if marker_end:
        style.append(f"marker-end:url(#{marker_end})")
    return (
        f'<path id="{id_}" d="M {p0[0]:.3f},{p0[1]:.3f} L {p1[0]:.3f},{p1[1]:.3f}" '
        f'style="{";".join(style)}"/>'
    )


def svg_polygon(id_, pts, fill, fill_opacity, stroke, sw_pt, dash=None):
    style = [
        f"fill:{fill}",
        f"fill-opacity:{fill_opacity:.3f}",
        f"stroke:{stroke}",
        f"stroke-width:{sw_pt * PT:.4f}",
        "stroke-linejoin:round",
    ]
    if dash:
        style.append(f"stroke-dasharray:{dash}")
    pstr = " ".join(fmt_pt(p) for p in pts)
    return f'<polygon id="{id_}" points="{pstr}" style="{";".join(style)}"/>'


def svg_circle(id_, p, r_mm, fill, stroke, sw_pt, fill_opacity=1.0, stroke_opacity=1.0, external_halo=False):
    style = [
        f"fill:{fill}",
        f"fill-opacity:{fill_opacity:.3f}",
        f"stroke:{stroke}",
        f"stroke-width:{sw_pt * PT:.4f}",
        f"stroke-opacity:{stroke_opacity:.3f}",
    ]
    if external_halo:
        # Draw stroke behind fill so visible fill area matches pi * r_mm^2 exactly
        style.append("paint-order:stroke fill")
    return f'<circle id="{id_}" cx="{p[0]:.3f}" cy="{p[1]:.3f}" r="{r_mm:.3f}" style="{";".join(style)}"/>'


def svg_rect(id_, x, y, w, h, fill, stroke, sw_pt, rx=0.0):
    rx_attr = f' rx="{rx:.3f}"' if rx else ""
    style = f"fill:{fill};stroke:{stroke};stroke-width:{sw_pt * PT:.4f}"
    return f'<rect id="{id_}" x="{x:.3f}" y="{y:.3f}" width="{w:.3f}" height="{h:.3f}"{rx_attr} style="{style}"/>'


def svg_text(id_, x, y, lines, size_pt, fill=COL_INK, anchor="start", line_height=1.28):
    """Real Inkscape text with explicit x/y on <text> and sodipodi:role='line' tspans."""
    size_mm = size_pt * PT
    style = f"{FONT_FAMILY};font-size:{size_mm:.4f}px;line-height:{line_height};text-anchor:{anchor};fill:{fill}"
    tspans = []
    for idx, runs in enumerate(lines, 1):
        y_line = y + (idx - 1) * line_height * size_mm
        run_xml = []
        for r_idx, (content, bold, italic) in enumerate(runs, 1):
            r_style = []
            if bold:
                r_style.append("font-weight:bold")
            if italic:
                r_style.append("font-style:italic")
            st_attr = f' style="{";".join(r_style)}"' if r_style else ""
            run_xml.append(f'<tspan id="{id_}_l{idx}_r{r_idx}"{st_attr}>{escape(content)}</tspan>')
        tspans.append(
            f'<tspan id="{id_}_l{idx}" sodipodi:role="line" x="{x:.3f}" y="{y_line:.3f}">'
            + "".join(run_xml)
            + "</tspan>"
        )
    return (
        f'<text id="{id_}" x="{x:.3f}" y="{y:.3f}" xml:space="preserve" style="{style}">'
        + "".join(tspans)
        + "</text>"
    )


def svg_layer(id_, label, items):
    return f'<g id="{id_}" inkscape:groupmode="layer" inkscape:label="{label}">\n' + "\n".join(items) + "\n</g>"


def svg_group(id_, items):
    return f'<g id="{id_}">\n' + "\n".join(items) + "\n</g>"


def clean_id(name):
    return name.replace(" ", "_").replace("-", "_")


def build_svg(show_rays=True, doc_id="fig1_cone"):
    s3 = DATA["sub3"]
    tasks = s3["tasks"]
    r_mass = s3["r"]
    vss = s3["Vss"]

    cam = OrthoCamera(ALPHA_DEG, PHI_DEG, ORIGIN, UNIT_SCALE)

    o3 = (0.0, 0.0, 0.0)
    w1, h1, j1 = (1.0, 0.0, 0.0), (0.0, 1.0, 0.0), (0.0, 0.0, 1.0)
    h_ext_len, j_ext_len, w_ext_len = 2.15, 2.05, 1.95

    pO = cam.project(o3)
    pW1 = cam.project(w1)
    pH1 = cam.project(h1)
    pJ1 = cam.project(j1)
    pW_ext = cam.project((w_ext_len, 0.0, 0.0))
    pH_ext = cam.project((0.0, h_ext_len, 0.0))
    pJ_ext = cam.project((0.0, 0.0, j_ext_len))

    task_records = []
    for name, r_i, prof in zip(tasks, r_mass, vss):
        t_rad = CONE_RADIAL_MULT * r_i
        pt_cone_3d = tuple(t_rad * x for x in prof)
        pt_simp_3d = tuple(prof)
        task_records.append({
            "name": name,
            "id": clean_id(name),
            "r": r_i,
            "t_rad": t_rad,
            "p_cone": cam.project(pt_cone_3d),
            "p_simp": cam.project(pt_simp_3d),
            "depth": cam.depth(pt_cone_3d),
        })
    by_name = {rec["name"]: rec for rec in task_records}

    # --- Layer 1: Background ---
    layer_bg = svg_layer("layer_background", "Background", [
        svg_rect("bg_canvas", 0.0, 0.0, WIDTH, HEIGHT, COL_BG, "none", 0.0),
    ])

    # --- Layer 2: Axes (drawn below cone dots so Husband/Wife strokes never slice Repairs/Laundry) ---
    layer_axes_back = svg_layer("layer_axes_back", "Axes (behind simplex)", [
        svg_line("axis_Jointly_unit_back", pO, pJ1, COL_PURPLE, 0.55, opacity=0.45, marker_end="arr_purple_soft"),
    ])
    layer_axes_front = svg_layer("layer_axes_front", "Axes (front and extensions)", [
        svg_line("axis_Husband_ext", pH1, pH_ext, COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        svg_line("axis_Jointly_ext", pJ1, pJ_ext, COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        svg_line("axis_Wife_ext", pW1, pW_ext, COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        svg_line("axis_Husband_unit", pO, pH1, COL_PURPLE, 0.60, marker_end="arr_purple"),
        svg_line("axis_Wife_unit", pO, pW1, COL_PURPLE, 0.60, marker_end="arr_purple"),
        svg_circle("origin_dot", pO, r_mm=0.52, fill=COL_INK, stroke="none", sw_pt=0.0),
    ])

    # --- Layer 3: Cone interior (optional 2 projection rays + 13 task dots cleanly above axis strokes) ---
    guide_tasks = ["Insurance", "Tidying"]
    cone_children = []
    if show_rays:
        ray_elems = []
        for gname in guide_tasks:
            rec = by_name[gname]
            ray_elems.append(
                svg_line(
                    f"ray_{rec['id']}",
                    pO,
                    rec["p_simp"],
                    COL_RAY,
                    0.52,
                    dash="1.2,0.85",
                    opacity=0.92,
                    marker_end="arr_ray_green",
                )
            )
        cone_children.append(svg_group("group_guide_rays", ray_elems))
    dot_elems = []
    for rec in sorted(task_records, key=lambda d: d["depth"]):
        dot_elems.append(
            svg_circle(
                f"dot_{rec['id']}",
                rec["p_cone"],
                r_mm=0.78,
                fill=COL_GREEN,
                stroke="#ffffff",
                sw_pt=0.50,
                external_halo=True,
            )
        )
    cone_children.append(svg_group("group_cone_dots", dot_elems))
    layer_cone = svg_layer("layer_cone_points", "Cone points and guide rays" if show_rays else "Cone points", cone_children)

    # --- Layer 4: Reference unit simplex triangle (on top of cone interior) ---
    layer_simplex = svg_layer("layer_simplex_reference", "Reference unit simplex", [
        svg_polygon("simplex_unit_fill", [pH1, pJ1, pW1], fill=COL_SIMPLEX_FILL, fill_opacity=0.18, stroke="none", sw_pt=0.0),
        svg_polygon("simplex_unit_border", [pH1, pJ1, pW1], fill="none", fill_opacity=0.0, stroke=COL_PURPLE, sw_pt=0.55, dash="1.3,1.0"),
    ])

    # --- Layer 5: Schematic labels only ---
    labels = [
        svg_text("label_axis_Husband", pH_ext[0] + 2.5, pH_ext[1] + 2.2, [[("Husband", True, False)]], size_pt=AXIS_FONT_PT, fill=COL_INK, anchor="start"),
        svg_text("label_axis_Jointly", pJ_ext[0] + 2.2, pJ_ext[1] + 0.9, [[("Jointly", True, False)]], size_pt=AXIS_FONT_PT, fill=COL_INK, anchor="start"),
        svg_text("label_axis_Wife", pW_ext[0] + 2.2, pW_ext[1] + 1.2, [[("Wife", True, False)]], size_pt=AXIS_FONT_PT, fill=COL_INK, anchor="start"),
        svg_text("label_origin", pO[0] - 2.0, pO[1] + 1.4, [[("(0, 0, 0)", True, False)]], size_pt=LABEL_FONT_PT, fill=COL_INK, anchor="end"),
        svg_text("label_vertex_Husband", pH1[0] - 2.2, pH1[1] + 0.8, [[("(W:0, H:1, J:0)", True, False)]], size_pt=LABEL_FONT_PT, fill=COL_PURPLE, anchor="end"),
        svg_text("label_vertex_Jointly", pJ1[0] + 0.6, pJ1[1] - 2.3, [[("(0, 0, 1)", True, False)]], size_pt=LABEL_FONT_PT, fill=COL_PURPLE, anchor="start"),
        svg_text("label_vertex_Wife", pW1[0] - 1.5, pW1[1] + 3.6, [[("(1, 0, 0)", True, False)]], size_pt=LABEL_FONT_PT, fill=COL_PURPLE, anchor="middle"),
    ]

    callout_specs = [
        ("Repairs",   (pH1[0] - 5.2, by_name["Repairs"]["p_cone"][1] - 1.4), "end",   (+1.2, -0.5)),
        ("Insurance", (pH1[0] + 12.0, pH1[1] - 2.2),                         "start", (-0.8, +0.9)),
        ("Holidays",  (pJ1[0] + 5.8, pJ1[1] + 4.3),                          "start", (-1.0, -0.6)),
        ("Tidying",   (pW1[0] + 13.0, pW1[1] + 1.0),                         "start", (-1.0, -0.6)),
        ("Laundry",   (pO[0] + 1.2, pW1[1] + 6.5),                           "end",   (+1.1, -0.8)),
    ]
    task_label_items = []
    for tname, lpos, anchor, loff in callout_specs:
        rec = by_name[tname]
        dot_p = rec["p_cone"]
        p_start = (lpos[0] + loff[0], lpos[1] + loff[1])
        dx, dy = dot_p[0] - p_start[0], dot_p[1] - p_start[1]
        dist = math.hypot(dx, dy)
        gap = 1.30
        p_end = (dot_p[0] - dx / dist * gap, dot_p[1] - dy / dist * gap)
        task_label_items.append(svg_line(f"leader_{rec['id']}", p_start, p_end, COL_GREEN_DARK, 0.42, opacity=0.82))
        task_label_items.append(svg_text(f"label_task_{rec['id']}", lpos[0], lpos[1], [[(tname, True, False)]], size_pt=LABEL_FONT_PT, fill=COL_GREEN_DARK, anchor=anchor))
    labels.append(svg_group("group_task_labels", task_label_items))

    layer_labels = svg_layer("layer_labels", "Labels and annotations", labels)

    ray_marker = (
        f'  <marker id="arr_ray_green" orient="auto" markerUnits="strokeWidth" markerWidth="6.5" markerHeight="6.5" viewBox="0 0 9 9" refX="8.2" refY="4.5" style="overflow:visible">\n'
        f'    <path id="arr_ray_green_path" d="M 0,1.2 L 9,4.5 L 0,7.8 Z" style="fill:{COL_RAY};stroke:none"/>\n'
        f'  </marker>\n'
    ) if show_rays else ""
    defs = f"""<defs id="{doc_id}_defs">
  <marker id="arr_axis" orient="auto" markerUnits="strokeWidth" markerWidth="7.5" markerHeight="7.5" viewBox="0 0 9 9" refX="8.0" refY="4.5" style="overflow:visible">
    <path id="arr_axis_path" d="M 0,1.0 L 9,4.5 L 0,8.0 Z" style="fill:{COL_AXIS_DASH};stroke:none"/>
  </marker>
  <marker id="arr_purple" orient="auto" markerUnits="strokeWidth" markerWidth="7.5" markerHeight="7.5" viewBox="0 0 9 9" refX="8.0" refY="4.5" style="overflow:visible">
    <path id="arr_purple_path" d="M 0,1.0 L 9,4.5 L 0,8.0 Z" style="fill:{COL_PURPLE};stroke:none"/>
  </marker>
  <marker id="arr_purple_soft" orient="auto" markerUnits="strokeWidth" markerWidth="7.5" markerHeight="7.5" viewBox="0 0 9 9" refX="8.0" refY="4.5" style="overflow:visible">
    <path id="arr_purple_soft_path" d="M 0,1.0 L 9,4.5 L 0,8.0 Z" style="fill:{COL_PURPLE};fill-opacity:0.45;stroke:none"/>
  </marker>
{ray_marker}</defs>"""

    doc_title = (
        "CA geometry schematic — Step 1 (transition): Joint probability matrix with projection rays"
        if show_rays else
        "CA geometry schematic — Step 0 (starter): Joint probability matrix inside a cone"
    )
    svg = f"""<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<svg id="{doc_id}" version="1.1" width="{WIDTH:.1f}mm" height="{HEIGHT:.1f}mm" viewBox="0 0 {WIDTH:.1f} {HEIGHT:.1f}"
   sodipodi:docname="{doc_id}.svg"
   xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape"
   xmlns:sodipodi="http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd"
   xmlns="http://www.w3.org/2000/svg" xmlns:svg="http://www.w3.org/2000/svg">
<title id="{doc_id}_title">{doc_title}</title>
<sodipodi:namedview id="{doc_id}_namedview" inkscape:document-units="mm" pagecolor="#ffffff"
   inkscape:pageopacity="1" inkscape:current-layer="layer_labels"/>
{defs}
{layer_bg}
{layer_axes_back}
{layer_axes_front}
{layer_cone}
{layer_simplex}
{layer_labels}
</svg>
"""
    out_svg = HERE / f"{doc_id}.svg"
    out_svg.write_text(svg, encoding="utf-8")
    print(f"Wrote {out_svg}")


if __name__ == "__main__":
    build_svg(show_rays=False, doc_id="fig0_cone")
    build_svg(show_rays=True, doc_id="fig1_cone")
