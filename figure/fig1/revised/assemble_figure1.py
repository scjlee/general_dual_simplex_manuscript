#!/usr/bin/env python3
"""Assemble the revised Figure 1 and refresh its editable plot groups."""
import argparse
import csv
from pathlib import Path
import sys
import xml.etree.ElementTree as ET

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))
from assemble import INK, PT, SOD, import_art, layer, tag, text

MASTER = HERE / "figure1.svg"
PAGE = (180, 200)
SCHEMATICS = {
    "A": ("panelA/fig1A.svg", "schematic-panelA", "0 0 116 42"),
    "B": ("panelB/noise-table.svg", "noise-variance-table", "156 0 23 17"),
}


def plot_slots():
    with (HERE / "plot-slots.csv").open() as source:
        for row in csv.DictReader(source):
            key = f"panel{row['panel']}-{row['plot']}"
            bounds = tuple(float(row[field]) for field in ("x", "y", "width", "height"))
            yield row["panel"], row["plot"], key, bounds


def add_estimates(svg):
    group = ET.SubElement(svg, tag("g"), {"id": "schematicA-estimates"})
    ET.SubElement(group, tag("path"), {
        "id": "schematicA-estimates-arrow",
        "d": "M82.6,6.2 H86.2 M86.2,6.2 84.8,5.4 V7 Z",
        "fill": "black", "stroke": "black", "stroke-width": "0.17",
    })
    ET.SubElement(group, tag("rect"), {
        "id": "schematicA-estimates-box", "x": "87", "y": "3.5",
        "width": "28", "height": "14.4", "rx": "0.45",
        "fill": "white", "stroke": "#666666", "stroke-width": "0.15",
        "stroke-dasharray": "0.6 0.45",
    })
    text(group, "schematicA-estimates-title", 101, 2.6, "Estimates", 6, anchor="middle")
    text(group, "schematicA-estimates-W-label", 93.2, 6, "W (profiles)", 5, anchor="middle")
    text(group, "schematicA-estimates-H-label", 107.3, 6, "H (proportions)", 5, anchor="middle")
    text(group, "schematicA-estimates-product", 99, 11.5, "×", 6, anchor="middle")

    legacy = import_art(HERE.parent / "panelB/fig1B_schematic.svg", "estimates")
    for factor, x, source_x in (("W", 90.8, 4.28), ("H", 103.35, 23.18)):
        matrix = ET.SubElement(group, tag("g"), {
            "id": f"schematicA-estimates-{factor}",
            "transform": f"translate({x},7) scale(0.52) translate({-source_x},-10.83)",
        })
        matrix.append(legacy.find(f".//*[@id='estimates-layer_matrix_{factor}']"))


def prepare():
    legacy = ET.parse(HERE.parent / "backups/figure1-021.svg")
    for letter, (filename, group_id, view) in SCHEMATICS.items():
        path = HERE / filename
        if path.exists():
            continue
        _, _, width, height = view.split()
        svg = ET.Element(tag("svg"), {"width": width + "mm", "height": height + "mm", "viewBox": view})
        svg.append(legacy.find(f".//*[@id='{group_id}']"))
        if letter == "A":
            add_estimates(svg)
        path.parent.mkdir(parents=True, exist_ok=True)
        ET.ElementTree(svg).write(path, encoding="utf-8", xml_declaration=True)


def make_master():
    width, height = PAGE
    svg = ET.Element(tag("svg"), {
        "id": "figure1", "width": f"{width}mm", "height": f"{height}mm",
        "viewBox": f"0 0 {width} {height}", "version": "1.1",
    })
    ET.SubElement(svg, tag("title"), {"id": "figure1-title"}).text = "Figure 1"
    ET.SubElement(svg, f"{{{SOD}}}namedview", {
        "id": "figure1-view", f"{{{INK}}}document-units": "mm",
        "pagecolor": "#ffffff", f"{{{INK}}}pageopacity": "1",
    })
    background = layer(svg, "layer-background", "Page")
    background.set(f"{{{SOD}}}insensitive", "true")
    ET.SubElement(background, tag("rect"), {
        "id": "page-white", "width": str(width), "height": str(height), "fill": "white",
    })
    layers = {letter: layer(svg, f"layer-panel{letter}", f"Panel {letter}") for letter in "ABCDEFG"}

    for letter, transform in (("A", "translate(7,6)"), ("B", "translate(-26,17)")):
        filename, _, _ = SCHEMATICS[letter]
        group = ET.SubElement(layers[letter], tag("g"), {
            "id": f"panel{letter}-artwork", "transform": transform,
        })
        group.extend(ET.parse(HERE / filename).getroot())

    for letter, _, key, (x, y, _, _) in plot_slots():
        ET.SubElement(layers[letter], tag("g"), {
            "id": f"data-{key}", "transform": f"translate({x},{y}) scale({PT})",
        })

    labels = dict(zip("ABCDEFG", (
        (2, 8), (126, 14), (2, 54), (92, 54), (2, 103), (74, 103), (13, 158),
    )))
    for letter, (x, y) in labels.items():
        text(layers[letter], f"panel-label-{letter}", x, y, letter, 7, "bold")
    text(layers["C"], "panelC-heading", 7, 54, "Errors of W", 6)
    text(layers["D"], "panelD-heading", 97, 54, "Errors of H", 6)
    return ET.ElementTree(svg)


def assemble():
    prepare()
    tree = ET.parse(MASTER) if MASTER.exists() else make_master()
    for letter, name, key, _ in plot_slots():
        target = tree.find(f".//*[@id='data-{key}']")
        for child in list(target):
            target.remove(child)
        target.append(import_art(HERE / f"panel{letter}/generated/{name}.svg", key))
    tree.write(MASTER, encoding="utf-8", xml_declaration=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--prepare", action="store_true", help="extract A and B for the Rmd gallery")
    if parser.parse_args().prepare:
        prepare()
    else:
        assemble()
