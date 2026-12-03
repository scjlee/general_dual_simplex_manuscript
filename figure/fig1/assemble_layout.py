#!/usr/bin/env python3
"""Refresh the named plot groups in the editable Figure 1 master."""
import argparse
import csv
from copy import deepcopy
from pathlib import Path
import re
import xml.etree.ElementTree as ET

HERE = Path(__file__).resolve().parent
MASTER = HERE / "figure1.svg"
SLOTS = HERE / "plot-slots.csv"
SVG = "http://www.w3.org/2000/svg"
SOD = "http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd"
for prefix, namespace in (
    ("", SVG),
    ("inkscape", "http://www.inkscape.org/namespaces/inkscape"),
    ("sodipodi", SOD),
    ("xlink", "http://www.w3.org/1999/xlink"),
):
    ET.register_namespace(prefix, namespace)


def tag(name):
    return f"{{{SVG}}}{name}"


def slots():
    with SLOTS.open() as stream:
        return list(csv.DictReader(stream))


def find(parent, id_):
    return parent.find(f".//*[@id='{id_}']")


def import_art(path, prefix):
    source = ET.parse(path).getroot()
    group = ET.Element(tag("g"), {"id": f"{prefix}-content"})
    if source.get("class"):
        group.set("class", source.get("class"))
    excluded = (f"{{{SOD}}}namedview", tag("metadata"), tag("title"))
    group.extend(deepcopy(child) for child in source if child.tag not in excluded)

    # Percent backgrounds would resolve against the entire assembled page.
    for parent in group.iter():
        for child in list(parent):
            if child.tag == tag("rect") and child.get("width") == "100%":
                parent.remove(child)

    ids = {name: f"{prefix}-{name}" for element in group.iter() if (name := element.get("id"))}
    for index, element in enumerate(group.iter()):
        name = element.get("id")
        if name in ids:
            element.set("id", ids[name])
        elif not name:
            kind = element.tag.split("}")[-1]
            element.set("id", f"{prefix}-{kind}-{index:04d}")
        for attribute, value in list(element.attrib.items()):
            if attribute == "id":
                continue
            for old, new in ids.items():
                value = value.replace(f"url(#{old})", f"url(#{new})")
                if value == f"#{old}":
                    value = f"#{new}"
            element.set(attribute, value)
    return group


def assemble(*, comparison=None, histogram_only=False):
    plot_dir = MASTER.parent / "comparison" / comparison if comparison else HERE
    target = plot_dir / f"figure1-{comparison}.svg" if comparison else MASTER
    tree = ET.parse(MASTER)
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
