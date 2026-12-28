#!/usr/bin/env python3
"""Initialize the Figure 4 row master or refresh its named plot groups."""
import csv
from pathlib import Path
import re
import sys
import xml.etree.ElementTree as ET

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "fig1"))
from assemble_layout import INK, PT_TO_MM, SOD, add, find, import_art, label, layer, tag

HEIGHT = 180
PANEL_OFFSETS = {"C": 85, "D": 134, "E": 134}
ERROR_HEADINGS = {"D": "Subspace projection error", "E": "Deconvolution error"}
SCALING = (("Unscaled", "#595959"), ("Uniform", "#D55E00"),
           ("Expression", "#009E73"), ("Landa", "#4B2E83"))
SUPPLEMENT_SCALING = (("Unscaled", "#595959"), ("Expression", "#009E73"),
                      ("Homoskedastic", "#AA3377"), ("QVF", "#997700"))


def legend(parent, name, x, y, entries, *, style="fill", row_step=0, dashed=None):
    group = add(parent, "g", name)
    for index, (value, color, width) in enumerate(entries):
        key = f"{name}-key-{index + 1}"
        box = style == "box"
        add(group, "rect", key, x=str(x + 0.22 if box else x), y=str(y - 1.45),
            width="1.51" if box else "1.95", height="1.7", fill=color,
            **{"fill-opacity": "1" if style == "fill" else "0.27",
               "stroke": "#222222" if box else "none", "stroke-width": str(0.45 * PT_TO_MM)})
        if style in ("line", "box"):
            dash = {"QVF": "0.18,0.36", dashed: "0.65,0.35"}.get(value) if style == "line" else None
            add(group, "line", f"{key}-line", x1=str(x), x2=str(x + 1.95),
                y1=str(y - 0.6), y2=str(y - 0.6), stroke="#222222" if box else color,
                **{"stroke-width": str(0.5 * PT_TO_MM),
                   **({"stroke-dasharray": dash} if dash else {})})
            open_point = style == "line" and value in ("Unscaled", "QVF", "Landa") and dash
            add(group, "circle", f"{key}-point", cx=str(x + 0.98), cy=str(y - 0.6),
                r="0.26", fill="none" if open_point else color,
                stroke=color if open_point else "none", **{"stroke-width": str(0.45 * PT_TO_MM)})
        label(group, f"{name}-label-{index + 1}", x + 2.45, y, value, size=5)
        x += width
        y += row_step


def source_legend(panel, slot):
    x, y, width, height = (float(slot[key]) for key in ("x", "y", "width", "height"))
    legend(panel, "source-key", x + width + 2, y + (height - 8) / 2,
           (("Signal", "#0072B2", 0), ("Noise", "#CC79A7", 0)), row_step=3)


def initialize(slots, figure):
    height = HEIGHT
    supplement = figure == "figure2S"
    root = ET.Element(tag("svg"), {
        "id": figure, "width": "180mm", "height": f"{height}mm",
        "viewBox": f"0 0 180 {height}",
    })
    number = "2S" if supplement else "4"
    add(root, "title", f"{figure}-title").text = (
        f"Figure {number} — marginal scaling in rank-3 simulations"
    )
    ET.SubElement(root, f"{{{SOD}}}namedview", {
        "id": f"{figure}-view", f"{INK}document-units": "mm",
    })
    page = add(root, "g", "layer-background", **{
        f"{INK}groupmode": "layer", f"{INK}label": "Page", f"{{{SOD}}}insensitive": "true",
    })
    add(page, "rect", "page-white", x="0", y="0", width="180", height=str(height), fill="white")

    scaling = SUPPLEMENT_SCALING if supplement else SCALING
    scree_widths = (12, 13, 17, 7) if supplement else (12, 11, 13, 9)
    error_widths = (13, 17, 7) if supplement else (12, 14, 9)
    for letter in "ABCDE":
        panel = layer(root, letter)
        panel_slots = [slot for slot in slots if slot["panel"] == letter]
        first = panel_slots[0]
        offset = PANEL_OFFSETS.get(letter, 0)
        x, y = float(first["x"]), float(first["y"]) + offset
        heading_y = y - 2.5
        label(panel, f"panel-label-{letter}", x, heading_y, letter, size=8, bold=True)
        if letter in ERROR_HEADINGS:
            label(panel, f"panel-heading-{letter}", x + 5.5, heading_y,
                  ERROR_HEADINGS[letter], size=7)
        for slot in panel_slots:
            plot_y = float(slot["y"]) + offset
            add(panel, "g", f"data-panel{letter}-{slot['plot']}",
                transform=f"translate({slot['x']},{plot_y}) scale({PT_TO_MM})")
        if letter == "A":
            lx, ly = 10, 76
            label(panel, "expr-bin-key-title", lx, ly, "Expression bin", size=5)
            legend(panel, "expr-bin-key", lx + 14, ly,
                   (("High", "#424242", 9), ("Middle", "#838383", 11), ("Low", "#C8C8C8", 8)))
        if letter == "B":
            source_legend(panel, panel_slots[-1])
        if letter == "C":
            legend(panel, "scree-key", 26, y + 35,
                   tuple((name, color, width) for (name, color), width
                         in zip(scaling, scree_widths)), style="line",
                   dashed="Unscaled" if supplement else "Landa")
            legend(panel, "ratio-key", 113, y + 35,
                   tuple((name, color, width) for (name, color), width
                         in zip(scaling, scree_widths)), style="box")
        if letter in ERROR_HEADINGS:
            legend(panel, f"error-key-{letter}", x + 26, y + 42,
                   tuple((name, color, width) for (name, color), width
                         in zip(scaling[1:], error_widths)), style="box")
    return ET.ElementTree(root)


def name_unscaled(plot):
    """Strip label "Unscaled (V_obs)": the original data, although the heading names a scaled matrix."""
    for text in plot.iter(tag("text")):
        if text.text == "Unscaled":
            text.attrib.pop("textLength", None), text.attrib.pop("lengthAdjust", None)
            text.text = "Unscaled (V"
            sub = ET.SubElement(text, tag("tspan"), dy="1.1", style="font-size: 3.60px")
            sub.text = "obs"
            end = ET.SubElement(text, tag("tspan"), dy="-1.1")
            end.text = ")"


def assemble(slots, target):
    tree = ET.parse(target) if target.exists() else initialize(slots, target.stem)
    root = tree.getroot()
    primitives = {tag(t) for t in ("line", "polyline", "polygon", "path", "rect")}
    for slot in slots:
        panel = f"panel{slot['panel']}"
        key = f"{panel}-{slot['plot']}"
        path = target.parent / panel / "generated" / f"{slot['plot']}.svg"
        plot = import_art(path, key)
        for element in plot.iter():
            style = element.get("style", "")
            if element.tag in primitives and "stroke: none" not in style:
                element.set("style", re.sub(r"stroke-width: ([0-9.]+)",
                    lambda match: f"stroke-width: {min(0.6, max(0.4, float(match[1])))}",
                    style))
        if slot["panel"] in "AB":
            name_unscaled(plot)
        find(root, f"data-{key}")[:] = [plot]
    tree.write(target, encoding="utf-8", xml_declaration=True)


if __name__ == "__main__":
    target = (HERE.parent / "fig2S" / "figure2S.svg" if "--supplement" in sys.argv[1:]
              else HERE / "figure3.svg")
    with target.with_name("plot-slots.csv").open() as stream:
        all_slots = list(csv.DictReader(stream))
    assemble(all_slots, target)
