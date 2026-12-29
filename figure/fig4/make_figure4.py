"""Four-panel version of 2026-12-28 from data/*.csv (180 mm wide, mm units, editable text). It does not draw the current six-panel figure4.svg.
Run from the manuscript root. figure4.svg is the master once edited by hand: this script never overwrites it."""
import csv, os, sys
from xml.sax.saxutils import escape
D = "figure/fig4/"; OUT = sys.argv[1] if len(sys.argv) > 1 else D + "figure4.svg"
if os.path.exists(OUT): sys.exit(OUT + " exists; pass another output path")
rd = lambda f: list(csv.DictReader(open(D + "data/" + f)))
counts, coords, corners = rd("counts.csv"), rd("coordinates.csv"), rd("corners.csv")
W, H = 180, 174
PT = 25.4 / 72; INK, GREY = "#202b3a", "#555555"
ROW = dict(bar="#c98b49", text="#804b13", line="#a85f12", fill="#fbeed3"); COL = dict(bar="#5c9bc7", text="#205677", line="#2a78a8", fill="#dcedf9")
o = []; add = o.append
def text(x, y, s, size=5.5, fill=INK, anchor="start", bold=False, id=None, rot=None):
    t = f' transform="rotate({rot} {x:.3f} {y:.3f})"' if rot else ""
    i = f' id="{id}"' if id else ""
    body = "".join(f'<tspan font-size="{size*PT*.72:.3f}" dy="{size*PT*.22:.3f}">{escape(q[1:])}</tspan>' if q.startswith("_") else
                   f'<tspan{" dy=%s%.3f%s" % (chr(34), -size*PT*.22, chr(34)) if k and parts[k-1].startswith("_") else ""}>{escape(q)}</tspan>'
                   for k, q in enumerate(parts)) if len(parts := s.split("|")) > 1 else escape(s)
    add(f'<text{i} x="{x:.3f}" y="{y:.3f}" font-size="{size*PT:.3f}" fill="{fill}" text-anchor="{anchor}"{" font-weight=%sbold%s" % (chr(34), chr(34)) if bold else ""}{t}>{body}</text>')
def rect(x, y, w, h, fill): add(f'<rect x="{x:.3f}" y="{y:.3f}" width="{w:.3f}" height="{h:.3f}" fill="{fill}"/>')
def line(x1, y1, x2, y2, c=INK, w=.5, dash=""): add(f'<line x1="{x1:.3f}" y1="{y1:.3f}" x2="{x2:.3f}" y2="{y2:.3f}" stroke="{c}" stroke-width="{w*PT:.3f}"{dash}/>')
def circle(x, y, r, fill="none", stroke="none", w=.5): add(f'<circle cx="{x:.3f}" cy="{y:.3f}" r="{r}" fill="{fill}" stroke="{stroke}" stroke-width="{w*PT:.3f}"/>')
def layer(name): add(f'<g inkscape:groupmode="layer" inkscape:label="{name}" id="{name.replace(" ", "_")}">')
def group(id): add(f'<g id="{id}">')
def end(): add("</g>")
def mix(a, b, t): return "#" + "".join(f"{round(int(a[i:i+2],16)*(1-t)+int(b[i:i+2],16)*t):02x}" for i in (1, 3, 5))
def head(letter, x, y, s): text(x, y, letter, 7, bold=True, id=f"panel-letter-{letter}"); text(x + 5, y, s, 7, bold=True, id=f"panel-heading-{letter}")

tasks = [c["id"] for c in coords if c["set"] == "task"]; arr = [c["id"] for c in coords if c["set"] == "arrangement"]
S = {c["id"]: float(c["sum"]) for c in coords}
cw, rh, y0 = 9.2, 3.3, 24.0
grey = lambda v: mix("#f7f7f7", "#303030", min(v / 160, 1))
div = lambda v: mix("#f7f7f7", "#a3262a" if v > 0 else "#4a3a8c", min(abs(v) / 21, 1))
def matrix(id, x, key, color, fmt, dark):
    group(id)
    for c in counts:
        i, j, v = tasks.index(c["task"]), arr.index(c["arrangement"]), float(c[key])
        rect(x + j*cw, y0 + i*rh, cw - .25, rh - .25, color(v))
        text(x + j*cw + cw/2 - .12, y0 + i*rh + 2.2, fmt(v), 5, "#ffffff" if dark(v) else INK, "middle")
    for j, a in enumerate(arr): text(x + j*cw + cw/2 - .12, y0 + 13*rh + 2.3, a, 5, GREY, "middle")
    end()
minus = lambda s: s.replace("-", "\u2212")
xA, xE, xR = 20, 86, 137
layer("Panel A"); head("A", 2, 5, "Empirical marginals in a textbook CA example")
text(7, 8.4, "House task vs. performer, n = 1,744 counts; Kroonenberg & Lombardo (1999)", 5.5, GREY, id="A-source-note")
text(7, 11.2, "Empirical marginals (Fig. 3) are the masses of correspondence analysis (CA)", 5.5, GREY, id="A-ca-note")
for i, t in enumerate(tasks): text(xA - 1, y0 + i*rh + 2.2, t, 5, GREY, "end")
matrix("A-counts", xA, "count", grey, lambda v: f"{v:.0f}", lambda v: v > 100)
group("A-column-marginals"); text(xA + 2*cw, 14.6, "Column marginals (c)", 5.5, COL["text"], "middle")
for j, a in enumerate(arr):
    h = S[a] * 20; rect(xA + j*cw + 1.2, y0 - 1 - h, cw - 2.65, h, COL["bar"]); text(xA + j*cw + cw/2 - .12, y0 - 1.6 - h, f"{100*S[a]:.0f}%", 5, INK, "middle")
end(); group("A-row-marginals"); xb = xA + 4*cw + .8; text(xb, y0 - 1.2, "Row marginals (r)", 5.5, ROW["text"])
for i, t in enumerate(tasks):
    w = S[t] * 80; rect(xb, y0 + i*rh + .3, w, rh - .85, ROW["bar"]); text(xb + w + .6, y0 + i*rh + 2.2, f"{100*S[t]:.0f}%", 5)
end(); end()
layer("Panel B"); head("B", 80, 5, "CA analyzes standardized Pearson residuals")
text(85, 8.4, "Standardized Pearson residual = Pearson residual / √n", 5.5, GREY, id="B-residual-note")
for x, t, s in ((xE, "Expected if independent", "n × row marginal × column marginal"), (xR, "Pearson residual", "(observed − expected) / √expected")):
    text(x + 2*cw, y0 - 5.2, t, 6, bold=True, anchor="middle"); text(x + 2*cw, y0 - 2, s, 5.5, GREY, "middle")
matrix("B-expected", xE, "expected", grey, lambda v: f"{v:.0f}", lambda v: v > 100)
matrix("B-residual", xR, "residual", div, lambda v: minus(f"{v:.1f}"), lambda v: abs(v) > 14)
group("B-row-names")                                                       # shared by both matrices, centred between them
for i, t in enumerate(tasks): text((xE + 4*cw - .25 + xR)/2, y0 + i*rh + 2.2, t, 5, GREY, "middle")
end(); end()

layer("Panel C"); head("C", 2, 77, "Marginal-weighted Z separates independence from association")
def math(id, x, y, runs, anchor="middle", size=10):
    """runs: (string, kind, colour[, dx in mm]); kind is any of b(old), _ (subscript), ^ (superscript)"""
    out, shift = [], 0
    for s, k, c, *dx in runs:
        want = .26 if "_" in k else -.43 if "^" in k else 0
        out.append(f'<tspan dy="{(want - shift)*size*PT:.3f}" font-size="{size*PT*(.72 if want else 1):.3f}" fill="{c}"{f' dx="{dx[0]}"' if dx else ""}{" font-weight=%sbold%s" % (chr(34), chr(34)) if "b" in k else ""}>{s}</tspan>'); shift = want
    add(f'<text id="{id}" x="{x:.3f}" y="{y:.3f}" text-anchor="{anchor}">{"".join(out)}</text>')
yq, x1, x2, x3 = 85.4, 29, 84, 143                                       # equation baseline; centres of the three columns
math("C-svd", x1, yq, [("Z = S", "", INK), ("T", "^", INK), ("\u00a0Σ\u00a0R", "", INK)])
text((x1 + x2)/2 - 1, yq, "=", 10, anchor="middle"); text((x2 + x3)/2 - 1, yq, "+", 10, anchor="middle")
math("C-independence", x2, yq, [("√", "", INK), ("r", "b", INK), ("\u00a0√", "", INK), ("c", "b", INK), ("T", "^", INK)])
xs = x3 - 7.5; group("C-association"); text(xs, yq + .7, "∑", 14, anchor="middle"); text(xs, yq - 4.1, "k", 5.5, anchor="middle"); text(xs, yq + 4, "i = 2", 5.5, anchor="middle")
# S_i. and R_i. are rows, so the outer product is S_i.^T R_i.; dx puts the T above the subscript
math("C-association-term", xs + 3.6, yq, [("σ", "", INK), ("i", "_", INK), ("\u00a0S", "", INK), ("i", "_", INK), ("·", "_b", INK), ("T", "^", INK, -1.55), ("\u00a0R", "", INK), ("i", "_", INK), ("·", "_b", INK)], "start"); end()
for x, w, t, lines in ((x1, 18, "SVD on Z", ("S|_i·|\u00a0and R|_i·|\u00a0are rows i of S and R (Fig. 2B)",)),
                       (x2, 18, "Independence", ("Expected from the row and column marginals alone",)),
                       (x3, 24, "Association", ("Leading components of standardized Pearson residuals",))):
    line(x - w/2, yq + 5.4, x + w/2, yq + 5.4, "#758090", .5)
    text(x, yq + 8.4, t, 6, bold=True, anchor="middle")
    for k, l in enumerate(lines): text(x, yq + 11.3 + 2.8*k, l, 5.5, GREY, "middle")
group("C-coordinates")
for y, t, st, side, vec in ((103.4, "Coordinates of tasks", ROW, "r", "S"), (108.4, "Coordinates of performers", COL, "c", "R")):
    text(x1, y, t, 6, st["text"], "middle", True); text(x2, y, "1", 8, anchor="middle")
    math(f"C-coordinate-{side}", x3, y, [("σ", "", INK), ("i", "_", INK), ("\u00a0diag(√", "", INK), (side, "b", INK), (")", "", INK), ("−1", "^", INK),
         ("\u00a0" + vec, "", INK), ("i", "_", INK), ("·", "_b", INK), ("T", "^", INK, -1.24)], size=8)
text(x2, 112.4, "Coordinate 1 is constant: CA removes it, GDS keeps it", 5.5, GREY, "middle")
text(x3, 112.4, "Coordinates 2 to k are the principal coordinates of CA", 5.5, GREY, "middle"); end()
end()

U = 14; yc = 150                                                       # mm per coordinate unit; y of the origin
nT = {"Laundry": (0, 4, "middle"), "Main meal": (2.6, 4, "start"), "Dinner": (1.2, .3, "start"), "Breakfast": (1.2, .7, "start"), "Tidying": (-1.6, .7, "end"),
      "Dishes": (-2.6, -3.3, "end"), "Shopping": (0, 2.9, "middle"), "Official": (1.6, .7, "start"), "Driving": (0, -1.7, "middle"), "Finances": (0, 2.7, "middle"),
      "Insurance": (1.6, .7, "start"), "Repairs": (0, 2.7, "middle"), "Holidays": (1.9, .7, "start")}
LEAD = {"Main meal": (2.5, 3), "Dishes": (-2.4, -3.4)}                     # leader lines to labels outside the triangle
nA = {"Wife": (0, 3.1, "middle"), "Alternating": (0, -1.7, "middle"), "Husband": (0, 3.1, "middle"), "Jointly": (1.9, .7, "start")}
def cmap(id, x0, which, st, title):
    X, Y = (lambda v: x0 + v*U), (lambda v: yc - v*U); group(id)
    l, r, b, t = X(-1.6), X(1.85), Y(-1.2), Y(1.8)
    text((l + r)/2, t - 1.6, title, 6, st["text"], "middle", True)
    line(X(0), b, X(0), t, "#d5d9de", .4); line(l, Y(0), r, Y(0), "#d5d9de", .4)
    line(l, b, r, b); line(l, b, l, t)
    for v in (-1, 0, 1):
        line(X(v), b, X(v), b + .7); text(X(v), b + 2.7, minus(str(v)), 5, GREY, "middle"); line(l - .7, Y(v), l, Y(v)); text(l - 1.1, Y(v) + .65, minus(str(v)), 5, GREY, "end")
    text((l + r)/2, b + 5.6, "GDS coordinate 2 = CA axis 1 (49% of inertia)", 5.5, INK, "middle"); text(l - 3.6, (b + t)/2, "GDS coordinate 3 = CA axis 2 (40%)", 5.5, INK, "middle", rot=-90)
    pts = [c for c in coords if c["set"] == which]; cs = [(float(c["x"]), float(c["y"])) for c in corners if c["set"] == which]
    add(f'<polygon id="{id}-triangle" points="{" ".join(f"{X(a):.3f},{Y(c):.3f}" for a, c in cs)}" fill="{st["fill"]}" fill-opacity=".8" stroke="{INK}" stroke-width="{.6*PT:.3f}" stroke-dasharray="1 .7"/>')
    for c in pts:
        dx, dy, an = (nT if which == "task" else nA)[c["id"]]
        text(X(float(c["gds2"])) + dx, Y(float(c["gds3"])) + dy, c["id"], 5, GREY, an)
        if c["id"] in LEAD: a, q = X(float(c["gds2"])), Y(float(c["gds3"])); line(a, q, a + LEAD[c["id"]][0], q + LEAD[c["id"]][1], "#8a8f96", .4)
    for k, (a, c) in enumerate(cs):
        circle(X(a), Y(c), .65, "#ffffff", st["line"], .6); ox, oy = ((-1.7, -1.1), (.5, -1.6), (-1.6, -.9))[k]
        if which == "task" and k == 0: ox, oy = -2.3, .3
        text(X(a) + ox, Y(c) + oy, str(k + 1), 6.5, st["text"], "middle", True)
    for c in pts: circle(X(float(c["gds2"])), Y(float(c["gds3"])), .5, "#4d4d4d")      # data points stay above the fitted corners
    end()
layer("Panel D"); head("D", 2, 118.5, "GDS finds the corners of the CA map")
cmap("D-tasks", 59.4, "task", ROW, "Tasks"); cmap("D-performers", 133.4, "arrangement", COL, "Performers")
end()
open(OUT, "w").write(f'''<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape" width="{W}mm" height="{H}mm" viewBox="0 0 {W} {H}" font-family="Liberation Sans, Arial, sans-serif">
<rect id="page-background" width="{W}" height="{H}" fill="#ffffff"/>
''' + "\n".join(o) + "\n</svg>\n")
