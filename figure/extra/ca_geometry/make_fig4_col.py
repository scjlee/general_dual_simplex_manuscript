#!/usr/bin/env python3
"""Generate the column-view counterpart of Figure 4 (points = performers) for housetasks.

Outputs under figure/extra/ca_geometry/:
    input_data_col.json   (3-task x 4-performer housetasks subtable: Laundry, Finances, Repairs)
    fig4_weighted_col.svg (editable Inkscape SVG, 100 x 80 mm locked to row-view fig4_weighted)

WARNING: This script writes complete SVG files. Per AGENTS.md, once any SVG is
hand-edited in Inkscape it becomes the master — do NOT rerun this script over
hand-edited SVGs.

Dual color swap relative to row-view fig4_weighted:
    Green  (#237338): task axes (Finances up, Repairs middle, Laundry lower-right), stretched task
                      simplex (1/sqrt(r_L), 1/sqrt(r_F), 1/sqrt(r_R)), and plane normal.
    Purple (#7b2d8e): performer dots (Wife, Alternating, Husband, Jointly; visible purple area
                      strictly proportional to column mass c_j) and weighted center.
    Merged green + purple dashed ray & split green/purple diamond: plane normal = weighted center = sqrt(r).

Run from the repository root:
    python3 -B figure/extra/ca_geometry/make_fig4_col.py
"""
import json
import math
import sys
from pathlib import Path
from xml.sax.saxutils import escape

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE))
import make_fig1_cone as f1  # noqa: E402
import make_figs_2_3_4 as f234  # noqa: E402

PT = f1.PT
WIDTH = f1.WIDTH
HEIGHT = f1.HEIGHT
AXIS_FONT_PT = f1.AXIS_FONT_PT
LABEL_FONT_PT = f1.LABEL_FONT_PT

COL_BG = f1.COL_BG
COL_INK = f1.COL_INK
COL_AXIS_DASH = f1.COL_AXIS_DASH
COL_GREEN = f1.COL_GREEN
COL_GREEN_DARK = f1.COL_GREEN_DARK
COL_GREEN_BRIGHT = f234.COL_GREEN_BRIGHT
COL_GREEN_FILL = "#ccebd4"
COL_PURPLE = f1.COL_PURPLE
COL_PURPLE_BRIGHT = "#9333aa"
COL_PURPLE_DARK = "#5c1f6b"


def build_col_data():
    """Exact 3-task x 4-performer housetasks subtable (Thiessen & Rohlinger 1988)."""
    tasks = ["Laundry", "Finances", "Repairs"]  # canonical (L, F, R) axis order
    performers = ["Wife", "Alternating", "Husband", "Jointly"]
    # Raw counts matching factoextra::housetasks (verified against out/archive/2026-12/slides_261216/geom_examples/data.json)
    raw = [
        [156, 14,   2,   4],  # Laundry  (sum = 176)
        [ 13, 13,  21,  66],  # Finances (sum = 113)
        [  0,  3, 160,   2],  # Repairs  (sum = 165)
    ]
    total = sum(sum(row) for row in raw)
    V_tilde = [[v / total for v in row] for row in raw]
    r_marg = [sum(row) for row in V_tilde]
    c_mass = [sum(V_tilde[i][j] for i in range(3)) for j in range(4)]
    inv_sqrt_r = [1.0 / math.sqrt(x) for x in r_marg]

    # Column-normalized profiles V_fs = V_tilde D_c^{-1} (columns sum to 1)
    # and stretched column profiles U_col = D_r^{-1/2} V_fs (stored per performer j as 3-vector)
    V_fs_cols = [[V_tilde[i][j] / c_mass[j] for i in range(3)] for j in range(4)]
    U_col_str = [[V_fs_cols[j][i] * inv_sqrt_r[i] for i in range(3)] for j in range(4)]

    # Algebraic checks
    sqrt_r = [math.sqrt(x) for x in r_marg]
    plane_errs = [abs(sum(sqrt_r[i] * U_col_str[j][i] for i in range(3)) - 1.0) for j in range(4)]
    wcenter = [sum(c_mass[j] * U_col_str[j][i] for j in range(4)) for i in range(3)]
    wcenter_err = max(abs(wcenter[i] - sqrt_r[i]) for i in range(3))
    print(f"Column-view housetasks subtable: 3 tasks ({tasks}) x 4 performers ({performers}), N = {total}")
    print(f"r (task axes L, F, R) = {[round(x, 4) for x in r_marg]}, 1/sqrt(r) = {[round(x, 4) for x in inv_sqrt_r]}")
    print(f"c (performer masses W, A, H, J) = {[round(x, 4) for x in c_mass]} (area ratio = {max(c_mass)/min(c_mass):.2f}x, diam = {math.sqrt(max(c_mass)/min(c_mass)):.2f}x)")
    print(f"Check max|sqrt(r)^T u_j - 1| = {max(plane_errs):.2e}, max|weighted center - sqrt(r)| = {wcenter_err:.2e}")

    data = {
        "description": "3-task x 4-performer housetasks subtable for column-view CA geometry (points = performers).",
        "source": "Thiessen & Rohlinger (1988) housetasks contingency table (factoextra::housetasks): Laundry, Finances, Repairs across Wife, Alternating, Husband, Jointly (N = 454).",
        "tasks": tasks,
        "performers": performers,
        "raw": raw,
        "total": total,
        "r": r_marg,
        "c": c_mass,
        "inv_sqrt_r": inv_sqrt_r,
        "V_fs_cols": V_fs_cols,
        "U_col_str": U_col_str,
    }
    (HERE / "input_data_col.json").write_text(json.dumps(data, indent=2) + "\n")
    return data


def col_defs(doc_id):
    return f"""<defs id="{doc_id}_defs">
  <marker id="arr_axis" orient="auto" markerUnits="strokeWidth" markerWidth="7.5" markerHeight="7.5" viewBox="0 0 9 9" refX="8.0" refY="4.5" style="overflow:visible">
    <path id="arr_axis_path" d="M 0,1.0 L 9,4.5 L 0,8.0 Z" style="fill:{COL_AXIS_DASH};stroke:none"/>
  </marker>
  <marker id="arr_green" orient="auto" markerUnits="strokeWidth" markerWidth="7.5" markerHeight="7.5" viewBox="0 0 9 9" refX="8.0" refY="4.5" style="overflow:visible">
    <path id="arr_green_path" d="M 0,1.0 L 9,4.5 L 0,8.0 Z" style="fill:{COL_GREEN};stroke:none"/>
  </marker>
  <marker id="arr_green_soft" orient="auto" markerUnits="strokeWidth" markerWidth="7.5" markerHeight="7.5" viewBox="0 0 9 9" refX="8.0" refY="4.5" style="overflow:visible">
    <path id="arr_green_soft_path" d="M 0,1.0 L 9,4.5 L 0,8.0 Z" style="fill:{COL_GREEN};fill-opacity:0.45;stroke:none"/>
  </marker>
</defs>"""


def build_fig4_col(data):
    doc_id = "fig4_weighted_col"
    title = "CA geometry schematic — Step 4 (column view): Weighted stretched performer profiles"

    cam = f1.OrthoCamera(f1.ALPHA_DEG, f1.PHI_DEG, f1.ORIGIN, f1.UNIT_SCALE)
    inv_sqrt_r = data["inv_sqrt_r"]
    sqrt_r = tuple(math.sqrt(x) for x in data["r"])

    # Axis tip lengths matched cleanly to row-view fig4 (Finances up 2.004x -> tip 2.18x)
    h_ext_len, j_ext_len, w_ext_len = 2.18, 2.05, 1.95
    pts = {
        "O": cam.project((0.0, 0.0, 0.0)),
        "Ls": cam.project((inv_sqrt_r[0], 0.0, 0.0)),  # Laundry (lower-right, least stretch 1.61x)
        "Fs": cam.project((0.0, inv_sqrt_r[1], 0.0)),  # Finances (vertical up, most stretch 2.00x)
        "Rs": cam.project((0.0, 0.0, inv_sqrt_r[2])),  # Repairs (middle-right, middle stretch 1.66x)
        "L_ext": cam.project((w_ext_len, 0.0, 0.0)),
        "F_ext": cam.project((0.0, h_ext_len, 0.0)),
        "R_ext": cam.project((0.0, 0.0, j_ext_len)),
        "SqR": cam.project(sqrt_r),
    }

    mean_c = 1.0 / len(data["performers"])
    base_rad = 1.05  # visible purple radius for mean-mass performer (c = 0.25)
    records = [{
        "name": name,
        "id": f1.clean_id(name),
        "c": c_j,
        "p": cam.project(tuple(u)),
        "depth": cam.depth(tuple(u)),
        "rad": base_rad * math.sqrt(c_j / mean_c),
    } for name, c_j, u in zip(data["performers"], data["c"], data["U_col_str"])]
    by_name = {r["name"]: r for r in records}

    for rec in records:
        print(f"  {rec['name']:11s} c={rec['c']:.4f} rad={rec['rad']:.3f} mm p=({rec['p'][0]:5.2f}, {rec['p'][1]:5.2f})")

    ray_end = f234.trim_segment(pts["O"], pts["SqR"], 1.30)
    dash_end = f234.trim_segment(pts["O"], pts["SqR"], 3.15)

    layer_bg = f1.svg_layer("layer_background", "Background", [
        f1.svg_rect("bg_canvas", 0.0, 0.0, WIDTH, HEIGHT, COL_BG, "none", 0.0),
    ])
    layer_axes_back = f1.svg_layer("layer_axes_back", "Task axes and aligned ray (behind simplex)", [
        f1.svg_line("axis_Repairs_stretched_back", pts["O"], pts["Rs"], COL_GREEN, 0.55, opacity=0.45, marker_end="arr_green_soft"),
        # Merged green (normal) + purple dashed (weighted center) ray ending cleanly at split diamond sqrt(r)
        f1.svg_line("ray_aligned_green", pts["O"], ray_end, COL_GREEN, 0.72, marker_end="arr_green"),
        f1.svg_line("ray_aligned_purple_dash", pts["O"], dash_end, COL_PURPLE_BRIGHT, 0.72, dash="1.1,1.1"),
    ])
    layer_simplex = f1.svg_layer("layer_simplex", "Stretched task simplex", [
        f1.svg_polygon("simplex_stretched_fill", [pts["Fs"], pts["Rs"], pts["Ls"]],
                       fill=COL_GREEN_FILL, fill_opacity=0.28, stroke="none", sw_pt=0.0),
        f1.svg_polygon("simplex_stretched_border", [pts["Fs"], pts["Rs"], pts["Ls"]],
                       fill="none", fill_opacity=0.0, stroke=COL_GREEN, sw_pt=0.55, dash="1.3,1.0"),
    ])
    layer_axes_front = f1.svg_layer("layer_axes_front", "Task axes (front and extensions)", [
        f1.svg_line("axis_Finances_ext", pts["Fs"], pts["F_ext"], COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        f1.svg_line("axis_Repairs_ext", pts["Rs"], pts["R_ext"], COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        f1.svg_line("axis_Laundry_ext", pts["Ls"], pts["L_ext"], COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        f1.svg_line("axis_Finances_stretched", pts["O"], pts["Fs"], COL_GREEN, 0.60, marker_end="arr_green"),
        f1.svg_line("axis_Laundry_stretched", pts["O"], pts["Ls"], COL_GREEN, 0.60, marker_end="arr_green"),
        f1.svg_circle("origin_dot", pts["O"], r_mm=0.52, fill=COL_INK, stroke="none", sw_pt=0.0),
    ])

    dot_elems = [
        f1.svg_circle(f"dot_{r['id']}", r["p"], r_mm=r["rad"], fill=COL_PURPLE, stroke="#ffffff", sw_pt=0.55, external_halo=True)
        for r in sorted(records, key=lambda d: d["depth"])
    ]
    marker_elems = [
        f234.svg_split_diamond("marker_sqrt_r", pts["SqR"], r_mm=1.22, fill_left=COL_GREEN, fill_right=COL_PURPLE_BRIGHT, stroke="#ffffff", sw_pt=0.45),
    ]
    layer_points = f1.svg_layer("layer_points", "Weighted performer dots and aligned center", [
        f1.svg_group("group_performer_dots", dot_elems),
        f1.svg_group("group_center_markers", marker_elems),
    ])

    labels = [
        f1.svg_text("label_axis_Finances", pts["F_ext"][0] + 2.5, pts["F_ext"][1] + 2.2, [[("Finances", True, False)]], size_pt=AXIS_FONT_PT, fill=COL_INK, anchor="start"),
        f1.svg_text("label_axis_Repairs", pts["R_ext"][0] + 2.2, pts["R_ext"][1] + 0.9, [[("Repairs", True, False)]], size_pt=AXIS_FONT_PT, fill=COL_INK, anchor="start"),
        f1.svg_text("label_axis_Laundry", pts["L_ext"][0] + 2.2, pts["L_ext"][1] + 1.2, [[("Laundry", True, False)]], size_pt=AXIS_FONT_PT, fill=COL_INK, anchor="start"),
        f1.svg_text("label_origin", pts["O"][0] - 2.0, pts["O"][1] + 1.4, [[("(0, 0, 0)", True, False)]], size_pt=LABEL_FONT_PT, fill=COL_INK, anchor="end"),
        f234.svg_rich_text("label_vertex_Finances", pts["Fs"][0] - 2.2, pts["Fs"][1] + 0.8, [[
            {"t": "(0, 1/\u221ar", "bold": True}, {"t": "F", "bold": True, "sub": True}, {"t": ", 0)", "bold": True},
        ]], size_pt=LABEL_FONT_PT, fill=COL_GREEN_DARK, anchor="end"),
        f234.svg_rich_text("label_vertex_Repairs", pts["Rs"][0] - 0.5, pts["Rs"][1] - 4.7, [[
            {"t": "(0, 0, 1/\u221ar", "bold": True}, {"t": "R", "bold": True, "sub": True}, {"t": ")", "bold": True},
        ]], size_pt=LABEL_FONT_PT, fill=COL_GREEN_DARK, anchor="start"),
        f234.svg_rich_text("label_vertex_Laundry", pts["Ls"][0] - 2.2, pts["Ls"][1] + 4.0, [[
            {"t": "(1/\u221ar", "bold": True}, {"t": "L", "bold": True, "sub": True}, {"t": ", 0, 0)", "bold": True},
        ]], size_pt=LABEL_FONT_PT, fill=COL_GREEN_DARK, anchor="middle"),
    ]

    # Aligned normal = weighted center = sqrt(r) callout
    p_lbl = (60.5, 28.5)
    labels.append(f1.svg_group("group_ray_labels", [
        f1.svg_line("leader_sqrt_r", (p_lbl[0] - 1.0, p_lbl[1] + 1.4),
                    f234.trim_segment((p_lbl[0] - 1.0, p_lbl[1] + 1.4), pts["SqR"], 1.75), COL_GREEN_DARK, 0.42, opacity=0.82),
        f234.svg_rich_text("label_sqrt_r", p_lbl[0], p_lbl[1], [
            [{"t": "plane normal", "bold": True, "fill": COL_GREEN_DARK}],
            [{"t": "= center of mass", "bold": True, "fill": COL_PURPLE}],
            [{"t": "= \u221a", "bold": True, "fill": COL_INK}, {"t": "r", "bold": True, "italic": True, "fill": COL_INK}],
        ], size_pt=LABEL_FONT_PT, fill=COL_INK, anchor="start", line_height=1.24),
    ]))

    # All 4 performer dot labels in purple
    perf_lbls = []
    perf_lbls += f234.leader_to_dot("Jointly", "Jointly", by_name["Jointly"]["p"], (pts["Fs"][0] - 4.8, by_name["Jointly"]["p"][1] + 4.5), "end", (+1.1, -0.6), COL_PURPLE_DARK, gap_mm=by_name["Jointly"]["rad"] + 0.6)
    perf_lbls += f234.leader_to_dot("Alternating", "Alternating", by_name["Alternating"]["p"], (pts["O"][0] - 4.8, by_name["Alternating"]["p"][1] - 1.5), "end", (+1.1, +0.2), COL_PURPLE_DARK, gap_mm=by_name["Alternating"]["rad"] + 0.6)
    perf_lbls += f234.leader_to_dot("Husband", "Husband", by_name["Husband"]["p"], (pts["Rs"][0] + 1.5, pts["Rs"][1] + 10.5), "start", (-0.9, -0.7), COL_PURPLE_DARK, gap_mm=by_name["Husband"]["rad"] + 0.6)
    perf_lbls += f234.leader_to_dot("Wife", "Wife", by_name["Wife"]["p"], (pts["O"][0] + 0.8, pts["Ls"][1] + 5.6), "end", (+1.1, -0.7), COL_PURPLE_DARK, gap_mm=by_name["Wife"]["rad"] + 0.6)
    labels.append(f1.svg_group("group_performer_labels", perf_lbls))

    layer_labels = f1.svg_layer("layer_labels", "Labels and annotations", labels)

    svg = f"""<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<svg id="{doc_id}" version="1.1" width="{WIDTH:.1f}mm" height="{HEIGHT:.1f}mm" viewBox="0 0 {WIDTH:.1f} {HEIGHT:.1f}"
   sodipodi:docname="{doc_id}.svg"
   xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape"
   xmlns:sodipodi="http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd"
   xmlns="http://www.w3.org/2000/svg" xmlns:svg="http://www.w3.org/2000/svg">
<title id="{doc_id}_title">{escape(title)}</title>
<sodipodi:namedview id="{doc_id}_namedview" inkscape:document-units="mm" pagecolor="#ffffff"
   inkscape:pageopacity="1" inkscape:current-layer="layer_labels"/>
{col_defs(doc_id)}
{layer_bg}
{layer_axes_back}
{layer_simplex}
{layer_axes_front}
{layer_points}
{layer_labels}
</svg>
"""
    out = HERE / f"{doc_id}.svg"
    out.write_text(svg, encoding="utf-8")
    print(f"Wrote {out}")


if __name__ == "__main__":
    build_fig4_col(build_col_data())
