#!/usr/bin/env python3
"""Check Inkscape text extents against the Figure 1 page and panel slots."""
from collections import Counter
import csv
import io
import subprocess
import xml.etree.ElementTree as ET

from assemble_figure1 import MASTER, PAGE, plot_slots, tag


def contained(inner, outer, tolerance=0.15):
    x, y, width, height = inner
    left, top, span, depth = outer
    return (
        x >= left - tolerance and y >= top - tolerance
        and x + width <= left + span + tolerance and y + height <= top + depth + tolerance
    )


root = ET.parse(MASTER).getroot()
query = subprocess.check_output(["inkscape", str(MASTER), "--query-all"], text=True)
boxes = {
    row[0]: tuple(float(value) * 25.4 / 96 for value in row[1:])
    for row in csv.reader(io.StringIO(query)) if len(row) == 5
}
ids = Counter(element.get("id") for element in root.iter() if element.get("id"))
findings = [f"Duplicate id {name}" for name, count in ids.items() if count > 1]
slots = {key: bounds for _, _, key, bounds in plot_slots()}
slots.update({"schematicA": (9, 6, 114, 42), "noise-table": (130, 17, 23, 17)})

labels = []
for element in root.iter(tag("text")):
    name = element.get("id")
    if name.startswith("panel-label-"):
        labels.append(element.text)
    bounds = boxes.get(name)
    if bounds is None:
        findings.append(f"{name}: no text box")
        continue
    if not contained(bounds, (0, 0, *PAGE)):
        findings.append(f"{name}: outside page {bounds}")
    for key, slot in slots.items():
        if name.startswith(key + "-") and not contained(bounds, slot):
            findings.append(f"{name}: outside {key} {bounds}")
    if name.startswith(("noise-table-name-", "noise-table-variance-")):
        row = name.rsplit("-", 1)[1]
        if not contained(bounds, boxes[f"noise-table-row-{row}"]):
            findings.append(f"{name}: outside table row")
    if name in ("schematicA-estimates-W-label", "schematicA-estimates-H-label", "schematicA-estimates-product"):
        if not contained(bounds, boxes["schematicA-estimates-box"]):
            findings.append(f"{name}: outside estimates box")
    if name.startswith("schematicA-step_") and name.endswith("_text"):
        if not contained(bounds, boxes[name.removesuffix("_text") + "_box"]):
            findings.append(f"{name}: outside pipeline box")

if labels != list("ABCDEFG"):
    findings.append(f"Wrong panel labels: {labels}")

if findings:
    raise SystemExit("\n".join(findings))
print(f"{len(list(root.iter(tag('text'))))} editable text objects fit their bounds; no duplicate IDs.")
