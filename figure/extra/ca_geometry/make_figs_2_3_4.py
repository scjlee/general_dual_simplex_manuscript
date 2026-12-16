#!/usr/bin/env python3
"""Generate Figures 2, 3, and 4 (schematic only) of the 5-slide CA geometry build.

Outputs under figure/extra/ca_geometry/:
    fig2_simplex.svg    (Step 2: row-normalized profiles V_ss on unit simplex)
    fig3_stretched.svg  (Step 3: stretched profiles V_ss D_c^{-1/2}, aligned normal = sqrt(c))
    fig4_weighted.svg   (Step 4: weighted stretched profiles, visible green area proportional to r_i)

WARNING: This script writes complete SVG files. Per AGENTS.md, once any SVG is
hand-edited in Inkscape it becomes the master — do NOT rerun this script over
hand-edited SVGs.

Uses the exact same 100 x 80 mm canvas, origin (26.0, 60.5), scale (25.5 mm), and
3D orthonormal orthographic camera as make_fig1_cone.py so Figures 0-4 pixel-lock
when placed at the same coordinates in LibreOffice.

Run from the repository root:
    python3 -B figure/extra/ca_geometry/make_figs_2_3_4.py
"""
import json
import math
import sys
from pathlib import Path
from xml.sax.saxutils import escape

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE))
import make_fig1_cone as f1  # noqa: E402

DATA = json.loads((HERE / "input_data.json").read_text())
PT = f1.PT
WIDTH = f1.WIDTH
HEIGHT = f1.HEIGHT
FONT_FAMILY = f1.FONT_FAMILY
AXIS_FONT_PT = f1.AXIS_FONT_PT
LABEL_FONT_PT = f1.LABEL_FONT_PT

COL_BG = f1.COL_BG
COL_INK = f1.COL_INK
COL_AXIS_DASH = f1.COL_AXIS_DASH
COL_PURPLE = f1.COL_PURPLE
COL_SIMPLEX_FILL = f1.COL_SIMPLEX_FILL
COL_GHOST = "#9ca3af"
COL_GREEN = f1.COL_GREEN
COL_GREEN_DARK = f1.COL_GREEN_DARK
COL_GREEN_BRIGHT = "#2b8a44"


def svg_diamond(id_, p, r_mm, fill, stroke="#ffffff", sw_pt=0.45):
    pts = [(p[0], p[1] - r_mm), (p[0] + r_mm, p[1]), (p[0], p[1] + r_mm), (p[0] - r_mm, p[1])]
    return f1.svg_polygon(id_, pts, fill=fill, fill_opacity=1.0, stroke=stroke, sw_pt=sw_pt)


def svg_split_diamond(id_, p, r_mm, fill_left, fill_right, stroke="#ffffff", sw_pt=0.45):
    """Two-tone diamond (left purple, right green) symbolizing merged normal = weighted center."""
    top = (p[0], p[1] - r_mm)
    right = (p[0] + r_mm, p[1])
    bottom = (p[0], p[1] + r_mm)
    left = (p[0] - r_mm, p[1])
    return f1.svg_group(id_, [
        f1.svg_polygon(f"{id_}_left", [top, bottom, left], fill=fill_left, fill_opacity=1.0, stroke="none", sw_pt=0.0),
        f1.svg_polygon(f"{id_}_right", [top, right, bottom], fill=fill_right, fill_opacity=1.0, stroke="none", sw_pt=0.0),
        f1.svg_polygon(f"{id_}_outline", [top, right, bottom, left], fill="none", fill_opacity=0.0, stroke=stroke, sw_pt=sw_pt),
    ])


def svg_rich_text(id_, x, y, lines, size_pt, fill=COL_INK, anchor="start", line_height=1.26):
    """Real Inkscape text supporting per-run fill, bold, italic, and subscript."""
    size_mm = size_pt * PT
    style = f"{FONT_FAMILY};font-size:{size_mm:.4f}px;line-height:{line_height};text-anchor:{anchor};fill:{fill}"
    tspans = []
    for idx, runs in enumerate(lines, 1):
        y_line = y + (idx - 1) * line_height * size_mm
        run_xml = []
        for r_idx, r in enumerate(runs, 1):
            st = []
            if r.get("bold"):
                st.append("font-weight:bold")
            if r.get("italic"):
                st.append("font-style:italic")
            if r.get("fill"):
                st.append(f"fill:{r['fill']}")
            if r.get("sub"):
                st.append(f"font-size:{size_mm * 0.72:.4f}px")
            st_attr = f' style="{";".join(st)}"' if st else ""
            dy_attr = f' dy="{size_mm * 0.24:.3f}"' if r.get("sub") else ""
            run_xml.append(f'<tspan id="{id_}_l{idx}_r{r_idx}"{dy_attr}{st_attr}>{escape(r["t"])}</tspan>')
            if r.get("sub") and r_idx < len(runs):
                run_xml.append(f'<tspan id="{id_}_l{idx}_r{r_idx}_rst" dy="{-size_mm * 0.24:.3f}">&#8203;</tspan>')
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


def trim_segment(p0, p1, trim_mm):
    dx, dy = p1[0] - p0[0], p1[1] - p0[1]
    d = math.hypot(dx, dy)
    return (p1[0] - dx / d * trim_mm, p1[1] - dy / d * trim_mm)


def leader_to_dot(id_prefix, label_text, dot_p, label_pos, anchor, loff, color, gap_mm=1.30):
    p_start = (label_pos[0] + loff[0], label_pos[1] + loff[1])
    p_end = trim_segment(p_start, dot_p, gap_mm)
    return [
        f1.svg_line(f"leader_{id_prefix}", p_start, p_end, color, 0.42, opacity=0.82),
        f1.svg_text(f"label_task_{id_prefix}", label_pos[0], label_pos[1], [[(label_text, True, False)]], size_pt=LABEL_FONT_PT, fill=color, anchor=anchor),
    ]


def common_defs(doc_id, include_green_arrow=False):
    green_marker = (
        f'  <marker id="arr_green" orient="auto" markerUnits="strokeWidth" markerWidth="7.5" markerHeight="7.5" viewBox="0 0 9 9" refX="8.0" refY="4.5" style="overflow:visible">\n'
        f'    <path id="arr_green_path" d="M 0,1.0 L 9,4.5 L 0,8.0 Z" style="fill:{COL_GREEN};stroke:none"/>\n'
        f'  </marker>\n'
    ) if include_green_arrow else ""
    return f"""<defs id="{doc_id}_defs">
  <marker id="arr_axis" orient="auto" markerUnits="strokeWidth" markerWidth="7.5" markerHeight="7.5" viewBox="0 0 9 9" refX="8.0" refY="4.5" style="overflow:visible">
    <path id="arr_axis_path" d="M 0,1.0 L 9,4.5 L 0,8.0 Z" style="fill:{COL_AXIS_DASH};stroke:none"/>
  </marker>
  <marker id="arr_purple" orient="auto" markerUnits="strokeWidth" markerWidth="7.5" markerHeight="7.5" viewBox="0 0 9 9" refX="8.0" refY="4.5" style="overflow:visible">
    <path id="arr_purple_path" d="M 0,1.0 L 9,4.5 L 0,8.0 Z" style="fill:{COL_PURPLE};stroke:none"/>
  </marker>
  <marker id="arr_purple_soft" orient="auto" markerUnits="strokeWidth" markerWidth="7.5" markerHeight="7.5" viewBox="0 0 9 9" refX="8.0" refY="4.5" style="overflow:visible">
    <path id="arr_purple_soft_path" d="M 0,1.0 L 9,4.5 L 0,8.0 Z" style="fill:{COL_PURPLE};fill-opacity:0.45;stroke:none"/>
  </marker>
{green_marker}</defs>"""


def wrap_svg(doc_id, title, layers, include_green_arrow=False):
    return f"""<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<svg id="{doc_id}" version="1.1" width="{WIDTH:.1f}mm" height="{HEIGHT:.1f}mm" viewBox="0 0 {WIDTH:.1f} {HEIGHT:.1f}"
   sodipodi:docname="{doc_id}.svg"
   xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape"
   xmlns:sodipodi="http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd"
   xmlns="http://www.w3.org/2000/svg" xmlns:svg="http://www.w3.org/2000/svg">
<title id="{doc_id}_title">{escape(title)}</title>
<sodipodi:namedview id="{doc_id}_namedview" inkscape:document-units="mm" pagecolor="#ffffff"
   inkscape:pageopacity="1" inkscape:current-layer="layer_labels"/>
{common_defs(doc_id, include_green_arrow=include_green_arrow)}
{chr(10).join(layers)}
</svg>
"""


def setup_geometry():
    s3 = DATA["sub3"]
    cam = f1.OrthoCamera(f1.ALPHA_DEG, f1.PHI_DEG, f1.ORIGIN, f1.UNIT_SCALE)
    c = s3["c"]
    inv_sqrt_c = [1.0 / math.sqrt(x) for x in c]

    h_ext_len, j_ext_len, w_ext_len = 2.15, 2.05, 1.95
    pts = {
        "O": cam.project((0.0, 0.0, 0.0)),
        "W1": cam.project((1.0, 0.0, 0.0)),
        "H1": cam.project((0.0, 1.0, 0.0)),
        "J1": cam.project((0.0, 0.0, 1.0)),
        "Ws": cam.project((inv_sqrt_c[0], 0.0, 0.0)),
        "Hs": cam.project((0.0, inv_sqrt_c[1], 0.0)),
        "Js": cam.project((0.0, 0.0, inv_sqrt_c[2])),
        "W_ext": cam.project((w_ext_len, 0.0, 0.0)),
        "H_ext": cam.project((0.0, h_ext_len, 0.0)),
        "J_ext": cam.project((0.0, 0.0, j_ext_len)),
    }
    pts["M"] = cam.project((1.0 / 3.0, 1.0 / 3.0, 1.0 / 3.0))
    pts["C"] = cam.project(tuple(c))
    pts["SqC"] = cam.project(tuple(math.sqrt(x) for x in c))
    return s3, cam, pts


def build_fig2(s3, cam, pts):
    tasks, vss = s3["tasks"], s3["Vss"]
    records = [{
        "name": name,
        "id": f1.clean_id(name),
        "p": cam.project(tuple(prof)),
        "depth": cam.depth(tuple(prof)),
    } for name, prof in zip(tasks, vss)]
    by_name = {r["name"]: r for r in records}

    layer_bg = f1.svg_layer("layer_background", "Background", [
        f1.svg_rect("bg_canvas", 0.0, 0.0, WIDTH, HEIGHT, COL_BG, "none", 0.0),
    ])
    layer_axes_back = f1.svg_layer("layer_axes_back", "Axes and rays (behind simplex)", [
        f1.svg_line("axis_Jointly_unit_back", pts["O"], pts["J1"], COL_PURPLE, 0.55, opacity=0.45, marker_end="arr_purple_soft"),
        f1.svg_line("ray_normal", pts["O"], trim_segment(pts["O"], pts["M"], 1.15), COL_PURPLE, 0.65, marker_end="arr_purple"),
        f1.svg_line("ray_center", pts["O"], trim_segment(pts["O"], pts["C"], 1.15), COL_GREEN, 0.65, marker_end="arr_green"),
    ])
    layer_simplex = f1.svg_layer("layer_simplex", "Unit simplex", [
        f1.svg_polygon("simplex_unit_fill", [pts["H1"], pts["J1"], pts["W1"]], fill=COL_SIMPLEX_FILL, fill_opacity=0.22, stroke="none", sw_pt=0.0),
        f1.svg_polygon("simplex_unit_border", [pts["H1"], pts["J1"], pts["W1"]], fill="none", fill_opacity=0.0, stroke=COL_PURPLE, sw_pt=0.55, dash="1.3,1.0"),
    ])
    layer_axes_front = f1.svg_layer("layer_axes_front", "Axes (front and extensions)", [
        f1.svg_line("axis_Husband_ext", pts["H1"], pts["H_ext"], COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        f1.svg_line("axis_Jointly_ext", pts["J1"], pts["J_ext"], COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        f1.svg_line("axis_Wife_ext", pts["W1"], pts["W_ext"], COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        f1.svg_line("axis_Husband_unit", pts["O"], pts["H1"], COL_PURPLE, 0.60, marker_end="arr_purple"),
        f1.svg_line("axis_Wife_unit", pts["O"], pts["W1"], COL_PURPLE, 0.60, marker_end="arr_purple"),
        f1.svg_circle("origin_dot", pts["O"], r_mm=0.52, fill=COL_INK, stroke="none", sw_pt=0.0),
    ])

    dot_elems = [
        f1.svg_circle(f"dot_{r['id']}", r["p"], r_mm=0.78, fill=COL_GREEN, stroke="#ffffff", sw_pt=0.50, external_halo=True)
        for r in sorted(records, key=lambda d: d["depth"])
    ]
    marker_elems = [
        svg_diamond("marker_normal_foot", pts["M"], r_mm=1.08, fill=COL_PURPLE, stroke="#ffffff", sw_pt=0.45),
        svg_diamond("marker_weighted_center", pts["C"], r_mm=1.08, fill=COL_GREEN_BRIGHT, stroke="#ffffff", sw_pt=0.45),
    ]
    layer_points = f1.svg_layer("layer_points", "Simplex points and surface markers", [
        f1.svg_group("group_simplex_dots", dot_elems),
        f1.svg_group("group_center_markers", marker_elems),
    ])

    # Pixel-locked axis names and unit-vertex labels (identical offsets to fig0/fig1)
    labels = [
        f1.svg_text("label_axis_Husband", pts["H_ext"][0] + 2.5, pts["H_ext"][1] + 2.2, [[("Husband", True, False)]], size_pt=AXIS_FONT_PT, fill=COL_INK, anchor="start"),
        f1.svg_text("label_axis_Jointly", pts["J_ext"][0] + 2.2, pts["J_ext"][1] + 0.9, [[("Jointly", True, False)]], size_pt=AXIS_FONT_PT, fill=COL_INK, anchor="start"),
        f1.svg_text("label_axis_Wife", pts["W_ext"][0] + 2.2, pts["W_ext"][1] + 1.2, [[("Wife", True, False)]], size_pt=AXIS_FONT_PT, fill=COL_INK, anchor="start"),
        f1.svg_text("label_origin", pts["O"][0] - 2.0, pts["O"][1] + 1.4, [[("(0, 0, 0)", True, False)]], size_pt=LABEL_FONT_PT, fill=COL_INK, anchor="end"),
        f1.svg_text("label_vertex_Husband", pts["H1"][0] - 2.2, pts["H1"][1] + 0.8, [[("(W:0, H:1, J:0)", True, False)]], size_pt=LABEL_FONT_PT, fill=COL_PURPLE, anchor="end"),
        f1.svg_text("label_vertex_Jointly", pts["J1"][0] + 0.6, pts["J1"][1] - 2.3, [[("(0, 0, 1)", True, False)]], size_pt=LABEL_FONT_PT, fill=COL_PURPLE, anchor="start"),
        f1.svg_text("label_vertex_Wife", pts["W1"][0] - 1.5, pts["W1"][1] + 3.6, [[("(1, 0, 0)", True, False)]], size_pt=LABEL_FONT_PT, fill=COL_PURPLE, anchor="middle"),
    ]

    # Normal & weighted-center callouts positioned so both leaders clear Insurance and Finances by >= 1.4 mm
    p_norm_lbl = (56.5, 31.0)
    p_cent_lbl = (52.0, 41.5)
    labels.append(f1.svg_group("group_ray_labels", [
        f1.svg_line("leader_normal_foot", (p_norm_lbl[0] - 1.0, p_norm_lbl[1] + 0.2),
                    trim_segment((p_norm_lbl[0] - 1.0, p_norm_lbl[1] + 0.2), pts["M"], 1.55), COL_PURPLE, 0.42, opacity=0.82),
        svg_rich_text("label_normal_foot", p_norm_lbl[0], p_norm_lbl[1], [
            [{"t": "plane normal", "bold": True, "fill": COL_PURPLE}],
            [{"t": "direction (1, 1, 1)", "bold": False, "fill": COL_PURPLE}],
        ], size_pt=LABEL_FONT_PT, fill=COL_PURPLE, anchor="start", line_height=1.22),
        f1.svg_line("leader_weighted_center", (p_cent_lbl[0] - 1.0, p_cent_lbl[1] - 0.3),
                    trim_segment((p_cent_lbl[0] - 1.0, p_cent_lbl[1] - 0.3), pts["C"], 1.55), COL_GREEN_DARK, 0.42, opacity=0.82),
        svg_rich_text("label_weighted_center", p_cent_lbl[0], p_cent_lbl[1], [
            [{"t": "weighted center (", "bold": True, "fill": COL_GREEN_DARK},
             {"t": "c", "bold": True, "italic": True, "fill": COL_GREEN_DARK},
             {"t": ")", "bold": True, "fill": COL_GREEN_DARK}],
        ], size_pt=LABEL_FONT_PT, fill=COL_GREEN_DARK, anchor="start"),
    ]))

    # Track Insurance from fig1, plus Repairs, Holidays (routed cleanly below-left of J1), and Laundry (right of (1,0,0), above Wife axis)
    task_lbls = []
    task_lbls += leader_to_dot("Repairs", "Repairs", by_name["Repairs"]["p"], (pts["H1"][0] - 5.2, pts["H1"][1] + 5.4), "end", (+1.1, -0.7), COL_GREEN_DARK)
    task_lbls += leader_to_dot("Insurance", "Insurance", by_name["Insurance"]["p"], (pts["H1"][0] + 12.0, pts["H1"][1] - 2.2), "start", (-0.8, +0.9), COL_GREEN_DARK)
    task_lbls += leader_to_dot("Holidays", "Holidays", by_name["Holidays"]["p"], (pts["J1"][0] + 1.0, pts["J1"][1] + 8.6), "start", (-1.0, -0.7), COL_GREEN_DARK)
    task_lbls += leader_to_dot("Laundry", "Laundry", by_name["Laundry"]["p"], (pts["W1"][0] + 10.5, pts["W1"][1] + 1.4), "start", (-1.0, -0.5), COL_GREEN_DARK)
    labels.append(f1.svg_group("group_task_labels", task_lbls))

    layer_labels = f1.svg_layer("layer_labels", "Labels and annotations", labels)
    svg = wrap_svg("fig2_simplex", "CA geometry schematic — Step 2: Row-normalized profiles on the unit simplex",
                   [layer_bg, layer_axes_back, layer_simplex, layer_axes_front, layer_points, layer_labels],
                   include_green_arrow=True)
    out = HERE / "fig2_simplex.svg"
    out.write_text(svg, encoding="utf-8")
    print(f"Wrote {out}")


def build_fig3_or_4(s3, cam, pts, weighted=False):
    doc_id = "fig4_weighted" if weighted else "fig3_stretched"
    title = (
        "CA geometry schematic — Step 4: Weighted stretched profiles (visible green area proportional to row mass)"
        if weighted else
        "CA geometry schematic — Step 3: Stretched profiles with aligned normal and weighted center"
    )
    tasks, r_mass, u_str = s3["tasks"], s3["r"], s3["U_str"]
    mean_r = 1.0 / len(tasks)
    # Match Fig 3 base radius (0.78 mm) for mean-mass task; external halo preserves exact 3.24x green area ratio
    records = [{
        "name": name,
        "id": f1.clean_id(name),
        "r": r_i,
        "p": cam.project(tuple(u)),
        "depth": cam.depth(tuple(u)),
        "rad": (0.78 * math.sqrt(r_i / mean_r)) if weighted else 0.78,
    } for name, r_i, u in zip(tasks, r_mass, u_str)]
    by_name = {r["name"]: r for r in records}

    if weighted:
        rads = [r["rad"] for r in records]
        print(f"Fig 4 visible green radii (mm, paint-order external halo): min={min(rads):.3f} ({min(records, key=lambda d: d['rad'])['name']}), "
              f"max={max(rads):.3f} ({max(records, key=lambda d: d['rad'])['name']}), "
              f"diam_ratio={max(rads)/min(rads):.3f}x, area_ratio={(max(rads)/min(rads))**2:.3f}x")

    ray_end = trim_segment(pts["O"], pts["SqC"], 1.25)
    # Stop green dash overlay just short of the purple arrowhead so the arrowhead stays crisp purple
    dash_end = trim_segment(pts["O"], pts["SqC"], 3.10)

    layer_bg = f1.svg_layer("layer_background", "Background", [
        f1.svg_rect("bg_canvas", 0.0, 0.0, WIDTH, HEIGHT, COL_BG, "none", 0.0),
    ])
    layer_axes_back = f1.svg_layer("layer_axes_back", "Axes and aligned ray (behind simplex)", [
        f1.svg_line("axis_Jointly_stretched_back", pts["O"], pts["Js"], COL_PURPLE, 0.55, opacity=0.45, marker_end="arr_purple_soft"),
        f1.svg_line("ray_aligned_purple", pts["O"], ray_end, COL_PURPLE, 0.72, marker_end="arr_purple"),
        f1.svg_line("ray_aligned_green_dash", pts["O"], dash_end, COL_GREEN_BRIGHT, 0.72, dash="1.1,1.1"),
    ])

    simplex_items = []
    if not weighted:
        simplex_items.append(
            f1.svg_polygon("simplex_unit_ghost", [pts["H1"], pts["J1"], pts["W1"]],
                           fill="none", fill_opacity=0.0, stroke=COL_GHOST, sw_pt=0.42, dash="1.0,1.0")
        )
    simplex_items += [
        f1.svg_polygon("simplex_stretched_fill", [pts["Hs"], pts["Js"], pts["Ws"]],
                       fill=COL_SIMPLEX_FILL, fill_opacity=0.22, stroke="none", sw_pt=0.0),
        f1.svg_polygon("simplex_stretched_border", [pts["Hs"], pts["Js"], pts["Ws"]],
                       fill="none", fill_opacity=0.0, stroke=COL_PURPLE, sw_pt=0.55, dash="1.3,1.0"),
    ]
    layer_simplex = f1.svg_layer("layer_simplex", "Stretched simplex", simplex_items)

    layer_axes_front = f1.svg_layer("layer_axes_front", "Axes (front and extensions)", [
        f1.svg_line("axis_Husband_ext", pts["Hs"], pts["H_ext"], COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        f1.svg_line("axis_Jointly_ext", pts["Js"], pts["J_ext"], COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        f1.svg_line("axis_Wife_ext", pts["Ws"], pts["W_ext"], COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        f1.svg_line("axis_Husband_stretched", pts["O"], pts["Hs"], COL_PURPLE, 0.60, marker_end="arr_purple"),
        f1.svg_line("axis_Wife_stretched", pts["O"], pts["Ws"], COL_PURPLE, 0.60, marker_end="arr_purple"),
        f1.svg_circle("origin_dot", pts["O"], r_mm=0.52, fill=COL_INK, stroke="none", sw_pt=0.0),
    ])

    dot_elems = [
        f1.svg_circle(f"dot_{r['id']}", r["p"], r_mm=r["rad"], fill=COL_GREEN, stroke="#ffffff", sw_pt=0.50, external_halo=True)
        for r in sorted(records, key=lambda d: d["depth"])
    ]
    marker_elems = [
        svg_split_diamond("marker_sqrt_c", pts["SqC"], r_mm=1.20, fill_left=COL_PURPLE, fill_right=COL_GREEN_BRIGHT, stroke="#ffffff", sw_pt=0.45),
    ]
    layer_points = f1.svg_layer("layer_points", "Stretched points and aligned center", [
        f1.svg_group("group_stretched_dots", dot_elems),
        f1.svg_group("group_center_markers", marker_elems),
    ])

    labels = [
        f1.svg_text("label_axis_Husband", pts["H_ext"][0] + 2.5, pts["H_ext"][1] + 2.2, [[("Husband", True, False)]], size_pt=AXIS_FONT_PT, fill=COL_INK, anchor="start"),
        f1.svg_text("label_axis_Jointly", pts["J_ext"][0] + 2.2, pts["J_ext"][1] + 0.9, [[("Jointly", True, False)]], size_pt=AXIS_FONT_PT, fill=COL_INK, anchor="start"),
        f1.svg_text("label_axis_Wife", pts["W_ext"][0] + 2.2, pts["W_ext"][1] + 1.2, [[("Wife", True, False)]], size_pt=AXIS_FONT_PT, fill=COL_INK, anchor="start"),
        f1.svg_text("label_origin", pts["O"][0] - 2.0, pts["O"][1] + 1.4, [[("(0, 0, 0)", True, False)]], size_pt=LABEL_FONT_PT, fill=COL_INK, anchor="end"),
        svg_rich_text("label_vertex_Husband", pts["Hs"][0] - 2.2, pts["Hs"][1] + 0.8, [[
            {"t": "(0, 1/\u221ac", "bold": True}, {"t": "H", "bold": True, "sub": True}, {"t": ", 0)", "bold": True},
        ]], size_pt=LABEL_FONT_PT, fill=COL_PURPLE, anchor="end"),
        svg_rich_text("label_vertex_Jointly", pts["Js"][0] - 0.5, pts["Js"][1] - 4.7, [[
            {"t": "(0, 0, 1/\u221ac", "bold": True}, {"t": "J", "bold": True, "sub": True}, {"t": ")", "bold": True},
        ]], size_pt=LABEL_FONT_PT, fill=COL_PURPLE, anchor="start"),
        svg_rich_text("label_vertex_Wife", pts["Ws"][0] - 2.2, pts["Ws"][1] + 4.0, [[
            {"t": "(1/\u221ac", "bold": True}, {"t": "W", "bold": True, "sub": True}, {"t": ", 0, 0)", "bold": True},
        ]], size_pt=LABEL_FONT_PT, fill=COL_PURPLE, anchor="middle"),
    ]

    p_lbl = (61.5, 29.0)
    labels.append(f1.svg_group("group_ray_labels", [
        f1.svg_line("leader_sqrt_c", (p_lbl[0] - 1.0, p_lbl[1] + 1.4),
                    trim_segment((p_lbl[0] - 1.0, p_lbl[1] + 1.4), pts["SqC"], 1.70), COL_PURPLE, 0.42, opacity=0.82),
        svg_rich_text("label_sqrt_c", p_lbl[0], p_lbl[1], [
            [{"t": "plane normal", "bold": True, "fill": COL_PURPLE}],
            [{"t": "= weighted center", "bold": True, "fill": COL_GREEN_DARK}],
            [{"t": "= \u221a", "bold": True, "fill": COL_INK}, {"t": "c", "bold": True, "italic": True, "fill": COL_INK}],
        ], size_pt=LABEL_FONT_PT, fill=COL_INK, anchor="start", line_height=1.24),
    ]))

    # Landmark labels (Holidays leader routed steeply from below-left of Js directly to Holidays dot)
    task_lbls = []
    task_lbls += leader_to_dot("Repairs", "Repairs", by_name["Repairs"]["p"], (pts["Hs"][0] - 4.8, pts["Hs"][1] + 5.6), "end", (+1.1, -0.6), COL_GREEN_DARK, gap_mm=by_name["Repairs"]["rad"] + 0.55)
    task_lbls += leader_to_dot("Holidays", "Holidays", by_name["Holidays"]["p"], (pts["Js"][0] - 2.2, pts["Js"][1] + 11.2), "start", (-0.8, -0.8), COL_GREEN_DARK, gap_mm=by_name["Holidays"]["rad"] + 0.55)
    task_lbls += leader_to_dot("Laundry", "Laundry", by_name["Laundry"]["p"], (pts["O"][0] + 1.0, pts["Ws"][1] + 5.6), "end", (+1.1, -0.7), COL_GREEN_DARK, gap_mm=by_name["Laundry"]["rad"] + 0.55)
    if weighted:
        task_lbls += leader_to_dot("Insurance", "Insurance", by_name["Insurance"]["p"], (pts["Hs"][0] + 20.5, pts["Hs"][1] + 9.2), "start", (-0.8, +0.6), COL_GREEN_DARK, gap_mm=by_name["Insurance"]["rad"] + 0.55)
        task_lbls += leader_to_dot("Official", "Official", by_name["Official"]["p"], (pts["O"][0] - 4.8, pts["O"][1] - 12.0), "end", (+1.0, +0.2), COL_GREEN_DARK, gap_mm=by_name["Official"]["rad"] + 0.55)
    labels.append(f1.svg_group("group_task_labels", task_lbls))

    layer_labels = f1.svg_layer("layer_labels", "Labels and annotations", labels)
    svg = wrap_svg(doc_id, title, [layer_bg, layer_axes_back, layer_simplex, layer_axes_front, layer_points, layer_labels],
                   include_green_arrow=False)
    out = HERE / f"{doc_id}.svg"
    out.write_text(svg, encoding="utf-8")
    print(f"Wrote {out}")


def main():
    s3, cam, pts = setup_geometry()
    build_fig2(s3, cam, pts)
    build_fig3_or_4(s3, cam, pts, weighted=False)
    build_fig3_or_4(s3, cam, pts, weighted=True)


if __name__ == "__main__":
    main()
