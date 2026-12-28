#!/usr/bin/env python3
"""Turn out/fig5_svg/raw_S2.svg (from render_figure5S2.R) into an editable figure: mm units, one Inkscape layer and one named group per panel.
Uses the functions of figure/fig5/assemble.py. Run from the repository root; writes a new file and stops if it exists:
  python3 -B figure/fig5S2/assemble.py out/fig5_svg/figure5S2_new.svg"""
import importlib.util, re, sys
from pathlib import Path
import xml.etree.ElementTree as ET

spec = importlib.util.spec_from_file_location("fig5", "figure/fig5/assemble.py"); fig5 = importlib.util.module_from_spec(spec); spec.loader.exec_module(fig5)
q, INK, RAW, W, H = fig5.q, fig5.INK, Path("out/fig5_svg/raw_S2.svg"), 180, 142
items, heads = [], {}
def walk(e):
    for child in e:
        tag = child.tag.split("}")[1]
        if tag == "defs" or child.get("width") == "100%": continue
        if tag == "g": walk(child); continue
        done = fig5.convert(child)
        if done is None: continue
        if done[0].tag == q("text") and (m := re.fullmatch(r"([ABC])\s{2,}(.+)", done[0].text)): heads[m[1]] = (done[0], m[2])
        else: items.append(done)
walk(ET.parse(RAW).getroot()); assert set(heads) == set("ABC")

row2 = float(heads["B"][0].get("y")) - 3; key_top = min(y for n, _, y in items if n.tag == q("text") and n.text.startswith("Spearman")) - 2
left_c = min(x for n, x, y in items if n.tag == q("text") and re.fullmatch(r".+ \([−\d.]+\)", n.text or "") and y > row2) - 12
groups = {"data-panelA-readouts": [], "data-panelB-readouts": [], "data-panelC-readouts": [], "data-key": []}
for n, x, y in items:
    key = "data-key" if y >= key_top else "data-panelA-readouts" if y < row2 else "data-panelC-readouts" if x > left_c else "data-panelB-readouts"
    groups[key].append(n)
cells = {k: sum(n.tag == q("rect") for n in g) for k, g in groups.items()}; print(cells)
assert cells["data-panelA-readouts"] == 12 * 18 and cells["data-panelB-readouts"] == cells["data-panelC-readouts"] == 12 * 11

path = Path(sys.argv[1])
if path.exists(): sys.exit(f"{path} exists; pass another path")
root = ET.Element(q("svg"), {"id": "figure5S2", "width": f"{W}mm", "height": f"{H}mm", "viewBox": f"0 0 {W} {H}", "font-family": "Liberation Sans, Arial, sans-serif"})
ET.SubElement(root, f"{{{fig5.SOD}}}namedview", {"id": "figure5S2-view", f"{{{INK}}}document-units": "mm"})
page = ET.SubElement(root, q("g"), {"id": "layer-background", f"{{{INK}}}groupmode": "layer", f"{{{INK}}}label": "Page", f"{{{fig5.SOD}}}insensitive": "true"})
ET.SubElement(page, q("rect"), {"id": "page-white", "width": str(W), "height": str(H), "fill": "#ffffff"})
def add(layer, key):
    g = ET.SubElement(layer, q("g"), {"id": key, f"{{{INK}}}label": key.split("-")[-1]}); count = {}
    for n in groups[key]:
        kind = n.tag.split("}")[1]; count[kind] = count.get(kind, 0) + 1; n.set("id", f"{key[5:]}-{kind}-{count[kind]}"); g.append(n)
for p in "ABC":
    layer = ET.SubElement(root, q("g"), {"id": f"Panel_{p}", f"{{{INK}}}groupmode": "layer", f"{{{INK}}}label": f"Panel {p}"}); n, title = heads[p]
    for id_, x, s in ((f"panel-letter-{p}", float(n.get("x")), p), (f"panel-heading-{p}", float(n.get("x")) + 3.8, title)):
        ET.SubElement(layer, q("text"), {**n.attrib, "id": id_, "x": fig5.num(x)}).text = s
    add(layer, f"data-panel{p}-readouts")
add(ET.SubElement(root, q("g"), {"id": "Key", f"{{{INK}}}groupmode": "layer", f"{{{INK}}}label": "Key"}), "data-key")
fig5.write(root, path)
