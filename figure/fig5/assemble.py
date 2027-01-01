#!/usr/bin/env python3
"""Turn the raw plot (out/figures/fig5/svg/raw.svg, from render_plots.R) into an editable figure: mm units, one Inkscape layer per panel, named groups.
Run from the repository root.
  python3 -B figure/fig5/assemble.py NEW.svg             writes a new file; stops if it exists
  python3 -B figure/fig5/assemble.py --refresh ID [ID..]  replaces only these data groups in figure5.svg; all hand edits elsewhere stay"""
import re, sys
from pathlib import Path
import xml.etree.ElementTree as ET
from PIL import ImageFont

sys.path.insert(0, "figure/shared")
from svg_plot import INK, SOD, convert, num, q, write  # noqa: E402

RAW, MASTER = Path("out/figures/fig5/svg/raw.svg"), Path("figure/fig5/figure5.svg")
W, H = 180, 185
FONT = ImageFont.truetype("LiberationSans-Regular.ttf", 1000)
# panel, group, right edge, lower edge in mm; the first region that holds the center of an element is used
REGIONS = [("A", "genes", 37, 61), ("A", "tumors", 75.2, 58.5), ("A", "tumors-key", 75.2, 63.2), ("B", "corners", 122.5, 63.2), ("B", "readouts", 180, 58.4), ("B", "readouts-key", 180, 63.2),
           ("C", "means", 72.5, 119), ("C", "means-key", 72.5, 124.6), ("D", "maps", 180, 119), ("D", "maps-key", 180, 124.6),
           ("E", "tumors", 34.4, 185), ("E", "samples", 72, 185), ("F", "readouts", 121.2, 185), ("F", "proteins", 180, 182), ("F", "proteins-key", 180, 185)]


def diamond_note(n):
    """'... ◆ ...': draw the diamond as a shape, because Arial and Helvetica lack the character"""
    size, x, y = float(n.get("font-size")), float(n.get("x")), float(n.get("y")); before, after = n.text.split("◆"); w = FONT.getlength(before.rstrip() + " ") / 1000 * size; r = size * .33
    n.text = before.rstrip(); cx, cy = x + w + r, y - size * .34
    d = ET.Element(q("polygon"), {"points": " ".join(f"{num(cx + i * r)},{num(cy + j * r)}" for i, j in ((0, 1), (1, 0), (0, -1), (-1, 0))), "fill": n.get("fill"), "stroke": "none"})
    t = ET.Element(q("text"), {**n.attrib, "x": num(x + w + 2 * r + size * .28)}); t.text = after.strip(); return [n, d, t]


def build():
    heads, groups = {}, {f"data-panel{p}-{g}": [] for p, g, _, _ in REGIONS}
    def walk(e):
        for child in e:
            tag = child.tag.split("}")[1]
            if tag == "defs" or child.get("width") == "100%": continue
            if tag == "g": walk(child); continue
            done = convert(child)
            if done is None: continue
            n, x, y = done
            if n.tag == q("text") and (m := re.fullmatch(r"([A-F])\s{2,}(.+)", n.text)): heads[m[1]] = (n, m[2]); continue
            top = 0 if y < 63.2 else 63.2 if y < 124.6 else 124.6; bottom = {0: 63.2, 63.2: 124.6, 124.6: 185.1}[top]
            key = next(f"data-panel{p}-{g}" for p, g, right, low in REGIONS if x <= right and y <= low and top < low <= bottom)
            groups[key] += diamond_note(n) if n.tag == q("text") and "◆" in n.text else [n]
    walk(ET.parse(RAW).getroot()); assert set(heads) == set("ABCDEF") and all(groups.values()), [k for k, v in groups.items() if not v]
    out = {}
    for key, items in groups.items():
        out[key] = g = ET.Element(q("g"), {"id": key, f"{{{INK}}}label": key.split("-", 2)[2] if key.count("-") > 1 else key}); count = {}
        for n in items:
            kind = n.tag.split("}")[1]; count[kind] = count.get(kind, 0) + 1; n.set("id", f"{key[5:]}-{kind}-{count[kind]}"); g.append(n)
    return heads, out


if __name__ == "__main__":
    heads, groups = build()
    if sys.argv[1] == "--refresh":
        root = ET.parse(MASTER).getroot(); old = {e.get("id"): e for e in root.iter(q("g"))}
        for key in sys.argv[2:]: old[key][:] = list(groups[key])
        write(root, MASTER)
    else:
        path = Path(sys.argv[1])
        if path.exists(): sys.exit(f"{path} exists; pass another path or use --refresh")
        root = ET.Element(q("svg"), {"id": "figure5", "width": f"{W}mm", "height": f"{H}mm", "viewBox": f"0 0 {W} {H}", "font-family": "Liberation Sans, Arial, sans-serif"})
        ET.SubElement(root, f"{{{SOD}}}namedview", {"id": "figure5-view", f"{{{INK}}}document-units": "mm"})
        page = ET.SubElement(root, q("g"), {"id": "layer-background", f"{{{INK}}}groupmode": "layer", f"{{{INK}}}label": "Page", f"{{{SOD}}}insensitive": "true"})
        ET.SubElement(page, q("rect"), {"id": "page-white", "width": str(W), "height": str(H), "fill": "#ffffff"})
        for p in "ABCDEF":
            layer = ET.SubElement(root, q("g"), {"id": f"Panel_{p}", f"{{{INK}}}groupmode": "layer", f"{{{INK}}}label": f"Panel {p}"}); n, title = heads[p]
            if p in "CE": n.set("x", heads["A"][0].get("x"))  # the headings of the left column start at the same position
            for id_, x, s in ((f"panel-letter-{p}", float(n.get("x")), p), (f"panel-heading-{p}", float(n.get("x")) + 3.8, title)):
                ET.SubElement(layer, q("text"), {**n.attrib, "id": id_, "x": num(x)}).text = s
            for key, g in groups.items():
                if key.startswith(f"data-panel{p}-"): layer.append(g)
        write(root, path)
