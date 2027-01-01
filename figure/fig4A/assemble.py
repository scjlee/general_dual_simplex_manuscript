#!/usr/bin/env python3
"""Turn the raw plot (out/figures/fig4A/svg/raw.svg, from render_plots.R) into an editable figure: mm units, one Inkscape layer per panel, named groups.
Run from the repository root.
  python3 -B figure/fig4A/assemble.py NEW.svg             writes a new file; stops if it exists
  python3 -B figure/fig4A/assemble.py --refresh ID [ID..]  replaces only these data groups in figure4A.svg; all hand edits elsewhere stay"""
import re, sys
from pathlib import Path
import xml.etree.ElementTree as ET

RAW, MASTER = Path("out/figures/fig4A/svg/raw.svg"), Path("figure/fig4A/figure4A.svg")
SVG, INK, XL = "http://www.w3.org/2000/svg", "http://www.inkscape.org/namespaces/inkscape", "http://www.w3.org/1999/xlink"
SOD = "http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd"
for prefix, uri in (("", SVG), ("inkscape", INK), ("xlink", XL), ("sodipodi", SOD)): ET.register_namespace(prefix, uri)
MM, W, H = 25.4 / 72, 180, 138
# panel, group, left, upper, right and lower edge in mm; the first region that holds the center of an element is used
REGIONS = [("A", "proportions", 0, 0, 113, 46), ("A", "genes", 113, 0, 180, 46), ("B", "variance", 0, 46, 80.5, 94), ("C", "key", 80.5, 89.8, 180, 94), ("C", "rare", 80.5, 46, 133, 89.8), ("C", "abundant", 133, 46, 180, 89.8), ("D", "error", 0, 94, 180, 138)]
NOTES = {"B": (51.5, "Bars, mean; points, DS1–DS4"), "C": (144.5, "Thin lines, DS1–DS4; thick, mean"), "D": (48.5, "11 cell types (without cancer) in 4 datasets; numbers, medians; dashed, shuffled samples")}
HEADS = {"A": (1.5, 4.2, "Real RNA mixtures with known proportions (DREAM)"), "B": (1.5, 50.2, "The marginals weight different genes"), "C": (84.5, 50.2, "Which filter helps depends on the marginals"), "D": (1.5, 97.6, "Deconvolution error by gene set")}
q = lambda t: f"{{{SVG}}}{t}"
num = lambda v: f"{v:.3f}".rstrip("0").rstrip(".") if abs(v) > 5e-4 else "0"


def style_of(e): return dict((k.strip(), v.strip()) for k, v in (p.split(":", 1) for p in e.get("style", "").split(";") if ":" in p))


def convert(e):
    """one drawn element of the raw file -> (element in mm, center x, center y), or None if it is an empty background"""
    kind, s, a = e.tag.split("}")[1], style_of(e), {}
    g = lambda k: float(e.get(k, 0)) * MM
    if kind == "rect":
        x, y, w, h = g("x"), g("y"), g("width"), g("height"); c = (x + w / 2, y + h / 2)
        if s.get("fill", "none").upper() in ("#FFFFFF", "NONE") and s.get("stroke", "none").upper() in ("#FFFFFF", "NONE"): return None
        a = dict(x=x, y=y, width=w, height=h)
    elif kind == "circle": a = dict(cx=g("cx"), cy=g("cy"), r=g("r")); c = (a["cx"], a["cy"])
    elif kind == "line": a = dict(x1=g("x1"), y1=g("y1"), x2=g("x2"), y2=g("y2")); c = ((a["x1"] + a["x2"]) / 2, (a["y1"] + a["y2"]) / 2)
    elif kind in ("polyline", "polygon"):
        p = [float(v) * MM for v in re.split(r"[ ,]+", e.get("points").strip())]; c = (sum(p[::2]) / (len(p) // 2), sum(p[1::2]) / (len(p) // 2))
        a = dict(points=" ".join(f"{num(x)},{num(y)}" for x, y in zip(p[::2], p[1::2])))
    elif kind == "image": a = dict(x=g("x"), y=g("y"), width=g("width"), height=g("height")); c = (a["x"] + a["width"] / 2, a["y"] + a["height"] / 2)
    elif kind == "text":
        t = e.get("transform")
        if t:
            x, y, r = map(float, re.fullmatch(r"translate\(([-\d.]+),([-\d.]+)\) rotate\(([-\d.]+)\)", t).groups()); x, y = x * MM, y * MM
            a = dict(x=x, y=y, transform=f"rotate({num(r)} {num(x)} {num(y)})")
        else: x, y = g("x"), g("y"); a = dict(x=x, y=y)
        c = (x + {"start": .5, "middle": 0, "end": -.5}[e.get("text-anchor", "start")] * (0 if t else 1), y)
    else: raise ValueError(kind)
    n = ET.Element(q(kind), {k: v if isinstance(v, str) else num(v) for k, v in a.items()})
    if kind == "image": n.set("preserveAspectRatio", "none"); n.set(f"{{{XL}}}href", e.get(f"{{{XL}}}href")); return n, *c
    if kind == "text":
        fill = s["fill"].lower(); size = float(s["font-size"].rstrip("px")) * MM
        n.set("font-size", num(size)); n.set("fill", fill)
        if e.get("text-anchor"): n.set("text-anchor", e.get("text-anchor"))
        if s.get("font-weight") == "bold": n.set("font-weight", "bold")
        if s.get("font-style") == "italic": n.set("font-style", "italic")
        if fill == "#202b3b":  # HALO of render_plots.R: white outline behind the letters
            for k, v in {"fill": "#202b3a", "stroke": "#ffffff", "stroke-width": num(size * .28), "stroke-linejoin": "round", "paint-order": "stroke"}.items(): n.set(k, v)
        n.text = e.text; return n, *c
    n.set("fill", s.get("fill", "none").lower()); stroke = s.get("stroke", "#000000").lower(); width = float(s.get("stroke-width", 0))
    if width == 0: stroke = "none"
    n.set("stroke", stroke)
    if stroke != "none":
        n.set("stroke-width", num(min(.6, max(.4, width)) * MM))  # house line weights, 0.4 to 0.6 pt
        for k in ("stroke-linecap", "stroke-linejoin", "stroke-dasharray"):
            if k in s: n.set(k, s[k] if k != "stroke-dasharray" else ",".join(num(float(v) * MM) for v in s[k].split(",")))
    for k in ("fill-opacity", "stroke-opacity"):
        if k in s: n.set(k, s[k])
    return n, *c


def build():
    groups = {f"data-panel{r[0]}-{r[1]}": [] for r in REGIONS}
    def walk(e):
        for child in e:
            tag = child.tag.split("}")[1]
            if tag == "defs" or child.get("width") == "100%": continue
            if tag == "g": walk(child); continue
            done = convert(child)
            if done is None: continue
            n, x, y = done
            key = next(f"data-panel{p}-{g}" for p, g, x0, y0, x1, y1 in REGIONS if x0 <= x <= x1 and y0 <= y <= y1); groups[key].append(n)
    walk(ET.parse(RAW).getroot()); assert all(groups.values()), [k for k, v in groups.items() if not v]
    out = {}
    for key, items in groups.items():
        out[key] = g = ET.Element(q("g"), {"id": key, f"{{{INK}}}label": key.split("-", 2)[2] if key.count("-") > 1 else key}); count = {}
        for n in items:
            kind = n.tag.split("}")[1]; count[kind] = count.get(kind, 0) + 1; n.set("id", f"{key[5:]}-{kind}-{count[kind]}"); g.append(n)
    return out


def write(root, path): ET.indent(root, " "); ET.ElementTree(root).write(path, encoding="utf-8", xml_declaration=True)


groups = build()
if sys.argv[1] == "--refresh":
    root = ET.parse(MASTER).getroot(); old = {e.get("id"): e for e in root.iter(q("g"))}
    for key in sys.argv[2:]: old[key][:] = list(groups[key])
    write(root, MASTER)
else:
    path = Path(sys.argv[1])
    if path.exists(): sys.exit(f"{path} exists; pass another path or use --refresh")
    root = ET.Element(q("svg"), {"id": "figure4A", "width": f"{W}mm", "height": f"{H}mm", "viewBox": f"0 0 {W} {H}", "font-family": "Liberation Sans, Arial, sans-serif"})
    ET.SubElement(root, f"{{{SOD}}}namedview", {"id": "figure4A-view", f"{{{INK}}}document-units": "mm"})
    page = ET.SubElement(root, q("g"), {"id": "layer-background", f"{{{INK}}}groupmode": "layer", f"{{{INK}}}label": "Page", f"{{{SOD}}}insensitive": "true"})
    ET.SubElement(page, q("rect"), {"id": "page-white", "width": str(W), "height": str(H), "fill": "#ffffff"})
    for p in "ABCD":
        layer = ET.SubElement(root, q("g"), {"id": f"Panel_{p}", f"{{{INK}}}groupmode": "layer", f"{{{INK}}}label": f"Panel {p}"}); x, y, title = HEADS[p]
        for id_, x_, s in ((f"panel-letter-{p}", x, p), (f"panel-heading-{p}", x + 3.8, title)):
            ET.SubElement(layer, q("text"), {"id": id_, "x": num(x_), "y": num(y), "font-size": num(7 * MM), "font-weight": "bold", "fill": "#202b3a"}).text = s
        if p in NOTES: ET.SubElement(layer, q("text"), {"id": f"panel-note-{p}", "x": num(NOTES[p][0]), "y": num(y), "font-size": num(5.5 * MM), "fill": "#555555"}).text = NOTES[p][1]
        for key, g in groups.items():
            if key.startswith(f"data-panel{p}-"): layer.append(g)
    write(root, path)
