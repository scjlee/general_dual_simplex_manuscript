#!/usr/bin/env python3
"""Generate Figures 0-4 (schematic only) of the k=3 simulated RNA-seq gene view.

Outputs under figure/extra/rnaseq_gene_view/:
    input_data.json     (exact synthetic noiseless rank-3 model Vtilde = Wtilde M Htilde)
    fig0_cone.svg       (Step 0 starter: 33 genes inside hidden k=3 cone, no projection rays)
    fig1_cone.svg       (Step 1 transition: adds 2 green dashed projection rays)
    fig2_simplex.svg    (Step 2: row-normalized gene profiles V_ss inside hidden triangle)
    fig3_stretched.svg  (Step 3: stretched profiles V_ss D_c^{-1/2}, aligned normal = sqrt(c))
    fig4_weighted.svg   (Step 4: weighted stretched profiles, visible green area proportional to r_i)

WARNING: This script writes complete SVG files. Per AGENTS.md, once any SVG is
hand-edited in Inkscape it becomes the master — do NOT rerun this script over
hand-edited SVGs.

Uses the exact same 100 x 80 mm canvas, origin (26.0, 60.5), scale (25.5 mm), and
3D orthonormal orthographic camera as figure/extra/ca_geometry/ so all frames pixel-lock
in LibreOffice.

3-color palette (minimalist, no purple):
    Black (#1f2937): observed sample axes/coordinates and plane normal ray.
    Amber (#c87200): hidden k=3 cell-type cone/triangle and unknown corners CT1-CT3 (rows of H̃).
    Green (#237338): simulated gene dots, projection rays (fig1), and weighted-center ray (c).

Run from the repository root:
    python3 -B figure/extra/rnaseq_gene_view/make_rnaseq_gene_view.py
"""
import json
import math
import random
import sys
from pathlib import Path
from xml.sax.saxutils import escape

HERE = Path(__file__).parent
CA_DIR = HERE.parent / "ca_geometry"
sys.path.insert(0, str(CA_DIR))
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
COL_GHOST = "#9ca3af"
COL_GREEN = f1.COL_GREEN
COL_GREEN_DARK = f1.COL_GREEN_DARK
COL_GREEN_BRIGHT = f234.COL_GREEN_BRIGHT
COL_RAY = f1.COL_RAY
COL_AMBER = "#c87200"
COL_AMBER_DARK = "#9a5500"
COL_AMBER_FILL = "#fde6b4"

TILDE = "\u0303"
SEED = 20261216


def build_synthetic_rnaseq():
    """Construct an exact noiseless nonnegative rank-3 bulk RNA-seq model (m=33, n=3, k=3)."""
    rng = random.Random(SEED)

    # 3 unknown cell-type abundance patterns across 3 mixed bulk samples (rows of Htilde, each sums to 1)
    H_tilde = [
        [0.74, 0.08, 0.18],  # CT1 (row 1 of H̃): enriched in Sample 1
        [0.14, 0.72, 0.14],  # CT2 (row 2 of H̃): enriched in Sample 2
        [0.16, 0.12, 0.72],  # CT3 (row 3 of H̃): enriched in Sample 3
    ]
    mu = [0.43, 0.25, 0.32]  # component masses diag(M), sums to 1

    # 6 markers per cell type (18) + 15 interior background/housekeeping genes = 33 genes
    genes = []
    arm_purities = [0.91, 0.85, 0.80, 0.75, 0.70, 0.64]
    arm_scales = [1.50, 0.88, 1.24, 0.68, 1.05, 0.92]
    for ct in range(3):
        for idx, (pur, sc) in enumerate(zip(arm_purities, arm_scales)):
            rem = 1.0 - pur
            split = 0.35 + 0.30 * rng.random()
            off = [rem * split, rem * (1.0 - split)]
            b = [0.0, 0.0, 0.0]
            b[ct] = pur
            others = [t for t in range(3) if t != ct]
            b[others[0]], b[others[1]] = off[0], off[1]
            w_row = [sc * b[t] / mu[t] for t in range(3)]
            genes.append({
                "name": f"CT{ct + 1}_marker_{idx + 1}",
                "kind": f"marker_CT{ct + 1}",
                "w_raw": w_row,
            })

    # 15 interior background/housekeeping genes (subtle breathing pocket around c so diamond pops)
    bg_specs = [
        (0.32, 0.40, 0.28, 1.65),  # high-expression housekeeping gene (largest interior dot)
        (0.24, 0.44, 0.32, 1.18),
        (0.26, 0.38, 0.36, 0.95),
        (0.25, 0.27, 0.48, 1.26),
        (0.32, 0.16, 0.52, 0.76),
        (0.54, 0.18, 0.28, 0.90),
        (0.52, 0.28, 0.20, 0.72),
        (0.49, 0.34, 0.17, 1.12),
        (0.35, 0.45, 0.20, 0.84),
        (0.51, 0.12, 0.37, 1.32),
        (0.38, 0.38, 0.24, 0.55),  # low-expression background gene (smallest dot)
        (0.29, 0.21, 0.50, 0.82),
        (0.55, 0.22, 0.23, 1.02),
        (0.40, 0.14, 0.46, 0.74),
        (0.22, 0.34, 0.44, 1.15),
    ]
    for idx, (b1, b2, b3, sc) in enumerate(bg_specs, 1):
        b = [b1, b2, b3]
        w_row = [sc * b[t] / mu[t] for t in range(3)]
        genes.append({
            "name": f"background_{idx}",
            "kind": "background",
            "w_raw": w_row,
        })

    m = len(genes)
    col_sums_w = [sum(g["w_raw"][t] for g in genes) for t in range(3)]
    W_tilde = [[g["w_raw"][t] / col_sums_w[t] for t in range(3)] for g in genes]

    V_tilde = [
        [sum(W_tilde[i][t] * mu[t] * H_tilde[t][j] for t in range(3)) for j in range(3)]
        for i in range(m)
    ]
    r_mass = [sum(row) for row in V_tilde]
    c_marg = [sum(V_tilde[i][j] for i in range(m)) for j in range(3)]
    V_ss = [[V_tilde[i][j] / r_mass[i] for j in range(3)] for i in range(m)]
    B_ss = [[W_tilde[i][t] * mu[t] / r_mass[i] for t in range(3)] for i in range(m)]
    inv_sqrt_c = [1.0 / math.sqrt(x) for x in c_marg]
    U_str = [[V_ss[i][j] * inv_sqrt_c[j] for j in range(3)] for i in range(m)]
    H_str = [[H_tilde[t][j] * inv_sqrt_c[j] for j in range(3)] for t in range(3)]

    cone_mult = 0.78 / max(r_mass)
    c_expected = [sum(mu[t] * H_tilde[t][j] for t in range(3)) for j in range(3)]
    print(f"Synthetic RNA-seq gene view: m={m}, n=3, k=3, seed={SEED}")
    print(f"sum(V_tilde)={sum(r_mass):.15f}, max|c - mu^T H_tilde|={max(abs(a-b) for a,b in zip(c_marg, c_expected)):.2e}")
    print(f"c={[round(x, 4) for x in c_marg]}, 1/sqrt(c)={[round(x, 3) for x in inv_sqrt_c]}")
    print(f"r_i in [{min(r_mass):.4f}, {max(r_mass):.4f}] (area ratio={max(r_mass)/min(r_mass):.2f}x, diam ratio={math.sqrt(max(r_mass)/min(r_mass)):.2f}x)")

    data = {
        "description": "Illustrative noiseless rank-3 bulk RNA-seq gene-view model (33 genes x 3 mixed bulk samples, k=3 unknown cell types).",
        "note": "Synthetic illustrative data only; not from an experiment. Exact nonnegative factorization V_tilde = W_tilde M H_tilde.",
        "seed": SEED,
        "samples": ["Sample 1", "Sample 2", "Sample 3"],
        "cell_types": ["CT1", "CT2", "CT3"],
        "mu": mu,
        "H_tilde": H_tilde,
        "H_str": H_str,
        "c": c_marg,
        "r": r_mass,
        "cone_radial_mult": cone_mult,
        "genes": [g["name"] for g in genes],
        "kinds": [g["kind"] for g in genes],
        "W_tilde": W_tilde,
        "B_ss": B_ss,
        "V_tilde": V_tilde,
        "V_ss": V_ss,
        "U_str": U_str,
    }
    (HERE / "input_data.json").write_text(json.dumps(data, indent=2) + "\n")
    return data


def svg_open_triangle(id_, p, r_mm, stroke, sw_pt=0.55, fill="#ffffff"):
    """Small upward equilateral triangle marker representing an unknown cell-type corner."""
    pts = [
        (p[0], p[1] - r_mm * 1.15),
        (p[0] + r_mm * 1.00, p[1] + r_mm * 0.72),
        (p[0] - r_mm * 1.00, p[1] + r_mm * 0.72),
    ]
    return f1.svg_polygon(id_, pts, fill=fill, fill_opacity=0.95, stroke=stroke, sw_pt=sw_pt)


def rnaseq_defs(doc_id, include_green=False, include_ray_green=False):
    extra = ""
    if include_green:
        extra += (
            f'  <marker id="arr_green" orient="auto" markerUnits="strokeWidth" markerWidth="7.5" markerHeight="7.5" viewBox="0 0 9 9" refX="8.0" refY="4.5" style="overflow:visible">\n'
            f'    <path id="arr_green_path" d="M 0,1.0 L 9,4.5 L 0,8.0 Z" style="fill:{COL_GREEN};stroke:none"/>\n'
            f'  </marker>\n'
        )
    if include_ray_green:
        extra += (
            f'  <marker id="arr_ray_green" orient="auto" markerUnits="strokeWidth" markerWidth="6.5" markerHeight="6.5" viewBox="0 0 9 9" refX="8.2" refY="4.5" style="overflow:visible">\n'
            f'    <path id="arr_ray_green_path" d="M 0,1.2 L 9,4.5 L 0,7.8 Z" style="fill:{COL_RAY};stroke:none"/>\n'
            f'  </marker>\n'
        )
    return f"""<defs id="{doc_id}_defs">
  <marker id="arr_axis" orient="auto" markerUnits="strokeWidth" markerWidth="7.5" markerHeight="7.5" viewBox="0 0 9 9" refX="8.0" refY="4.5" style="overflow:visible">
    <path id="arr_axis_path" d="M 0,1.0 L 9,4.5 L 0,8.0 Z" style="fill:{COL_AXIS_DASH};stroke:none"/>
  </marker>
  <marker id="arr_black" orient="auto" markerUnits="strokeWidth" markerWidth="7.5" markerHeight="7.5" viewBox="0 0 9 9" refX="8.0" refY="4.5" style="overflow:visible">
    <path id="arr_black_path" d="M 0,1.0 L 9,4.5 L 0,8.0 Z" style="fill:{COL_INK};stroke:none"/>
  </marker>
  <marker id="arr_black_soft" orient="auto" markerUnits="strokeWidth" markerWidth="7.5" markerHeight="7.5" viewBox="0 0 9 9" refX="8.0" refY="4.5" style="overflow:visible">
    <path id="arr_black_soft_path" d="M 0,1.0 L 9,4.5 L 0,8.0 Z" style="fill:{COL_INK};fill-opacity:0.42;stroke:none"/>
  </marker>
{extra}</defs>"""


def wrap_rnaseq_svg(doc_id, title, layers, include_green=False, include_ray_green=False):
    return f"""<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<svg id="{doc_id}" version="1.1" width="{WIDTH:.1f}mm" height="{HEIGHT:.1f}mm" viewBox="0 0 {WIDTH:.1f} {HEIGHT:.1f}"
   sodipodi:docname="{doc_id}.svg"
   xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape"
   xmlns:sodipodi="http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd"
   xmlns="http://www.w3.org/2000/svg" xmlns:svg="http://www.w3.org/2000/svg">
<title id="{doc_id}_title">{escape(title)}</title>
<sodipodi:namedview id="{doc_id}_namedview" inkscape:document-units="mm" pagecolor="#ffffff"
   inkscape:pageopacity="1" inkscape:current-layer="layer_labels"/>
{rnaseq_defs(doc_id, include_green=include_green, include_ray_green=include_ray_green)}
{chr(10).join(layers)}
</svg>
"""


def setup_camera_points(data):
    cam = f1.OrthoCamera(f1.ALPHA_DEG, f1.PHI_DEG, f1.ORIGIN, f1.UNIT_SCALE)
    c = data["c"]
    inv_sqrt_c = [1.0 / math.sqrt(x) for x in c]
    H = data["H_tilde"]
    Hs = data["H_str"]
    h_ext_len, j_ext_len, w_ext_len = 2.15, 2.05, 1.95
    pts = {
        "O": cam.project((0.0, 0.0, 0.0)),
        "S1": cam.project((1.0, 0.0, 0.0)),
        "S2": cam.project((0.0, 1.0, 0.0)),
        "S3": cam.project((0.0, 0.0, 1.0)),
        "S1s": cam.project((inv_sqrt_c[0], 0.0, 0.0)),
        "S2s": cam.project((0.0, inv_sqrt_c[1], 0.0)),
        "S3s": cam.project((0.0, 0.0, inv_sqrt_c[2])),
        "S1_ext": cam.project((w_ext_len, 0.0, 0.0)),
        "S2_ext": cam.project((0.0, h_ext_len, 0.0)),
        "S3_ext": cam.project((0.0, 0.0, j_ext_len)),
        "h1": cam.project(tuple(H[0])),
        "h2": cam.project(tuple(H[1])),
        "h3": cam.project(tuple(H[2])),
        "h1s": cam.project(tuple(Hs[0])),
        "h2s": cam.project(tuple(Hs[1])),
        "h3s": cam.project(tuple(Hs[2])),
        "M": cam.project((1.0 / 3.0, 1.0 / 3.0, 1.0 / 3.0)),
        "C": cam.project(tuple(c)),
        "SqC": cam.project(tuple(math.sqrt(x) for x in c)),
    }
    return cam, pts


def axis_name_labels(pts):
    """Axis names and origin label locked identically across all 5 figures."""
    return [
        f1.svg_text("label_axis_Sample2", pts["S2_ext"][0] + 2.5, pts["S2_ext"][1] + 2.2, [[("Sample 2", True, False)]], size_pt=AXIS_FONT_PT, fill=COL_INK, anchor="start"),
        f1.svg_text("label_axis_Sample3", pts["S3_ext"][0] + 2.2, pts["S3_ext"][1] + 0.9, [[("Sample 3", True, False)]], size_pt=AXIS_FONT_PT, fill=COL_INK, anchor="start"),
        f1.svg_text("label_axis_Sample1", pts["S1_ext"][0] + 2.2, pts["S1_ext"][1] + 1.2, [[("Sample 1", True, False)]], size_pt=AXIS_FONT_PT, fill=COL_INK, anchor="start"),
        f1.svg_text("label_origin", pts["O"][0] - 2.0, pts["O"][1] + 1.4, [[("(0, 0, 0)", True, False)]], size_pt=LABEL_FONT_PT, fill=COL_INK, anchor="end"),
    ]


def unit_frame_labels(pts):
    return axis_name_labels(pts) + [
        f1.svg_text("label_vertex_Sample2", pts["S2"][0] - 2.2, pts["S2"][1] + 0.8, [[("(S1:0, S2:1, S3:0)", True, False)]], size_pt=LABEL_FONT_PT, fill=COL_INK, anchor="end"),
        f1.svg_text("label_vertex_Sample3", pts["S3"][0] + 0.6, pts["S3"][1] - 2.3, [[("(0, 0, 1)", True, False)]], size_pt=LABEL_FONT_PT, fill=COL_INK, anchor="start"),
        f1.svg_text("label_vertex_Sample1", pts["S1"][0] - 1.5, pts["S1"][1] + 3.6, [[("(1, 0, 0)", True, False)]], size_pt=LABEL_FONT_PT, fill=COL_INK, anchor="middle"),
        f1.svg_text("label_corner_CT2", pts["h2"][0] + 2.0, pts["h2"][1] + 1.5, [[("CT2", True, False)]], size_pt=5.4, fill=COL_AMBER_DARK, anchor="start"),
        f1.svg_text("label_corner_CT3", pts["h3"][0] + 0.2, pts["h3"][1] - 2.1, [[("CT3", True, False)]], size_pt=5.4, fill=COL_AMBER_DARK, anchor="middle"),
        f1.svg_text("label_corner_CT1", pts["h1"][0] - 1.6, pts["h1"][1] + 1.3, [[("CT1", True, False)]], size_pt=5.4, fill=COL_AMBER_DARK, anchor="end"),
    ]


def stretched_frame_labels(pts):
    return axis_name_labels(pts) + [
        f234.svg_rich_text("label_vertex_Sample2", pts["S2s"][0] - 2.2, pts["S2s"][1] + 0.8, [[
            {"t": "(0, 1/\u221ac", "bold": True}, {"t": "2", "bold": True, "sub": True}, {"t": ", 0)", "bold": True},
        ]], size_pt=LABEL_FONT_PT, fill=COL_INK, anchor="end"),
        f234.svg_rich_text("label_vertex_Sample3", pts["S3s"][0] - 0.5, pts["S3s"][1] - 4.7, [[
            {"t": "(0, 0, 1/\u221ac", "bold": True}, {"t": "3", "bold": True, "sub": True}, {"t": ")", "bold": True},
        ]], size_pt=LABEL_FONT_PT, fill=COL_INK, anchor="start"),
        f234.svg_rich_text("label_vertex_Sample1", pts["S1s"][0] - 2.2, pts["S1s"][1] + 4.0, [[
            {"t": "(1/\u221ac", "bold": True}, {"t": "1", "bold": True, "sub": True}, {"t": ", 0, 0)", "bold": True},
        ]], size_pt=LABEL_FONT_PT, fill=COL_INK, anchor="middle"),
        f1.svg_text("label_corner_CT2", pts["h2s"][0] + 2.2, pts["h2s"][1] + 1.2, [[("CT2", True, False)]], size_pt=5.4, fill=COL_AMBER_DARK, anchor="start"),
        f1.svg_text("label_corner_CT3", pts["h3s"][0] + 0.4, pts["h3s"][1] - 2.2, [[("CT3", True, False)]], size_pt=5.4, fill=COL_AMBER_DARK, anchor="middle"),
        f1.svg_text("label_corner_CT1", pts["h1s"][0] - 1.8, pts["h1s"][1] + 1.5, [[("CT1", True, False)]], size_pt=5.4, fill=COL_AMBER_DARK, anchor="end"),
    ]


def build_fig0_or_1(data, cam, pts, show_rays=False):
    doc_id = "fig1_cone" if show_rays else "fig0_cone"
    title = (
        "RNA-seq gene view (k=3) — Step 1 (transition): Genes with projection rays to hidden triangle"
        if show_rays else
        "RNA-seq gene view (k=3) — Step 0 (starter): Genes inside a hidden cell-type cone"
    )
    mult = data["cone_radial_mult"]
    records = []
    for name, kind, v_row, v_ss in zip(data["genes"], data["kinds"], data["V_tilde"], data["V_ss"]):
        p3 = tuple(mult * x for x in v_row)
        records.append({
            "name": name,
            "kind": kind,
            "p_cone": cam.project(p3),
            "p_simp": cam.project(tuple(v_ss)),
            "depth": cam.depth(p3),
        })
    by_name = {r["name"]: r for r in records}

    layer_bg = f1.svg_layer("layer_background", "Background", [
        f1.svg_rect("bg_canvas", 0.0, 0.0, WIDTH, HEIGHT, COL_BG, "none", 0.0),
    ])
    layer_axes_back = f1.svg_layer("layer_axes_back", "Sample axes (behind simplex)", [
        f1.svg_line("axis_Sample3_unit_back", pts["O"], pts["S3"], COL_INK, 0.55, opacity=0.42, marker_end="arr_black_soft"),
    ])
    layer_axes_front = f1.svg_layer("layer_axes_front", "Sample axes (front and extensions)", [
        f1.svg_line("axis_Sample2_ext", pts["S2"], pts["S2_ext"], COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        f1.svg_line("axis_Sample3_ext", pts["S3"], pts["S3_ext"], COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        f1.svg_line("axis_Sample1_ext", pts["S1"], pts["S1_ext"], COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        f1.svg_line("axis_Sample2_unit", pts["O"], pts["S2"], COL_INK, 0.60, marker_end="arr_black"),
        f1.svg_line("axis_Sample1_unit", pts["O"], pts["S1"], COL_INK, 0.60, marker_end="arr_black"),
        f1.svg_circle("origin_dot", pts["O"], r_mm=0.52, fill=COL_INK, stroke="none", sw_pt=0.0),
    ])

    cone_rays = [
        f1.svg_line("ray_hidden_CT1", pts["O"], pts["h1"], COL_AMBER, 0.45, dash="1.1,0.9", opacity=0.78),
        f1.svg_line("ray_hidden_CT2", pts["O"], pts["h2"], COL_AMBER, 0.45, dash="1.1,0.9", opacity=0.78),
        f1.svg_line("ray_hidden_CT3", pts["O"], pts["h3"], COL_AMBER, 0.45, dash="1.1,0.9", opacity=0.78),
    ]
    cone_children = [f1.svg_group("group_hidden_cone_rays", cone_rays)]
    if show_rays:
        proj_rays = [
            f1.svg_line(f"ray_proj_{gname}", pts["O"], by_name[gname]["p_simp"], COL_RAY, 0.54,
                        dash="1.2,0.85", opacity=0.94, marker_end="arr_ray_green")
            for gname in ("CT2_marker_1", "background_10")
        ]
        cone_children.append(f1.svg_group("group_projection_rays", proj_rays))

    dot_elems = [
        f1.svg_circle(f"dot_{r['name']}", r["p_cone"], r_mm=0.54, fill=COL_GREEN, stroke="#ffffff", sw_pt=0.38, external_halo=True)
        for r in sorted(records, key=lambda d: d["depth"])
    ]
    cone_children.append(f1.svg_group("group_gene_dots", dot_elems))
    layer_cone = f1.svg_layer("layer_cone_points", "Hidden cell-type cone and gene points", cone_children)

    layer_simplex = f1.svg_layer("layer_simplex_reference", "Hidden cell-type triangle", [
        f1.svg_polygon("simplex_hidden_fill", [pts["h2"], pts["h3"], pts["h1"]], fill=COL_AMBER_FILL, fill_opacity=0.22, stroke="none", sw_pt=0.0),
        f1.svg_polygon("simplex_hidden_border", [pts["h2"], pts["h3"], pts["h1"]], fill="none", fill_opacity=0.0, stroke=COL_AMBER, sw_pt=0.55, dash="1.2,0.9"),
        svg_open_triangle("corner_CT1", pts["h1"], r_mm=0.82, stroke=COL_AMBER),
        svg_open_triangle("corner_CT2", pts["h2"], r_mm=0.82, stroke=COL_AMBER),
        svg_open_triangle("corner_CT3", pts["h3"], r_mm=0.82, stroke=COL_AMBER),
    ])

    labels = unit_frame_labels(pts)
    p_m2 = by_name["CT2_marker_1"]["p_cone"]
    p_bg = by_name["background_10"]["p_cone"]
    p_hid_lbl = (51.0, 29.0)
    callouts = []
    callouts += f234.leader_to_dot("marker_CT2", "CT2 marker", p_m2, (pts["S2"][0] - 4.2, p_m2[1] - 0.8), "end", (+1.0, -0.4), COL_GREEN_DARK, gap_mm=0.95)
    callouts += f234.leader_to_dot("background", "background gene", p_bg, (pts["S1"][0] + 10.5, pts["S1"][1] - 1.5), "start", (-1.0, -0.5), COL_GREEN_DARK, gap_mm=0.95)
    callouts += [
        f1.svg_line("leader_hidden_tri", (p_hid_lbl[0] - 1.0, p_hid_lbl[1] + 0.6),
                    f234.trim_segment((p_hid_lbl[0] - 1.0, p_hid_lbl[1] + 0.6), pts["h2"], 1.45), COL_AMBER_DARK, 0.42, opacity=0.82),
        f234.svg_rich_text("label_hidden_tri", p_hid_lbl[0], p_hid_lbl[1], [
            [{"t": "unknown cell-type corners", "bold": True, "fill": COL_AMBER_DARK}],
            [{"t": f"(CT1–CT3, rows of H{TILDE})", "bold": False, "fill": COL_AMBER_DARK}],
        ], size_pt=LABEL_FONT_PT, fill=COL_AMBER_DARK, anchor="start", line_height=1.24),
    ]
    labels.append(f1.svg_group("group_callouts", callouts))
    layer_labels = f1.svg_layer("layer_labels", "Labels and annotations", labels)

    svg = wrap_rnaseq_svg(doc_id, title, [layer_bg, layer_axes_back, layer_axes_front, layer_cone, layer_simplex, layer_labels],
                          include_green=False, include_ray_green=show_rays)
    out = HERE / f"{doc_id}.svg"
    out.write_text(svg, encoding="utf-8")
    print(f"Wrote {out}")


def build_fig2_simplex(data, cam, pts):
    doc_id = "fig2_simplex"
    records = [{
        "name": name,
        "kind": kind,
        "p": cam.project(tuple(prof)),
        "depth": cam.depth(tuple(prof)),
    } for name, kind, prof in zip(data["genes"], data["kinds"], data["V_ss"])]
    by_name = {r["name"]: r for r in records}

    layer_bg = f1.svg_layer("layer_background", "Background", [
        f1.svg_rect("bg_canvas", 0.0, 0.0, WIDTH, HEIGHT, COL_BG, "none", 0.0),
    ])
    layer_axes_back = f1.svg_layer("layer_axes_back", "Sample axes and rays (behind simplex)", [
        f1.svg_line("axis_Sample3_unit_back", pts["O"], pts["S3"], COL_INK, 0.55, opacity=0.42, marker_end="arr_black_soft"),
        f1.svg_line("ray_normal", pts["O"], f234.trim_segment(pts["O"], pts["M"], 1.15), COL_INK, 0.65, marker_end="arr_black"),
        f1.svg_line("ray_center", pts["O"], f234.trim_segment(pts["O"], pts["C"], 1.15), COL_GREEN, 0.65, marker_end="arr_green"),
    ])
    layer_simplex = f1.svg_layer("layer_simplex", "Hidden cell-type triangle", [
        f1.svg_polygon("simplex_hidden_fill", [pts["h2"], pts["h3"], pts["h1"]], fill=COL_AMBER_FILL, fill_opacity=0.28, stroke="none", sw_pt=0.0),
        f1.svg_polygon("simplex_hidden_border", [pts["h2"], pts["h3"], pts["h1"]], fill="none", fill_opacity=0.0, stroke=COL_AMBER, sw_pt=0.58, dash="1.3,0.9"),
    ])
    layer_axes_front = f1.svg_layer("layer_axes_front", "Sample axes (front and extensions)", [
        f1.svg_line("axis_Sample2_ext", pts["S2"], pts["S2_ext"], COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        f1.svg_line("axis_Sample3_ext", pts["S3"], pts["S3_ext"], COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        f1.svg_line("axis_Sample1_ext", pts["S1"], pts["S1_ext"], COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        f1.svg_line("axis_Sample2_unit", pts["O"], pts["S2"], COL_INK, 0.60, marker_end="arr_black"),
        f1.svg_line("axis_Sample1_unit", pts["O"], pts["S1"], COL_INK, 0.60, marker_end="arr_black"),
        f1.svg_circle("origin_dot", pts["O"], r_mm=0.52, fill=COL_INK, stroke="none", sw_pt=0.0),
    ])

    dot_elems = [
        f1.svg_circle(f"dot_{r['name']}", r["p"], r_mm=0.54, fill=COL_GREEN, stroke="#ffffff", sw_pt=0.38, external_halo=True)
        for r in sorted(records, key=lambda d: d["depth"])
    ]
    hidden_corners = [
        svg_open_triangle("corner_CT1", pts["h1"], r_mm=0.86, stroke=COL_AMBER),
        svg_open_triangle("corner_CT2", pts["h2"], r_mm=0.86, stroke=COL_AMBER),
        svg_open_triangle("corner_CT3", pts["h3"], r_mm=0.86, stroke=COL_AMBER),
    ]
    center_markers = [
        f234.svg_diamond("marker_normal_foot", pts["M"], r_mm=1.10, fill=COL_INK, stroke="#ffffff", sw_pt=0.55),
        f234.svg_diamond("marker_weighted_center", pts["C"], r_mm=1.10, fill=COL_GREEN_BRIGHT, stroke="#ffffff", sw_pt=0.55),
    ]
    layer_points = f1.svg_layer("layer_points", "Gene dots, hidden corners, and surface markers", [
        f1.svg_group("group_gene_dots", dot_elems),
        f1.svg_group("group_hidden_corners", hidden_corners),
        f1.svg_group("group_center_markers", center_markers),
    ])

    labels = unit_frame_labels(pts)
    p_hid_lbl = (49.5, 22.8)
    p_norm_lbl = (56.5, 34.0)
    p_cent_lbl = (53.5, 44.2)
    callouts = [
        f1.svg_line("leader_hidden_tri", (p_hid_lbl[0] - 1.0, p_hid_lbl[1] + 0.6),
                    f234.trim_segment((p_hid_lbl[0] - 1.0, p_hid_lbl[1] + 0.6), pts["h2"], 1.45), COL_AMBER_DARK, 0.42, opacity=0.82),
        f234.svg_rich_text("label_hidden_tri", p_hid_lbl[0], p_hid_lbl[1], [
            [{"t": "hidden cell-type triangle", "bold": True, "fill": COL_AMBER_DARK}],
            [{"t": f"(unknown corners, rows of H{TILDE})", "bold": False, "fill": COL_AMBER_DARK}],
        ], size_pt=LABEL_FONT_PT, fill=COL_AMBER_DARK, anchor="start", line_height=1.24),
        f1.svg_line("leader_normal_foot", (p_norm_lbl[0] - 1.0, p_norm_lbl[1] + 0.2),
                    f234.trim_segment((p_norm_lbl[0] - 1.0, p_norm_lbl[1] + 0.2), pts["M"], 1.55), COL_INK, 0.42, opacity=0.82),
        f234.svg_rich_text("label_normal_foot", p_norm_lbl[0], p_norm_lbl[1], [
            [{"t": "plane normal", "bold": True, "fill": COL_INK}],
            [{"t": "direction (1, 1, 1)", "bold": False, "fill": COL_INK}],
        ], size_pt=LABEL_FONT_PT, fill=COL_INK, anchor="start", line_height=1.22),
        f1.svg_line("leader_weighted_center", (p_cent_lbl[0] - 1.0, p_cent_lbl[1] - 0.3),
                    f234.trim_segment((p_cent_lbl[0] - 1.0, p_cent_lbl[1] - 0.3), pts["C"], 1.55), COL_GREEN_DARK, 0.42, opacity=0.82),
        f234.svg_rich_text("label_weighted_center", p_cent_lbl[0], p_cent_lbl[1], [
            [{"t": "weighted center (", "bold": True, "fill": COL_GREEN_DARK},
             {"t": "c", "bold": True, "italic": True, "fill": COL_GREEN_DARK},
             {"t": ")", "bold": True, "fill": COL_GREEN_DARK}],
        ], size_pt=LABEL_FONT_PT, fill=COL_GREEN_DARK, anchor="start"),
    ]

    p_m2 = by_name["CT2_marker_1"]["p"]
    p_m1 = by_name["CT1_marker_1"]["p"]
    callouts += f234.leader_to_dot("marker_CT2", "CT2 marker", p_m2, (pts["S2"][0] - 4.2, p_m2[1] + 0.6), "end", (+1.0, -0.5), COL_GREEN_DARK, gap_mm=0.95)
    callouts += f234.leader_to_dot("marker_CT1", "CT1 marker", p_m1, (pts["S1"][0] + 11.2, p_m1[1] + 1.8), "start", (-1.0, -0.5), COL_GREEN_DARK, gap_mm=0.95)
    labels.append(f1.svg_group("group_callouts", callouts))

    layer_labels = f1.svg_layer("layer_labels", "Labels and annotations", labels)
    svg = wrap_rnaseq_svg(doc_id, "RNA-seq gene view (k=3) — Step 2: Row-normalized gene profiles inside hidden cell-type triangle",
                          [layer_bg, layer_axes_back, layer_simplex, layer_axes_front, layer_points, layer_labels],
                          include_green=True, include_ray_green=False)
    out = HERE / f"{doc_id}.svg"
    out.write_text(svg, encoding="utf-8")
    print(f"Wrote {out}")


def build_fig3_or_4(data, cam, pts, weighted=False):
    doc_id = "fig4_weighted" if weighted else "fig3_stretched"
    title = (
        "RNA-seq gene view (k=3) — Step 4: Weighted stretched profiles (visible green area proportional to r_i)"
        if weighted else
        "RNA-seq gene view (k=3) — Step 3: Stretched gene profiles with aligned normal = sqrt(c)"
    )
    mean_r = 1.0 / len(data["genes"])
    records = [{
        "name": name,
        "kind": kind,
        "r": r_i,
        "p": cam.project(tuple(u)),
        "depth": cam.depth(tuple(u)),
        "rad": (0.54 * math.sqrt(r_i / mean_r)) if weighted else 0.54,
    } for name, kind, r_i, u in zip(data["genes"], data["kinds"], data["r"], data["U_str"])]
    by_name = {r["name"]: r for r in records}

    if weighted:
        rads = [r["rad"] for r in records]
        print(f"RNA-seq Fig 4 visible green radii (mm): min={min(rads):.3f} ({min(records, key=lambda d: d['rad'])['name']}), "
              f"max={max(rads):.3f} ({max(records, key=lambda d: d['rad'])['name']}), "
              f"diam_ratio={max(rads)/min(rads):.3f}x, area_ratio={(max(rads)/min(rads))**2:.3f}x")

    ray_end = f234.trim_segment(pts["O"], pts["SqC"], 1.25)
    dash_end = f234.trim_segment(pts["O"], pts["SqC"], 3.10)

    layer_bg = f1.svg_layer("layer_background", "Background", [
        f1.svg_rect("bg_canvas", 0.0, 0.0, WIDTH, HEIGHT, COL_BG, "none", 0.0),
    ])
    layer_axes_back = f1.svg_layer("layer_axes_back", "Sample axes and aligned ray (behind simplex)", [
        f1.svg_line("axis_Sample3_stretched_back", pts["O"], pts["S3s"], COL_INK, 0.55, opacity=0.42, marker_end="arr_black_soft"),
        f1.svg_line("ray_aligned_black", pts["O"], ray_end, COL_INK, 0.72, marker_end="arr_black"),
        f1.svg_line("ray_aligned_green_dash", pts["O"], dash_end, COL_GREEN_BRIGHT, 0.72, dash="1.1,1.1"),
    ])

    simplex_items = []
    if not weighted:
        # Faint gray ghost of the old unit hidden triangle on Fig 3 ONLY
        simplex_items.append(
            f1.svg_polygon("simplex_hidden_ghost", [pts["h2"], pts["h3"], pts["h1"]],
                           fill="none", fill_opacity=0.0, stroke=COL_GHOST, sw_pt=0.42, dash="1.0,1.0")
        )
    simplex_items += [
        f1.svg_polygon("simplex_hidden_stretched_fill", [pts["h2s"], pts["h3s"], pts["h1s"]],
                       fill=COL_AMBER_FILL, fill_opacity=0.28, stroke="none", sw_pt=0.0),
        f1.svg_polygon("simplex_hidden_stretched_border", [pts["h2s"], pts["h3s"], pts["h1s"]],
                       fill="none", fill_opacity=0.0, stroke=COL_AMBER, sw_pt=0.58, dash="1.3,0.9"),
    ]
    layer_simplex = f1.svg_layer("layer_simplex", "Stretched hidden cell-type triangle", simplex_items)

    layer_axes_front = f1.svg_layer("layer_axes_front", "Sample axes (front and extensions)", [
        f1.svg_line("axis_Sample2_ext", pts["S2s"], pts["S2_ext"], COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        f1.svg_line("axis_Sample3_ext", pts["S3s"], pts["S3_ext"], COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        f1.svg_line("axis_Sample1_ext", pts["S1s"], pts["S1_ext"], COL_AXIS_DASH, 0.48, dash="1.8,1.1", marker_end="arr_axis"),
        f1.svg_line("axis_Sample2_stretched", pts["O"], pts["S2s"], COL_INK, 0.60, marker_end="arr_black"),
        f1.svg_line("axis_Sample1_stretched", pts["O"], pts["S1s"], COL_INK, 0.60, marker_end="arr_black"),
        f1.svg_circle("origin_dot", pts["O"], r_mm=0.52, fill=COL_INK, stroke="none", sw_pt=0.0),
    ])

    dot_elems = [
        f1.svg_circle(f"dot_{r['name']}", r["p"], r_mm=r["rad"], fill=COL_GREEN, stroke="#ffffff", sw_pt=0.38, external_halo=True)
        for r in sorted(records, key=lambda d: d["depth"])
    ]
    hidden_corners = [
        svg_open_triangle("corner_CT1", pts["h1s"], r_mm=0.92, stroke=COL_AMBER),
        svg_open_triangle("corner_CT2", pts["h2s"], r_mm=0.92, stroke=COL_AMBER),
        svg_open_triangle("corner_CT3", pts["h3s"], r_mm=0.92, stroke=COL_AMBER),
    ]
    center_markers = [
        f234.svg_split_diamond("marker_sqrt_c", pts["SqC"], r_mm=1.20, fill_left=COL_INK, fill_right=COL_GREEN_BRIGHT, stroke="#ffffff", sw_pt=0.52),
    ]
    layer_points = f1.svg_layer("layer_points", "Stretched gene dots, hidden corners, and aligned center", [
        f1.svg_group("group_gene_dots", dot_elems),
        f1.svg_group("group_hidden_corners", hidden_corners),
        f1.svg_group("group_center_markers", center_markers),
    ])

    labels = stretched_frame_labels(pts)
    p_lbl = (60.5, 28.5)
    callouts = [
        f1.svg_line("leader_sqrt_c", (p_lbl[0] - 1.0, p_lbl[1] + 1.4),
                    f234.trim_segment((p_lbl[0] - 1.0, p_lbl[1] + 1.4), pts["SqC"], 1.75), COL_INK, 0.42, opacity=0.82),
        f234.svg_rich_text("label_sqrt_c", p_lbl[0], p_lbl[1], [
            [{"t": "plane normal", "bold": True, "fill": COL_INK}],
            [{"t": "= weighted center", "bold": True, "fill": COL_GREEN_DARK}],
            [{"t": "= \u221a", "bold": True, "fill": COL_INK}, {"t": "c", "bold": True, "italic": True, "fill": COL_INK}],
        ], size_pt=LABEL_FONT_PT, fill=COL_INK, anchor="start", line_height=1.24),
    ]

    p_m2 = by_name["CT2_marker_1"]["p"]
    p_m1 = by_name["CT1_marker_1"]["p"]
    callouts += f234.leader_to_dot("marker_CT2", "CT2 marker", p_m2, (pts["S2s"][0] - 4.2, p_m2[1] - 0.5), "end", (+1.0, -0.4), COL_GREEN_DARK, gap_mm=by_name["CT2_marker_1"]["rad"] + 0.45)
    callouts += f234.leader_to_dot("marker_CT1", "CT1 marker", p_m1, (pts["S1s"][0] + 11.5, p_m1[1] + 2.0), "start", (-1.0, -0.5), COL_GREEN_DARK, gap_mm=by_name["CT1_marker_1"]["rad"] + 0.45)
    if weighted:
        p_hi = by_name["background_10"]["p"]
        p_lo = by_name["CT2_marker_4"]["p"]
        callouts += f234.leader_to_dot("bg_high", "high-expr. gene", p_hi, (57.5, 59.5), "start", (-1.0, -0.5), COL_GREEN_DARK, gap_mm=by_name["background_10"]["rad"] + 0.45)
        callouts += f234.leader_to_dot("bg_low", "low-expr. gene", p_lo, (pts["S2s"][0] - 4.2, p_lo[1] + 0.8), "end", (+1.0, -0.4), COL_GREEN_DARK, gap_mm=by_name["CT2_marker_4"]["rad"] + 0.45)
    labels.append(f1.svg_group("group_callouts", callouts))

    layer_labels = f1.svg_layer("layer_labels", "Labels and annotations", labels)
    svg = wrap_rnaseq_svg(doc_id, title, [layer_bg, layer_axes_back, layer_simplex, layer_axes_front, layer_points, layer_labels],
                          include_green=False, include_ray_green=False)
    out = HERE / f"{doc_id}.svg"
    out.write_text(svg, encoding="utf-8")
    print(f"Wrote {out}")


def main():
    data = build_synthetic_rnaseq()
    cam, pts = setup_camera_points(data)
    build_fig0_or_1(data, cam, pts, show_rays=False)
    build_fig0_or_1(data, cam, pts, show_rays=True)
    build_fig2_simplex(data, cam, pts)
    build_fig3_or_4(data, cam, pts, weighted=False)
    build_fig3_or_4(data, cam, pts, weighted=True)


if __name__ == "__main__":
    main()
