#!/usr/bin/env python3
"""Build the alternate layout and refresh its named plot groups."""
import argparse
import csv
from copy import deepcopy
from pathlib import Path
import re
import sys
import xml.etree.ElementTree as ET

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
from assemble_figure1 import MASTER as SOURCE, PT, import_art, tag, text

MASTER = HERE.parents[1] / "figure1.svg"
SLOTS = HERE / "plot-slots.csv"

def slots():
    with SLOTS.open() as stream:
        return list(csv.DictReader(stream))

def find(parent, id_):
    return parent.find(f".//*[@id='{id_}']")

def rebuild_flowchart(art):
    lower = find(art, "schematic-panelA")
    content = find(lower, "schematicA-schematicA-content")
    old_flow = find(content, "schematicA-layer_pipeline")
    content.remove(old_flow)
    estimates = find(art, "schematicA-estimates")
    art.remove(estimates)
    art.attrib.pop("transform")
    lower.set("transform", "translate(-0.65,15.55) scale(1.13,1.04) translate(2,0.16) scale(0.64)")

    for key in ("layer_sample", "title_sample"):
        element = find(lower, "schematicA-" + key)
        element.set("transform", ("translate(4,0) " + element.get("transform", "")).strip())
    find(lower, "schematicA-link_double_arrow").set("d", "m 47.425,21.9 h 34.85")
    for key in ("link_label", "link_label_line1"):
        label = find(lower, "schematicA-" + key)
        label.set("x", str(float(label.get("x")) + 2))

    flow = ET.SubElement(art, tag("g"), {"id": "schematicA-flowchart"})
    nodes = [
        ("sinkhorn", 38, 3.5, ("Sinkhorn", "scaling")),
        ("subspace", 73, 3.5, ("Subspace", "estimation")),
        ("solution", 73, 16.0, ("Find", "solution")),
        ("reverse_scaling", 38, 16.0, ("Reverse", "scaling")),
    ]
    for name, x, y, lines in nodes:
        ident = "schematicA-step_" + name
        ET.SubElement(flow, tag("rect"), {
            "id": ident + "_box", "x": str(x), "y": str(y), "width": "22",
            "height": "8.5", "rx": "0.6", "stroke": "#595959", "stroke-width": "0.17",
            "fill": "#f2f2f2",
        })
        for i, line in enumerate(lines):
            text(flow, f"{ident}_line{i+1}", x + 11, y + 3.5 + 2.6 * i,
                line, 5.5, "bold", "middle")

    text(flow, "schematicA-data-label", 11.5, 6.25, "V (data)", 5.5, "bold")
    ET.SubElement(flow, tag("rect"), {
        "id": "schematicA-estimates-box",
        "x": "3.2", "y": "15.55", "width": "27.9", "height": "9.95",
        "rx": "0.45", "fill": "none", "stroke": "#666666",
        "stroke-width": "0.16", "stroke-dasharray": "0.65 0.45",
    })
    text(flow, "schematicA-estimates-title", 17.15, 14.85, "Estimate", 5.5, "bold", "middle")

    for i, (x, y, angle, length) in enumerate((
        (26.4, 7.75, 0, 11.2), (60.5, 7.75, 0, 12.1),
        (84, 12.4, 90, 3.2), (72.6, 20.25, 180, 12.1),
        (37.6, 20.25, 180, 6.05),
    ), 1):
        ET.SubElement(flow, tag("path"), {
            "id": f"schematicA-flow-arrow-{i}",
            "transform": f"translate({x},{y}) rotate({angle})",
            "d": f"M0,0 H{length} M{length},0 l-0.95,-0.50 v1 z",
            "fill": "#262626", "stroke": "#262626", "stroke-width": "0.16",
        })

    data = ET.SubElement(flow, tag("g"), {
        "id": "schematicA-input-grid", "transform": "translate(20,4.9) scale(0.60) translate(-3,-4.6)",
    })
    data.extend(deepcopy(find(old_flow, f"schematicA-data_V_{item}")) for item in ("cells", "frame"))
    for factor, x, old_x, label in (
        ("W", 8.9, 90.8, "W (profiles)"), ("H", 24.1, 103.35, "H (proportions)"),
    ):
        text(flow, f"schematicA-estimates-{factor}-label", x, 17.67, label, 5, anchor="middle")
        width = 4.76 if factor == "W" else 7.88
        matrix = ET.SubElement(flow, tag("g"), {
            "id": f"schematicA-estimates-{factor}-placement",
            "transform": f"translate({x - width * 0.34},18.55) scale(0.68) translate({-old_x},-7)",
        })
        matrix.append(find(estimates, f"schematicA-estimates-{factor}"))
    text(flow, "schematicA-estimates-product", 16, 21.2, "×", 5.5, anchor="middle")

def rebuild_noise_table(root):
    table = find(root, "panelB-artwork")
    table.clear()
    table.set("id", "panelB-artwork")
    relation = text(table, "noise-table-relation", 109, 2.8, "Variance relation: Var[V", 6)
    for index, tail in enumerate(("] = f(V*", ")"), 1):
        subscript = ET.SubElement(relation, tag("tspan"), {
            "id": f"noise-table-relation-index-{index}",
            "style": f"font-size:{5 * PT:.5f}px;baseline-shift:-26%",
        })
        subscript.text = "ij"
        subscript.tail = tail

    source = ET.parse(SOURCE)
    table_left = 106.49
    first_width = 10
    model_width = (54.6 - first_width) / 4
    column_widths = (first_width,) + (model_width,) * 4
    x = table_left
    for col, width in enumerate(column_widths):
        for row, field in enumerate(("name", "variance")):
            y = 4 + row * 3.5
            ident = f"noise-table-{field}-{col}"
            value = ("model", "f type")[row] if col == 0 else find(source, ident).text
            header = row == 0 or col == 0
            ET.SubElement(table, tag("rect"), {
                "id": ident + "-cell", "x": str(x), "y": str(y),
                "width": str(width), "height": "3.5", "stroke": "#666666",
                "stroke-width": "0.15", "fill": "#f2f2f2" if header else "white",
            })
            text(table, ident, x + width / 2, y + 2.38, value, 5,
                "bold" if header else "normal", "middle")
        x += width
    text(table, "noise-table-signal-note", table_left, 13.8, "V* denotes the pure (noiseless) signal.", 5)
    clipping_note = text(table, "noise-table-clipping-note", table_left, 16.3,
        "‡ Normal variance is constant before clipping.", 5)
    clipping_note.set("style", clipping_note.get("style").replace("fill:#000000", "fill:#404040"))

    label = find(root, "panel-label-B")
    label.set("x", "104")
    label.set("y", "2.8")

def set_page_height(root):
    last_row = max(float(row["y"]) + float(row["height"]) for row in slots())
    height = f"{last_row + 2:g}"
    root.set("height", height + "mm")
    root.set("viewBox", f"0 0 180 {height}")
    find(root, "page-white").set("height", height)

def initial_layout():
    tree = ET.parse(SOURCE)
    root = tree.getroot()
    set_page_height(root)
    rebuild_flowchart(find(root, "panelA-artwork"))
    labels = dict(zip("ACDEFG", ((2, 2.8), (104, 20), (2, 63),
        (79, 63), (2, 104.5), (13, 144.3))))
    for letter, (x, y) in labels.items():
        label = find(root, f"panel-label-{letter}")
        label.set("x", str(x))
        label.set("y", str(y))
    for letter, x, y in (("C", 109, 20), ("D", 7, 63)):
        heading = find(root, f"panel{letter}-heading")
        heading.set("x", str(x))
        heading.set("y", str(y))
    rebuild_noise_table(root)
    for row in slots():
        key = f"panel{row['panel']}-{row['plot']}"
        find(root, f"data-{key}").set("transform", f"translate({row['x']},{row['y']}) scale({PT})")
    return tree

def assemble(*, comparison=None, histogram_only=False):
    plot_dir = MASTER.parent / "comparison" / comparison if comparison else HERE
    target = plot_dir / f"figure1-{comparison}.svg" if comparison else MASTER
    tree = ET.parse(MASTER) if MASTER.exists() else initial_layout()
    root = tree.getroot()
    for row in slots():
        letter, name = row["panel"], row["plot"]
        if histogram_only and (letter, name) != ("F", "expression"):
            continue
        key = f"panel{letter}-{name}"
        group = find(root, f"data-{key}")
        for child in list(group):
            group.remove(child)
        plot = import_art(plot_dir / f"panel{letter}/generated/{name}.svg", key)
        # svglite coordinates are in points. Keep line-art strokes in the
        # house range while preserving point symbols and invisible strokes.
        primitives = {tag(t) for t in ("line", "polyline", "polygon", "path", "rect")}
        for element in plot.iter():
            if element.tag not in primitives:
                continue
            style = element.get("style", "")
            if "stroke: none" in style:
                continue
            match = re.search(r"stroke-width: ([0-9.]+)", style)
            if match:
                width = max(0.4, min(0.6, float(match[1])))
                element.set("style", style[:match.start(1)] + str(width) + style[match.end(1):])
        group.append(plot)
    tree.write(target, encoding="utf-8", xml_declaration=True)

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    modes = parser.add_mutually_exclusive_group()
    modes.add_argument("--comparison", choices=("gm3", "current-matched"))
    modes.add_argument("--histogram-only", action="store_true")
    args = parser.parse_args()
    assemble(comparison=args.comparison, histogram_only=args.histogram_only)
