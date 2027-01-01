"""SVG functions used by several figures: read a generated plot, and add labels, groups and Inkscape layers to a master.
Moved unchanged from figure/fig1/assemble_layout.py on 2027-01-01."""
from copy import deepcopy
import xml.etree.ElementTree as ET

SVG = "http://www.w3.org/2000/svg"
SOD = "http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd"
for prefix, namespace in (
    ("", SVG),
    ("inkscape", "http://www.inkscape.org/namespaces/inkscape"),
    ("sodipodi", SOD),
    ("xlink", "http://www.w3.org/1999/xlink"),
):
    ET.register_namespace(prefix, namespace)
INK = "{http://www.inkscape.org/namespaces/inkscape}"
FONT = "Liberation Sans,Arial,sans-serif"
PT_TO_MM = 25.4 / 72


def tag(name):
    return f"{{{SVG}}}{name}"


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


def add(parent, kind, name, **attrs):
    return ET.SubElement(parent, tag(kind), {"id": name, **attrs})


def label(parent, name, x, y, value, *, sub="", tail="", size=6, bold=False, center=False, color="#161616"):
    node = add(parent, "text", name, x=str(x), y=str(y), fill=color, **{
        "font-family": FONT, "font-size": str(size * PT_TO_MM),
        "font-weight": "bold" if bold else "normal",
        "text-anchor": "middle" if center else "start",
    })
    node.text = value
    if sub:
        script = add(node, "tspan", f"{name}-sub", **{
            "font-size": str(5 * PT_TO_MM), "baseline-shift": "sub"})
        script.text = sub
        script.tail = tail


def layer(root, letter):
    return add(root, "g", f"layer-panel{letter}", **{
        f"{INK}groupmode": "layer", f"{INK}label": f"Panel {letter}",
    })
