"""Draw the simplified Figure 2 panels from the user's hand drawing (2026-12-19).

Outputs, as two separate 54 mm high files that fit side by side in 180 mm:
    figure2_A_simple.svg (92 mm wide, Steps 1-2)
    figure2_B_simple.svg (88 mm wide, Step 3)

Panel A reuses the illustrative 5 x 4 rank-3 matrix of make_fig2_AB_proposed.py.

Run from the repository root (--overwrite discards hand edits):
    python3 -B figure/fig2/make_fig2_simple.py [--overwrite]
"""
import sys
from pathlib import Path

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE))
import make_fig2_AB_proposed as base
from make_fig2_AB_proposed import (
    ARROW, ARROW_W, BAR_COL_FILL, BAR_ROW_FILL, BOX_FILL, BOX_LIGHT, BOX_LIGHT_STROKE,
    BOX_STROKE, FONT, LINE, MUTED, T50, T58, T70, arrow, group, layer,
    norm_colours_relmax, path, rect, text, tile_grid,
)

HEIGHT = 54.0
MID = 23.5  # vertical centre shared by both panels


def scaled_matrix(prefix, x, y, cell, mat, rmax, cmax):
    """Tiles with row- and column-sum bars; bars share one scale across both boxes."""
    gap, rlen, clen = 0.25, 6.0, 4.0
    items = [tile_grid(f"{prefix}_mat", norm_colours_relmax(mat), x, y, cell)]
    for i, row in enumerate(mat):
        w = rlen * sum(row) / rmax
        items.append(rect(f"{prefix}_rbar_{i + 1}", x - 0.6 - w, y + i * cell + gap / 2,
                          w, cell - gap, BAR_ROW_FILL, "none", 0))
    for j, col in enumerate(zip(*mat)):
        h = clen * sum(col) / cmax
        items.append(rect(f"{prefix}_cbar_{j + 1}", x + j * cell + gap / 2, y - 0.6 - h,
                          cell - gap, h, BAR_COL_FILL, "none", 0))
    return group(f"data_{prefix}", items)


def equation(id_, x, y, parts, size=T70, anchor="middle", bold=True, colour="#1a1a1a"):
    """One line of text. A part is a string or (base, subscript, superscript), scripts stacked."""
    # Liberation Sans advance widths (em) of the subscripts that carry a superscript
    sub_width = {"r": 0.389, "c": 0.556} if bold else {"r": 0.333, "c": 0.500}
    script_size = max(T50, 0.78 * size)
    script = f";font-size:{script_size:.4f}px;baseline-shift:"
    weight = "bold" if bold else "normal"
    spans = []

    def span(content, style="", dx=0.0):
        shift = f' dx="{dx:.4f}"' if dx else ""
        spans.append(f'<tspan id="{id_}_r{len(spans) + 1}"{shift} style="font-weight:{weight}{style}">{content}</tspan>')

    for part in parts:
        if isinstance(part, str):
            span(part)
            continue
        symbol, sub, sup = part
        span(symbol)
        if sub:
            span(sub, script + "sub")
        if sup:
            span(sup, script + "super", -sub_width[sub] * script_size if sub else 0.0)
    return (f'<text id="{id_}" x="{x:.3f}" y="{y:.3f}" xml:space="preserve" style="{FONT};'
            f'font-size:{size:.4f}px;text-anchor:{anchor};fill:{colour}">{"".join(spans)}</text>')


VSS, VFS = ("V", "ss", ""), ("V", "fs", "")
BOX_X, BOX_W, BOX_H = 41.5, 48.5, 21.0


def sums_box(prefix, y0, mat, rmax, cmax, title, relation, note):
    cell = 2.2
    mx, my = BOX_X + 8.2, y0 + 5.6
    tx = BOX_X + 34.2
    return [
        rect(f"{prefix}_box", BOX_X, y0, BOX_W, BOX_H, BOX_LIGHT, BOX_LIGHT_STROKE, LINE, rx=1.0),
        scaled_matrix(prefix, mx, my, cell, mat, rmax, cmax),
        text(f"{prefix}_r", mx - 2.0, my - 1.3, "**r**", T58, colour="#7a4c1d"),
        text(f"{prefix}_c", mx + 4 * cell + 1.0, my - 1.3, "**c**", T58, "start", colour="#1f5d8a"),
        text(f"{prefix}_lbl", mx + 2 * cell, my + 5 * cell + 3.0, "**Ṽ**", T58),
        text(f"{prefix}_title", tx, y0 + 5.2, title, T70, bold=True),
        equation(f"{prefix}_rel", tx, y0 + 11.8, relation),
        text(f"{prefix}_note", tx, y0 + 17.0, note, T58, colour=MUTED),
    ]


def panel_a():
    data = base.build_panel_a_matrices()
    V = data["V"]
    total = sum(map(sum, V))
    k = total / sum(map(sum, data["V_unif"]))
    V_unif = [[k * v for v in row] for row in data["V_unif"]]  # same grand total as V
    rmax, cmax = max(data["V_r"]), max(data["V_c"])
    print("expression row/col sums:", [round(x, 3) for x in data["V_r"]], [round(x, 3) for x in data["V_c"]])
    print("uniform row/col sums:   ", [round(sum(r), 3) for r in V_unif], [round(sum(c), 3) for c in zip(*V_unif)])

    cell = 2.8
    x, y = 3.0, MID - 2.5 * cell
    stem_x0, fork, tip = x + 4 * cell + 1.2, 34.5, BOX_X - 0.8
    stem_mid = (stem_x0 + fork) / 2
    y1, y2 = MID - 1.0 - BOX_H, MID + 1.0
    note_y = y2 + BOX_H + 3.4
    items = [
        text("panel_label_A", 2.0, 4.0, "A", T70, "start", bold=True, colour="#000000"),
        text("A_V_lbl", x + 2 * cell, y - 1.8, "V = WH", T70, bold=True),
        group("data_A_V", [tile_grid("A_V_mat", norm_colours_relmax(V), x, y, cell)]),
        group("A_branch", [
            path("A_stem", f"M {stem_x0:.3f},{MID:.3f} H {fork:.3f}", ARROW, ARROW_W),
            arrow("A_to_unif", [(fork, MID), (tip, y1 + BOX_H / 2)]),
            arrow("A_to_expr", [(fork, MID), (tip, y2 + BOX_H / 2)]),
        ]),
        text("A_scale_lbl1", stem_mid, MID - 8.2, "Positive diagonal", T58, colour=MUTED),
        equation("A_scale_lbl2", stem_mid, MID - 5.5, ["scalings: ", ("D", "a", ""), ", ", ("D", "b", "")],
                 T58, bold=False, colour=MUTED),
        equation("A_scale_eq", stem_mid, MID - 1.7, ["Ṽ = ", ("D", "a", ""), " V ", ("D", "b", "")]),
        *sums_box("A_unif", y1, V_unif, rmax, cmax, "Uniform sums",
                  [VSS, " = (m/n) ", VFS], "constant scalar relation"),
        *sums_box("A_expr", y2, V, rmax, cmax, "Expression sums",
                  [("D", "r", ""), " ", VSS, " = ", VFS, " ", ("D", "c", "")], "generally no scalar relation"),
        text("A_def1", BOX_X + BOX_W / 2, note_y, "**r**: row sums of Ṽ;  **c**: column sums of Ṽ", T58, colour=MUTED),
        equation("A_def2", BOX_X + BOX_W / 2, note_y + 3.4,
                 [VSS, " = ", ("D", "r", "−1"), " Ṽ;   ", VFS, " = Ṽ ", ("D", "c", "−1")],
                 T58, bold=False, colour=MUTED),
    ]
    return layer("layer_panelA", "Panel A", items)


def panel_b():
    h = 21.0
    y0 = MID - h / 2
    x1, w1, x2, w2 = 17.0, 37.0, 61.0, 25.0
    Dr, Dc = ("D", "r", "−1/2"), ("D", "c", "−1/2")
    items = [
        text("panel_label_B", 2.0, 4.0, "B", T70, "start", bold=True, colour="#000000"),
        text("B_in_lbl1", 8.5, MID - 4.2, "either", T58, colour=MUTED),
        text("B_in_lbl2", 8.5, MID - 1.6, "scaling", T58, colour=MUTED),
        arrow("B_in", [(2.0, MID), (x1 - 1.0, MID)]),
        rect("B_svd_box", x1, y0, w1, h, BOX_FILL, BOX_STROKE, LINE, rx=1.0),
        text("B_svd_title", x1 + w1 / 2, y0 + 5.4, "Marginal-weighted SVD", T70, bold=True),
        equation("B_svd_eq", x1 + w1 / 2, y0 + 14.2, [Dr, " Ṽ ", Dc, " = ", ("S", "", "T"), " Σ R"]),
        arrow("B_mid", [(x1 + w1 + 1.0, MID), (x2 - 1.0, MID)]),
        rect("B_proj_box", x2, y0, w2, h, BOX_FILL, BOX_STROKE, LINE, rx=1.0),
        text("B_proj_title", x2 + w2 / 2, y0 + 5.4, "Projections", T70, bold=True),
        equation("B_proj_phi", x2 + w2 / 2, y0 + 11.6, ["Φ = S ", Dr]),
        equation("B_proj_psi", x2 + w2 / 2, y0 + 17.2, ["Ψ = R ", Dc]),
    ]
    return layer("layer_panelB", "Panel B", items)


def write(name, width, title, content):
    out = HERE / f"{name}.svg"
    if out.exists() and "--overwrite" not in sys.argv:
        raise SystemExit(f"Refusing to overwrite {out}; pass --overwrite to discard hand edits.")
    out.write_text(f"""<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<svg id="{name}" version="1.1" width="{width}mm" height="{HEIGHT}mm" viewBox="0 0 {width} {HEIGHT}"
   xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape"
   xmlns:sodipodi="http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd"
   xmlns="http://www.w3.org/2000/svg">
<title id="{name}_title">{title}</title>
<sodipodi:namedview id="{name}_view" inkscape:document-units="mm" pagecolor="#ffffff" inkscape:pageopacity="1"/>
<rect id="canvas_bg" x="0" y="0" width="{width}" height="{HEIGHT}" style="fill:#ffffff;stroke:none"/>
{content}
</svg>
""")
    print("Wrote", out)


if __name__ == "__main__":
    write("figure2_A_simple", 92.0, "Figure 2A: uniform and expression sums", panel_a())
    write("figure2_B_simple", 88.0, "Figure 2B: marginal-weighted SVD gives both projections", panel_b())
