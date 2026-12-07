#!/usr/bin/env python3
"""Initialize and refresh the two editable Figure 1 layouts."""
import argparse
import csv
from pathlib import Path
import re
import sys
import xml.etree.ElementTree as ET

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
from assemble_layout import SOD, find, import_art, tag

INK = "{http://www.inkscape.org/namespaces/inkscape}"
FONT = "Liberation Sans,Arial,sans-serif"
RULE = "0.176389"  # 0.5 pt in millimetres
PT_TO_MM = 25.4 / 72
HEADINGS = {
    "B": "Deconvolution error",
    "C": "Subspace projection error",
}


def add(parent, kind, name, **attrs):
    return ET.SubElement(parent, tag(kind), {"id": name, **attrs})


def label(parent, name, x, y, value, *, size=6, bold=False, center=False):
    node = add(parent, "text", name, x=str(x), y=str(y), fill="#161616", **{
        "font-family": FONT, "font-size": str(size * PT_TO_MM),
        "font-weight": "bold" if bold else "normal",
        "text-anchor": "middle" if center else "start",
    })
    node.text = value


def rectangle(parent, name, x, y, width, height, fill="none", *, rounded=False, dashed=False):
    node = add(parent, "rect", name, x=str(x), y=str(y), width=str(width),
               height=str(height), fill=fill, stroke="#444",
               **{"stroke-width": RULE})
    if rounded:
        node.set("rx", "0.7")
    if dashed:
        node.set("stroke-dasharray", "0.8,0.55")


def arrow(parent, name, left, right, y):
    add(parent, "line", f"{name}-shaft", x1=str(left), x2=str(right - 1.3),
        y1=str(y), y2=str(y), stroke="#333", **{"stroke-width": RULE})
    add(parent, "polygon", f"{name}-tip",
        points=f"{right-1.5},{y-0.75} {right},{y} {right-1.5},{y+0.75}", fill="#333")


def matrix(parent, name, title, center, values, colors):
    tile = 1.7
    y = 12.55
    width = tile * len(values[0])
    left = center - width / 2
    label(parent, f"{name}-label", center, 11.35, title, center=True)
    group = add(parent, "g", name)
    for row, values_row in enumerate(values):
        for column, value in enumerate(values_row):
            add(group, "rect", f"{name}-r{row+1}-c{column+1}",
                x=f"{left + column * tile:.2f}", y=f"{y + row * tile:.2f}",
                width=str(tile), height=str(tile), fill=colors[value],
                stroke="white", **{"stroke-width": "0.141111"})
    rectangle(group, f"{name}-border", left, y, width, tile * len(values))


def workflow(parent):
    orange = ["#f6dfcc", "#edba91", "#e4985c", "#d55e00"]
    blue = ["#e0eef6", "#a0cadf", "#4095c5", "#0072b2"]
    signal = ["#e9bf4a", "#9ba747", "#44a587", "#238d86", "#177c90"]
    grey = ["#ededed", "#c7c7c7", "#999999", "#656565", "#424242"]
    w = [[2, 1, 0], [3, 0, 1], [1, 2, 0], [2, 2, 0], [0, 1, 3], [0, 0, 3]]
    h = [[0, 2, 3, 1, 3], [2, 1, 0, 1, 0], [2, 3, 1, 0, 2]]
    v_true = [[3, 2, 1, 3, 2], [1, 0, 1, 1, 0], [3, 3, 4, 3, 4],
              [3, 3, 3, 3, 3], [2, 3, 3, 2, 2], [1, 2, 3, 2, 4]]
    noise = [[2, 0, 2, 1, 3], [1, 4, 1, 2, 2], [0, 2, 0, 3, 2],
             [0, 3, 3, 0, 3], [3, 1, 4, 2, 2], [4, 2, 2, 4, 0]]
    v = [[min(4, max(0, entry + n - 2)) for entry, n in zip(row, noise_row)]
         for row, noise_row in zip(v_true, noise)]

    for name, title, left, width in (
        ("signal-generation", "Signal generation", 2, 49),
        ("perturbation", "Perturbation", 53, 38),
        ("estimate", "Estimate", 140, 38),
    ):
        rectangle(parent, f"{name}-band", left, 4.5, width, 3.3, "#f1f1f1", rounded=True)
        label(parent, f"{name}-title", left + width / 2, 6.9, title, bold=True, center=True)
    rectangle(parent, "factors-frame", 2, 8.6, 31.5, 15.8, rounded=True, dashed=True)
    rectangle(parent, "estimate-frame", 140, 8.6, 38, 15.8, rounded=True, dashed=True)
    rectangle(parent, "method-box", 103, 8.6, 25, 15.8, "#f1f1f1", rounded=True)
    label(parent, "method-name", 115.5, 15.9, "DualSimplex", size=7, bold=True, center=True)
    label(parent, "method-description", 115.5, 19, "method", center=True)

    matrix(parent, "W", "W (profiles)", 8.5, w, orange)
    matrix(parent, "H", "H (proportions)", 25, h, blue)
    matrix(parent, "true-signal", "V* (true signal)", 44, v_true, signal)
    matrix(parent, "noise", "ε (noise)", 61, noise, grey)
    matrix(parent, "observed", "V (observed data)", 82, v, signal)
    w_hat = [row[:] for row in w]
    h_hat = [row[:] for row in h]
    w_hat[3][0] = 1
    h_hat[1][3] = 2
    matrix(parent, "W-hat", "Ŵ", 149, w_hat, orange)
    matrix(parent, "H-hat", "Ĥ", 169, h_hat, blue)

    for name, value, x in (
        ("multiply", "×", 15.9), ("add-noise", "+", 52),
        ("equality", "=", 71.5), ("multiply-estimates", "×", 157.9),
    ):
        label(parent, name, x, 17.15, value, size=7, bold=True, center=True)
    arrow(parent, "generate-signal", 34.35, 38.3, 16.5)
    arrow(parent, "into-method", 91.5, 101.5, 16.5)
    arrow(parent, "into-estimate", 129.5, 138.5, 16.5)


def layer(root, letter):
    return add(root, "g", f"layer-panel{letter}", **{
        f"{INK}groupmode": "layer", f"{INK}label": f"Panel {letter}",
    })


def initialize(layout, slots):
    height = 191 if layout == "long" else 151
    root = ET.Element(tag("svg"), {
        "id": "figure1", "width": "180mm", "height": f"{height}mm",
        "viewBox": f"0 0 180 {height}",
    })
    add(root, "title", "figure1-title").text = "Figure 1 — noise perturbation experiments"
    ET.SubElement(root, f"{{{SOD}}}namedview", {
        "id": "figure1-view", f"{INK}document-units": "mm",
    })
    page = add(root, "g", "layer-background", **{
        f"{INK}groupmode": "layer", f"{INK}label": "Page", f"{{{SOD}}}insensitive": "true",
    })
    add(page, "rect", "page-white", x="0", y="0", width="180", height=str(height), fill="white")
    panel_a = layer(root, "A")
    label(panel_a, "panel-label-A", 2, 3.05, "A", size=8, bold=True)
    workflow(panel_a)

    for letter in "BCDEF":
        panel = layer(root, letter)
        panel_slots = [row for row in slots if row["panel"] == letter]
        first = panel_slots[0]
        x, y = float(first["x"]), float(first["y"]) - 1.5
        label(panel, f"panel-label-{letter}", x, y, letter, size=8, bold=True)
        if letter in HEADINGS:
            label(panel, f"panel-heading-{letter}", x + 5.5, y, HEADINGS[letter], size=7)
        for slot in panel_slots:
            add(panel, "g", f"data-panel{letter}-{slot['plot']}",
                transform=f"translate({slot['x']},{slot['y']}) scale({PT_TO_MM})")
    return ET.ElementTree(root)


def assemble(layout):
    with (HERE / "plot-slots.csv").open() as stream:
        slots = [row for row in csv.DictReader(stream) if row["layout"] in ("both", layout)]
    target = HERE / f"figure1-{layout}.svg"
    tree = ET.parse(target) if target.exists() else initialize(layout, slots)
    root = tree.getroot()
    primitives = {tag(t) for t in ("line", "polyline", "polygon", "path", "rect")}
    for slot in slots:
        key = f"panel{slot['panel']}-{slot['plot']}"
        path = HERE / slot["layout"] / f"panel{slot['panel']}/generated/{slot['plot']}.svg"
        plot = import_art(path, key)
        # svglite uses point coordinates. Keep line art within the house range.
        for element in plot.iter():
            style = element.get("style", "")
            if element.tag in primitives and style and "stroke: none" not in style:
                element.set("style", re.sub(r"stroke-width: ([0-9.]+)",
                    lambda match: f"stroke-width: {min(0.6, max(0.4, float(match[1])))}",
                    style))
        group = find(root, f"data-{key}")
        group[:] = [plot]
    tree.write(target, encoding="utf-8", xml_declaration=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--layout", choices=("long", "row"))
    layout_option = parser.parse_args().layout
    for layout in (layout_option,) if layout_option else ("long", "row"):
        assemble(layout)
