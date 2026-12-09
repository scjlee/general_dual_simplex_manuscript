"""Wrap svglite artwork in a millimetre canvas or insert it into Figure 1."""
from pathlib import Path
import sys
import xml.etree.ElementTree as ET

sys.path.insert(0, str(Path(__file__).resolve().parents[2]))
from assemble_layout import INK, MASTER, PT_TO_MM, add, find, import_art, tag


if __name__ == "__main__":
    source, output, width, height, *flags = sys.argv[1:]
    if flags == ["--figure1"]:
        master = Path(output)
        tree = ET.parse(master if master.exists() else MASTER)
        slot = find(tree.getroot(), "data-panelD-spectrum")
        slot[:] = [import_art(source, "panelD-spectrum")]
        tree.write(output, encoding="utf-8", xml_declaration=True)
        sys.exit()
    stem = Path(output).stem
    root = ET.Element(tag("svg"), {
        "id": stem, "width": f"{width}mm", "height": f"{height}mm",
        "viewBox": f"0 0 {width} {height}",
    })
    add(root, "title", "plot-title").text = "Figure 1D — Raw and scaled spectra"
    add(root, "desc", "plot-description").text = (
        "Curves show seed means for rank 3. Perturbed runs use noise level 10⁻¹. "
        "Raw curves are dashed. Scaled curves use uniform marginals, "
        "with solid lines, markers and min–max ribbons."
    )
    layer = add(root, "g", "layer-spectrum", **{
        f"{INK}groupmode": "layer", f"{INK}label": "Spectrum",
    })
    add(layer, "rect", "page-white", width=width, height=height, fill="white")
    plot = import_art(source, "spectrum")
    plot.set("transform", f"scale({PT_TO_MM})")
    layer.append(plot)
    ET.ElementTree(root).write(output, encoding="utf-8", xml_declaration=True)
