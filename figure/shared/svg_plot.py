"""Convert an svglite plot to elements in mm with house line weights, and write an SVG. Used by Figure 5 and Supplementary Figures X and X5.
Moved unchanged from figure/fig5/assemble.py on 2027-01-01."""
import re
import xml.etree.ElementTree as ET

SVG, INK, XL = "http://www.w3.org/2000/svg", "http://www.inkscape.org/namespaces/inkscape", "http://www.w3.org/1999/xlink"
SOD = "http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd"
for prefix, uri in (("", SVG), ("inkscape", INK), ("xlink", XL), ("sodipodi", SOD)): ET.register_namespace(prefix, uri)
MM = 25.4 / 72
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


def write(root, path): ET.indent(root, " "); ET.ElementTree(root).write(path, encoding="utf-8", xml_declaration=True)
