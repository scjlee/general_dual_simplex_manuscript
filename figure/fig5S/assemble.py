#!/usr/bin/env python3
"""Turn out/fig5_svg/raw_S.svg (from render_figure5S.R) into an editable figure: mm units, one Inkscape layer per panel, one named group per map.
Uses the functions of figure/fig5/assemble.py. Run from the repository root; writes a new file and stops if it exists:
  python3 -B figure/fig5S/assemble.py out/fig5_svg/figure5S_new.svg"""
import importlib.util, re, sys
from pathlib import Path
import xml.etree.ElementTree as ET

spec = importlib.util.spec_from_file_location("fig5", "figure/fig5/assemble.py"); fig5 = importlib.util.module_from_spec(spec); spec.loader.exec_module(fig5)
q, INK, RAW, W, H = fig5.q, fig5.INK, Path("out/fig5_svg/raw_S.svg"), 180, 200
MAPS = [["immune", "fibroblast"], ["muscle", "hpv"], ["nrf2", "c1", "c2", "c3"], ["c4", "c5", "c6", "technical"]]  # rows of the figure
TITLES = {"immune": "Immune", "fibroblast": "Fibroblast", "muscle": "Muscle", "hpv": "HPV-associated", "nrf2": "NRF2", "technical": "Technical", **{f"c{i}": f"C{i}" for i in range(1, 7)}}

items, heads = [], {}
def walk(e):
    for child in e:
        tag = child.tag.split("}")[1]
        if tag == "defs" or child.get("width") == "100%": continue
        if tag == "g": walk(child); continue
        done = fig5.convert(child)
        if done is None: continue
        if done[0].tag == q("text") and (m := re.fullmatch(r"([AB])\s{2,}(.+)", done[0].text)): heads[m[1]] = (done[0], m[2])
        else: items.append(done)
walk(ET.parse(RAW).getroot()); assert set(heads) == {"A", "B"}

tops = sorted(float(n.get("y")) for n, _, _ in items if n.tag == q("text") and n.text in TITLES.values()); rows = [tops[0], tops[2], tops[4], tops[8]]  # title lines of the four rows
key_top = min(y for n, _, y in items if n.tag == q("text") and n.text.startswith("Marker score per cell")) - 3
groups = {"data-panelA-cell-types": [], **{f"data-panelB-{m}": [] for r in MAPS for m in r}, "data-panelB-key": []}
for n, x, y in items:
    row = max(i for i, t in enumerate(rows) if y >= t - 3)
    if y >= key_top: key = "data-panelB-key"
    elif x < W / 2 and row < 2: key = "data-panelA-cell-types"
    else: key = f"data-panelB-{MAPS[row][int((x - (W / 2 if row < 2 else 0)) // (W / 4))]}"
    groups[key].append(n)
for r in MAPS:
    for m in r: assert TITLES[m] in [n.text for n in groups[f"data-panelB-{m}"]] and sum(n.tag == q("image") for n in groups[f"data-panelB-{m}"]) == 1, m

path = Path(sys.argv[1])
if path.exists(): sys.exit(f"{path} exists; pass another path")
root = ET.Element(q("svg"), {"id": "figure5S", "width": f"{W}mm", "height": f"{H}mm", "viewBox": f"0 0 {W} {H}", "font-family": "Liberation Sans, Arial, sans-serif"})
ET.SubElement(root, f"{{{fig5.SOD}}}namedview", {"id": "figure5S-view", f"{{{INK}}}document-units": "mm"})
page = ET.SubElement(root, q("g"), {"id": "layer-background", f"{{{INK}}}groupmode": "layer", f"{{{INK}}}label": "Page", f"{{{fig5.SOD}}}insensitive": "true"})
ET.SubElement(page, q("rect"), {"id": "page-white", "width": str(W), "height": str(H), "fill": "#ffffff"})
for p in "AB":
    layer = ET.SubElement(root, q("g"), {"id": f"Panel_{p}", f"{{{INK}}}groupmode": "layer", f"{{{INK}}}label": f"Panel {p}"}); n, title = heads[p]
    for id_, x, s in ((f"panel-letter-{p}", float(n.get("x")), p), (f"panel-heading-{p}", float(n.get("x")) + 3.8, title)):
        ET.SubElement(layer, q("text"), {**n.attrib, "id": id_, "x": fig5.num(x)}).text = s
    for key, members in groups.items():
        if not key.startswith(f"data-panel{p}-"): continue
        g = ET.SubElement(layer, q("g"), {"id": key, f"{{{INK}}}label": key.split("-", 2)[2]}); count = {}
        for n in members:
            kind = n.tag.split("}")[1]; count[kind] = count.get(kind, 0) + 1; n.set("id", f"{key[5:]}-{kind}-{count[kind]}"); g.append(n)
fig5.write(root, path)
