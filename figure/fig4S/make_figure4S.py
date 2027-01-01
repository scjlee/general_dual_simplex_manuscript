"""First draft of figure4S.svg from data/*.csv (180 mm wide, mm units, editable text).
Run from the manuscript root. figure4S.svg is the master once edited by hand: this script never overwrites it."""
import csv, os, sys
from xml.sax.saxutils import escape
D = "figure/fig4S/"; OUT = sys.argv[1] if len(sys.argv) > 1 else D + "figure4S.svg"
if os.path.exists(OUT): sys.exit(OUT + " exists; pass another output path")
os.makedirs(os.path.dirname(OUT) or ".", exist_ok=True)
rd = lambda f: list(csv.DictReader(open(D + "data/" + f)))
points, corners, nearest = rd("points.csv"), rd("corners.csv"), rd("nearest.csv")
W, H = 180, 96
PT = 25.4 / 72; INK, GREY = "#202b3a", "#555555"
ST = dict(task=dict(text="#804b13", line="#a85f12", fill="#fbeed3"), performer=dict(text="#205677", line="#2a78a8", fill="#dcedf9"))  # as in Figure 4
o = []; add = o.append

def text(x, y, s, size=5.5, fill=INK, anchor="start", bold=False, id=None, rot=None):
    """'|_2|' in s sets a subscript"""
    t = f' transform="rotate({rot} {x:.3f} {y:.3f})"' if rot else ""
    i = f' id="{id}"' if id else ""
    b = ' font-weight="bold"' if bold else ""
    out, low = [], False
    for part in s.split("|"):
        sub = part.startswith("_"); shift = (.22 if sub else 0) - (.22 if low else 0); low = sub
        out.append(f'<tspan dy="{shift*size*PT:.3f}" font-size="{size*PT*(.8 if sub else 1):.3f}">{escape(part[1:] if sub else part)}</tspan>')
    add(f'<text{i} x="{x:.3f}" y="{y:.3f}" font-size="{size*PT:.3f}" fill="{fill}" text-anchor="{anchor}"{b}{t}>{"".join(out) if "|" in s else escape(s)}</text>')
def line(x1, y1, x2, y2, c=INK, w=.5, extra=""): add(f'<line x1="{x1:.3f}" y1="{y1:.3f}" x2="{x2:.3f}" y2="{y2:.3f}" stroke="{c}" stroke-width="{w*PT:.3f}"{extra}/>')
def mark(which, x, y, r, fill, stroke="none", w=.6):
    s = f'fill="{fill}" stroke="{stroke}" stroke-width="{w*PT:.3f}"'
    if which == "task": add(f'<circle cx="{x:.3f}" cy="{y:.3f}" r="{r:.3f}" {s}/>')
    else: q = r * .9; add(f'<rect x="{x-q:.3f}" y="{y-q:.3f}" width="{2*q:.3f}" height="{2*q:.3f}" {s}/>')
def group(id, layer=None): add(f'<g id="{id}"' + (f' inkscape:groupmode="layer" inkscape:label="{layer}"' if layer else "") + ">")
def end(): add("</g>")
minus = lambda s: s.replace("-", "\u2212")

U, YC = 15, 55.5                                       # mm per coordinate unit (same in all maps); y of the origin
XL, XR, YB, YT = -1.6, 2.35, -1.5, 2.35                  # axis limits
HEAD = dict(A=("Asymmetric map, performers rescaled", "Tasks principal, performers standard coordinates"),
            B=("Asymmetric map, tasks rescaled", "Performers principal, tasks standard coordinates"))
# Label positions in map coordinates (x, y, anchor, leader line), set by eye
LAB = dict(
    A={"Laundry": (-1.27, -1.06, "middle", 1), "Main meal": (-.55, -1.08, "start", 1), "Dinner": (-1.0, .06, "end", 1), "Driving": (.74, -.53, "middle", 0),
       "Repairs": (1.68, -1.02, "start", 0), "Finances": (.95, .90, "start", 1), "Holidays": (.38, 1.30, "start", 0),
       "Wife": (-1.2, -.42, "end", 0), "Alternating": (-.2, -.32, "middle", 0), "Husband": (1.68, -.81, "start", 0), "Jointly": (.36, 1.60, "start", 0)},
    B={"Laundry": (-1.25, -1.17, "middle", 1), "Main meal": (-.85, -1.27, "start", 1), "Dinner": (-1.1, -.33, "end", 1), "Driving": (.94, -.86, "middle", 0),
       "Repairs": (2.05, -1.16, "middle", 0), "Finances": (1.0, .95, "start", 1), "Holidays": (.48, 2.11, "start", 0),
       "Wife": (-1.05, .03, "end", 1), "Alternating": (-.1, -.16, "middle", 0), "Husband": (1.6, -.45, "start", 1), "Jointly": (.28, 1.08, "start", 0)})
NUM = dict(  # corner numbers: centre x, baseline y
    A=dict(task={1: (-.86, -.76), 2: (1.20, -1.07), 3: (-.07, 1.29)}, performer={1: (-1.00, -.76), 2: (1.50, -1.21), 3: (.21, 1.68)}),
    B=dict(task={1: (-1.42, -.95), 2: (1.62, -1.43), 3: (.12, 2.07)}, performer={1: (-.52, -.32), 2: (1.27, -.76), 3: (.154, .755)}))

for m, x0 in (("A", 41), ("B", 131)):
    X, Y = (lambda v: x0 + v*U), (lambda v: YC - v*U)
    l, r, b, t = X(XL), X(XR), Y(YB), Y(YT); left = l - 7
    group(f"Panel_{m}", f"Panel {m}")
    text(left, 5, m, 7, bold=True, id=f"panel-letter-{m}"); text(left + 4, 5, HEAD[m][0], 7, bold=True, id=f"panel-heading-{m}")
    text(left + 4, 8.6, HEAD[m][1], 5.5, GREY, id=f"{m}-coordinates")
    near = {n["performer"]: n["task"] for n in nearest if n["map"] == m}
    group(f"{m}-nearest"); text(left + 4, 12.2, "Nearest plotted task to", 5.5, GREY)
    for k, q in enumerate(("Wife", "Husband", "Jointly")): text(left + 27, 12.2 + 2.6*k, f"{q}: {near[q]}", 5.5)
    end()
    group(f"{m}-axes"); line(X(0), b, X(0), t, "#d5d9de", .4); line(l, Y(0), r, Y(0), "#d5d9de", .4); line(l, b, r, b); line(l, b, l, t)
    for v in (-1, 0, 1, 2):
        line(X(v), b, X(v), b + .7); text(X(v), b + 2.7, minus(str(v)), 5, GREY, "middle"); line(l - .7, Y(v), l, Y(v)); text(l - 1.1, Y(v) + .65, minus(str(v)), 5, GREY, "end")
    text((l + r)/2, b + 5.8, "CA axis 1 (49% of inertia)", 5.5, anchor="middle"); text(l - 4, (b + t)/2, "CA axis 2 (40%)", 5.5, anchor="middle", rot=-90); end()
    cs = {s: {int(c["corner"]): (X(float(c["x"])), Y(float(c["y"]))) for c in corners if c["map"] == m and c["set"] == s} for s in ST}
    group(f"{m}-triangles")
    for s in ST: add(f'<polygon id="{m}-triangle-{s}" points="{" ".join(f"{a:.3f},{c:.3f}" for a, c in cs[s].values())}" fill="{ST[s]["fill"]}" fill-opacity=".45" stroke="{ST[s]["line"]}" stroke-width="{.5*PT:.3f}" stroke-dasharray="1 .7"/>')
    for s, size in (("task", .95), ("performer", 1.2)):   # hide the triangle edges inside the corner symbols
        for k in (1, 2, 3): mark(s, *cs[s][k], size, "#ffffff")
    end(); group(f"{m}-points")
    for p in (q for q in points if q["map"] == m):
        s, x, y = p["set"], X(float(p["x"])), Y(float(p["y"]))
        if p["id"] in LAB[m]:
            lx, ly, an, lead = LAB[m][p["id"]]; lx, ly = X(lx), Y(ly)
            if lead: line(x, y, lx + dict(start=-.4, end=.4, middle=0)[an], ly - (.65 if an != "middle" else 1.6), "#758090", .4)
            text(lx, ly, p["id"], 5, ST[s]["text"], an)
        mark(s, x, y, .55, ST[s]["line"])
    end(); group(f"{m}-corners")                          # open outlines above the points, so that both stay visible
    for s, size in (("task", .95), ("performer", 1.2)):
        for k in (1, 2, 3): mark(s, *cs[s][k], size, "none", ST[s]["line"])
    end(); group(f"{m}-component-numbers")
    for s in ST:
        for k, (a, c) in NUM[m][s].items(): text(X(a), Y(c), str(k), 5.5, ST[s]["text"], "middle", True)
    end(); end()

group("Legend", "Legend"); y = 92; x = 7.5
for s, name in (("task", "Task"), ("performer", "Performer")): mark(s, x, y, .55, ST[s]["line"]); text(x + 1.6, y + .7, name, 5.5); x += 11 if s == "task" else 18
for s, name in (("task", "GDS corner, tasks"), ("performer", "GDS corner, performers")): mark(s, x, y, .95 if s == "task" else 1.2, "none", ST[s]["line"]); text(x + 2, y + .7, name, 5.5); x += 25 if s == "task" else 30
text(x, y + .7, "1, 2, 3", 5.5, bold=True); text(x + 6.5, y + .7, "Same number: same GDS component; each point keeps its corner weights in both maps", 5.5); end()
open(OUT, "w").write(f'''<?xml version="1.0" encoding="UTF-8"?>
<svg xmlns="http://www.w3.org/2000/svg" xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape" width="{W}mm" height="{H}mm" viewBox="0 0 {W} {H}" font-family="Liberation Sans, Arial, sans-serif">
<rect id="page-background" width="{W}" height="{H}" fill="#ffffff"/>
''' + "\n".join(o) + "\n</svg>\n")
