"""Surgically apply the committee's Panel 2A and Panel 2B revisions to figure2-proposed.svg.

Starts from the promoted hand-edited Inkscape master (figure/fig2/figure2.svg)
so all Inkscape hand edits (including commit 7fb56d6's split Panel 2A title)
and Panels C and D remain completely intact.

Run from the repository root:
    python3 -B figure/fig2/update_proposed_draft.py
"""
from fractions import Fraction
import json
from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[2]
SRC_SVG = ROOT / "figure" / "fig2" / "figure2.svg"
DST_SVG = ROOT / "figure" / "fig2" / "figure2-proposed.svg"
INPUT_JSON = ROOT / "figure" / "fig2" / "input_data.json"

SVG_NS = "http://www.w3.org/2000/svg"
INKSCAPE_NS = "http://www.inkscape.org/namespaces/inkscape"
SODIPODI_NS = "http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd"

ET.register_namespace("", SVG_NS)
ET.register_namespace("inkscape", INKSCAPE_NS)
ET.register_namespace("sodipodi", SODIPODI_NS)

PT = 25.4 / 72.0
ACCENT = "#d55e00"


def matmul(A, B):
    return [[sum(A[i][k] * B[k][j] for k in range(len(B))) for j in range(len(B[0]))] for i in range(len(A))]


def inv3(A):
    a, b, c = A[0]
    d, e, f = A[1]
    g, h, i = A[2]
    det = a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g)
    return [
        [(e * i - f * h) / det, (c * h - b * i) / det, (b * f - c * e) / det],
        [(f * g - d * i) / det, (a * i - c * g) / det, (c * d - a * f) / det],
        [(d * h - e * g) / det, (b * g - a * h) / det, (a * e - b * d) / det],
    ]


def build_coupled_panel_b():
    """Exact k = 3 coupled (X, M, Omega, Sigma_3) satisfying Omega M X = Sigma_3."""
    mu = [Fraction("0.40"), Fraction("0.35"), Fraction("0.25")]
    s2, s3 = Fraction("0.76"), Fraction("0.40")
    x1 = [Fraction("1.15"), Fraction("0.25")]
    x2 = [Fraction("-0.50"), Fraction("-0.70")]
    x3 = [-(mu[0] * x1[d] + mu[1] * x2[d]) / mu[2] for d in (0, 1)]

    X = [
        [Fraction(1), x1[0], x1[1]],
        [Fraction(1), x2[0], x2[1]],
        [Fraction(1), x3[0], x3[1]],
    ]
    M = [[mu[i] if i == j else Fraction(0) for j in range(3)] for i in range(3)]
    Minv = [[1 / mu[i] if i == j else Fraction(0) for j in range(3)] for i in range(3)]
    Sigma = [[Fraction(1) if i == j == 0 else (s2 if i == j == 1 else (s3 if i == j == 2 else Fraction(0)))
              for j in range(3)] for i in range(3)]
    Sigmainv = [[1 / Sigma[i][j] if i == j else Fraction(0) for j in range(3)] for i in range(3)]

    Omega = matmul(Sigma, matmul(inv3(X), Minv))
    assert matmul(Omega, matmul(M, X)) == Sigma
    assert matmul(X, matmul(Sigmainv, Omega)) == Minv
    assert all(Omega[0][j] == 1 for j in range(3))

    Xf = [[float(v) for v in r] for r in X]
    Omf = [[float(v) for v in r] for r in Omega]
    Mf = [[float(v) for v in r] for r in M]
    Sf = [[float(v) for v in r] for r in Sigma]
    Minvf = [[float(v) for v in r] for r in Minv]
    Sinvf = [[float(v) for v in r] for r in Sigmainv]

    err_link = max(abs(matmul(Omf, matmul(Mf, Xf))[i][j] - Sf[i][j]) for i in range(3) for j in range(3))
    err_inv = max(abs(matmul(Xf, matmul(Sinvf, Omf))[i][j] - Minvf[i][j]) for i in range(3) for j in range(3))
    err_om0 = max(abs(Omf[0][j] - 1.0) for j in range(3))
    err_x0 = max(abs(Xf[i][0] - 1.0) for i in range(3))
    assert err_link < 1e-12 and err_inv < 1e-12 and err_om0 < 1e-12 and err_x0 < 1e-12

    print(f"Coupled Panel 2B check: max|ΩMX-Σ_3|={err_link:.3e}, max|XΣ_3^-1Ω-M^-1|={err_inv:.3e}")
    return Xf, Omf


def find_by_id(root, eid):
    el = root.find(f".//*[@id='{eid}']")
    if el is None:
        raise KeyError(f"Element id='{eid}' not found")
    return el


def combine(bary, vertices):
    return [sum(b * v[d] for b, v in zip(bary, vertices)) for d in (0, 1)]


def update_projection_side(root, prefix, x0, top, w, h, cx_rel, cy_rel, scale,
                           coords_2d, bary_list, vertex_offsets):
    cx, cy = x0 + cx_rel, top + cy_rel
    vertices = [(cx + scale * u, cy - scale * v) for u, v in coords_2d]
    tri_d = "M " + " L ".join(f"{x:.3f},{y:.3f}" for x, y in vertices) + " Z"

    find_by_id(root, f"{prefix}_triangle_fill").set("d", tri_d)
    find_by_id(root, f"{prefix}_triangle_outline").set("d", tri_d)

    # Update axis lines, arrowheads, and labels
    ax_x_end = x0 + w + 1.2
    ax_y_top = top - 4.0
    size = 0.85

    find_by_id(root, f"{prefix}_axis_x_line").set(
        "d", f"M {x0 - 0.4:.3f},{cy:.3f} L {ax_x_end - size * 0.8:.3f},{cy:.3f}"
    )
    find_by_id(root, f"{prefix}_axis_x_head").set(
        "d", f"M {ax_x_end:.3f},{cy:.3f} L {ax_x_end - size:.3f},{cy + size * 0.48:.3f} "
             f"L {ax_x_end - size:.3f},{cy - size * 0.48:.3f} Z"
    )
    find_by_id(root, f"{prefix}_axis_x_label").set("y", f"{cy + 0.355 * 5.5 * PT:.3f}")

    find_by_id(root, f"{prefix}_axis_y_line").set(
        "d", f"M {cx:.3f},{top + h + 0.4:.3f} L {cx:.3f},{ax_y_top + size * 0.8:.3f}"
    )
    find_by_id(root, f"{prefix}_axis_y_head").set(
        "d", f"M {cx:.3f},{ax_y_top:.3f} L {cx + size * 0.48:.3f},{ax_y_top + size:.3f} "
             f"L {cx - size * 0.48:.3f},{ax_y_top + size:.3f} Z"
    )
    find_by_id(root, f"{prefix}_axis_y_label").set("x", f"{cx - 1.3:.3f}")

    # Update interior dots using input_data.json barycentric weights
    dots_grp = find_by_id(root, f"{prefix}_dots")
    dots = list(dots_grp)
    assert len(dots) == len(bary_list), f"{len(dots)} != {len(bary_list)}"
    for dot_el, bary in zip(dots, bary_list):
        px, py = combine(bary, vertices)
        dot_el.set("cx", f"{px:.3f}")
        dot_el.set("cy", f"{py:.3f}")

    # Update vertex labels
    for idx, ((vx, vy), (dx, dy, anchor)) in enumerate(zip(vertices, vertex_offsets), 1):
        v_el = find_by_id(root, f"{prefix}_vertex_{idx}")
        v_el.set("x", f"{vx + dx:.3f}")
        v_el.set("y", f"{vy + dy:.3f}")
        style = v_el.get("style", "")
        style = style.replace("text-anchor:start", f"text-anchor:{anchor}").replace(
            "text-anchor:middle", f"text-anchor:{anchor}").replace(
            "text-anchor:end", f"text-anchor:{anchor}")
        v_el.set("style", style)

    return vertices


def main():
    Xf, Omf = build_coupled_panel_b()
    data = json.loads(INPUT_JSON.read_text(encoding="utf-8"))

    tree = ET.parse(SRC_SVG)
    root = tree.getroot()

    # Update root metadata for comparison draft
    root.set("id", "figure2_proposed")
    root.set(f"{{{SODIPODI_NS}}}docname", "figure2-proposed.svg")
    title_el = find_by_id(root, "figure2_title")
    title_el.set("id", "figure2_proposed_title")
    title_el.text = "Figure 2 (Proposed Committee Revision)"

    # Edit 1: Panel 2A shared-component link note
    panel_a = find_by_id(root, "layer_panelA")
    shared_el = ET.Element(f"{{{SVG_NS}}}text", {
        "id": "A_shared_weights",
        "x": "90.000",
        "y": "35.800",
        "{http://www.w3.org/XML/1998/namespace}space": "preserve",
        "style": f"font-family:'Liberation Sans',Arial,sans-serif;font-size:{5.8 * PT:.4f}px;text-anchor:middle;fill:#1a1a1a",
    })
    span_el = ET.SubElement(shared_el, f"{{{SVG_NS}}}tspan", {
        "id": "A_shared_weights_run1",
        "style": "font-weight:bold",
    })
    span_el.text = "Same components, same weights M"
    shared_el.tail = "\n    "
    # Insert right after A_col_normalization
    children_a = list(panel_a)
    col_norm_idx = children_a.index(find_by_id(root, "A_col_normalization"))
    panel_a.insert(col_norm_idx + 1, shared_el)

    # Edit 2: Panel 2B coupled triangles + subtle duality highlight (x_1 <-> edge omega_2--omega_3)
    top = 44.5 + 21.8  # 66.3 mm
    w, h = 37.5, 32.0
    scale = 11.0
    cx_rel, cy_rel = 15.8, 15.4

    feature_2d = [(row[1], row[2]) for row in Xf]
    sample_2d = [(Omf[1][c], Omf[2][c]) for c in range(3)]

    f_verts = update_projection_side(
        root, "B_feature", 5.2, top, w, h, cx_rel, cy_rel, scale,
        feature_2d, data["feature_barycentric"],
        vertex_offsets=[(1.4, 0.6, "start"), (1.1, 1.1, "start"), (-0.4, -1.1, "middle")],
    )
    s_verts = update_projection_side(
        root, "B_sample", 135.5, top, w, h, cx_rel, cy_rel, scale,
        sample_2d, data["sample_barycentric"],
        vertex_offsets=[(1.2, 0.5, "start"), (-1.1, 1.4, "end"), (1.0, -0.8, "start")],
    )

    # Subtle duality highlight: filled #d55e00 circle r=0.85 on x_1, solid #d55e00 stroke (~0.5 pt) on omega_2--omega_3
    f_grp = find_by_id(root, "B_feature_projection")
    f_children = list(f_grp)
    f_dots_idx = f_children.index(find_by_id(root, "B_feature_dots"))
    dual_corner = ET.Element(f"{{{SVG_NS}}}circle", {
        "id": "B_feature_dual_corner",
        "cx": f"{f_verts[0][0]:.3f}",
        "cy": f"{f_verts[0][1]:.3f}",
        "r": "0.850",
        "style": f"fill:{ACCENT};stroke:#ffffff;stroke-width:0.1200",
    })
    dual_corner.tail = "\n      "
    f_grp.insert(f_dots_idx + 1, dual_corner)

    s_grp = find_by_id(root, "B_sample_projection")
    s_children = list(s_grp)
    s_outline_idx = s_children.index(find_by_id(root, "B_sample_triangle_outline"))
    dual_edge = ET.Element(f"{{{SVG_NS}}}path", {
        "id": "B_sample_dual_edge",
        "d": f"M {s_verts[1][0]:.3f},{s_verts[1][1]:.3f} L {s_verts[2][0]:.3f},{s_verts[2][1]:.3f}",
        "style": f"fill:none;stroke:{ACCENT};stroke-width:{0.5 * PT:.4f};stroke-linecap:round",
    })
    dual_edge.tail = "\n      "
    s_grp.insert(s_outline_idx + 1, dual_edge)

    tree.write(DST_SVG, encoding="utf-8", xml_declaration=True)
    print(f"Wrote {DST_SVG}")


if __name__ == "__main__":
    main()
