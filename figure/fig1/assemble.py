#!/usr/bin/env python3
"""Assemble the editable figure; later runs replace named generated groups only."""
from pathlib import Path
from copy import deepcopy
import argparse
import re
import xml.etree.ElementTree as ET

HERE = Path(__file__).resolve().parent
SVG = 'http://www.w3.org/2000/svg'
INK = 'http://www.inkscape.org/namespaces/inkscape'
SOD = 'http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd'
XLINK = 'http://www.w3.org/1999/xlink'
for prefix, ns in [('',SVG),('inkscape',INK),('sodipodi',SOD),('xlink',XLINK)]:
    ET.register_namespace(prefix,ns)
def tag(x): return '{'+SVG+'}'+x
PT = 25.4/72

def text(parent, id_, x, y, value, size=5.5, weight='normal', anchor='start'):
    e=ET.SubElement(parent,tag('text'),{'id':id_,'x':str(x),'y':str(y),
      'style':f'font-family:Liberation Sans,Arial,sans-serif;font-size:{size*PT:.5f}px;font-weight:{weight};text-anchor:{anchor};fill:#000000'})
    e.text=value
    return e

def import_art(path,prefix,scale=1,clamp_text=False):
    src=ET.parse(path).getroot()
    g=ET.Element(tag('g'),{'id':prefix+'-content'})
    if src.get('class'): g.set('class',src.get('class'))
    for c in src:
        if c.tag in ('{'+SOD+'}namedview',tag('metadata'),tag('title')): continue
        g.append(deepcopy(c))
    # Percent backgrounds would resolve against the entire assembled page.
    for parent in g.iter():
        for child in list(parent):
            if child.tag == tag('rect') and child.get('width') == '100%': parent.remove(child)
    ids={e.get('id'):prefix+'-'+e.get('id') for e in g.iter() if e.get('id')}
    for i,e in enumerate(g.iter()):
        if e.get('id') in ids: e.set('id',ids[e.get('id')])
        elif not e.get('id'): e.set('id',f'{prefix}-{e.tag.split("}")[-1]}-{i:04d}')
        for key,value in list(e.attrib.items()):
            if key=='id': continue
            for old,new in ids.items():
                value=value.replace('url(#'+old+')','url(#'+new+')')
                if value=='#'+old: value='#'+new
            e.set(key,value)
        # Original schematics use mm units; enlarge their small labels at final size.
        if clamp_text and e.tag==tag('text'):
            style=e.get('style','')
            m=re.search(r'font-size:([0-9.]+)px',style)
            if m:
                size=float(m[1]); size=max(5*PT/scale,min(7*PT/scale,size))
                style=re.sub(r'font-size:[0-9.]+px',f'font-size:{size:.5f}px',style)
                e.set('style',style)
    if prefix == 'schematicA':
        labels={'feature_axis_downleft_label':'scaled sample₁','feature_axis_downright_label':'scaled sample₂',
                'sample_axis_downleft_label':'scaled feature₁','sample_axis_downright_label':'scaled feature₂'}
        for e in g.iter(tag('text')):
            key=e.get('id','').removeprefix('schematicA-')
            if key in labels:
                for child in list(e): e.remove(child)
                e.text=labels[key]
    return g

def layer(parent,id_,label):
    return ET.SubElement(parent,tag('g'),{'id':id_,'{'+INK+'}groupmode':'layer','{'+INK+'}label':label})

placements=[
 ('panelB/feature-none',86,19.33),('panelB/feature-Normal',104.5,19.33),
 ('panelB/feature-Poisson',123,19.33),('panelB/feature-Mul',141.5,19.33),('panelB/feature-NB',160,19.33),
 ('panelC/rmse-W',2,45.45),('panelC/rmse-H',47,45.45),
 ('panelD/rank',95,45.45),('panelD/bins',144,45.45),
 ('panelE/by-bin',2,86.65),('panelE/total',97,86.65),('panelE/snr',143,86.65),
 ('panelF/spectrum',2,125.15),('panelF/ratio',57,125.15),('panelF/snr-ratio',125,125.15),
 ('panelG/projection-W',2,158.45),('panelG/projection-H',61.5,158.45),('panelG/error-scatter',121,158.45)
]
# The aliases locate hand-edited groups in the master.
master_group_ids = {
 'panelF/snr-ratio': 'data-panelF-snr-ratio-0',
}
panel_labels = [
 ('panel-label-a', 'layer-panelA', 'a', 2, 2.7),
 ('panel-label-b', 'layer-panelB', 'b', 83.770836, 2.7),
 ('panel-label-c', 'layer-panelC', 'c', 2, 47.25),
 ('panel-label-d', 'layer-panelD', 'd', 95, 47.25),
 ('panel-label-e', 'layer-panelE', 'e', 2, 88.45),
 ('panel-label-f', 'layer-panelF', 'f', 2, 126.15),
 ('panel-label-g', 'layer-panelG', 'g', 2, 160.25),
]
def assemble(master=HERE/'backups/figure1-021.svg', *, panel_g_only=False):
    if master.exists():
        tree=ET.parse(master); root=tree.getroot()
    else:
        root=ET.Element(tag('svg'),{'id':'figure1','width':'180mm','height':'200mm','viewBox':'0 0 180 200','version':'1.1','{'+INK+'}version':'1.4.4'})
        tree=ET.ElementTree(root)
        ET.SubElement(root,tag('title'),{'id':'figure1-title'})
        ET.SubElement(root,'{'+SOD+'}namedview',{'id':'figure1-view','{'+INK+'}document-units':'mm','pagecolor':'#ffffff','{'+INK+'}pageopacity':'1'})
        bg=layer(root,'layer-background','Page')
        bg.set('{'+SOD+'}insensitive','true')
        ET.SubElement(bg,tag('rect'),{'id':'page-white','x':'0','y':'0','width':'180','height':'200','fill':'white'})
        layers={letter:layer(root,'layer-panel'+letter,'Panel '+letter) for letter in 'ABCDEFG'}
        for letter,path,x,y,scale in [('A','panelA/fig1A.svg',2,4,0.64),('B','panelB/fig1B_schematic.svg',86,4,0.52)]:
            g=ET.SubElement(layers[letter],tag('g'),{'id':'schematic-panel'+letter,'transform':f'translate({x},{y}) scale({scale})'})
            g.append(import_art(HERE/path,'schematic'+letter,scale,True))
        table=ET.SubElement(layers['B'],tag('g'),{'id':'noise-variance-table'})
        rows=[('Noise','Variance'),('Normal','constant‡'),('Poisson','linear (L)'),('Mul','quadratic (Q)'),('NB','L + Q')]
        for row,(a,b) in enumerate(rows):
            y=4+row*3.2
            ET.SubElement(table,tag('rect'),{'id':f'noise-table-row-{row}','x':'157','y':str(y),'width':'21','height':'3.2','fill':'#f2f2f2' if row==0 else 'white','stroke':'#666666','stroke-width':'0.15'})
            text(table,f'noise-table-name-{row}',157.5,y+2.2,a,5,'bold' if row==0 else 'normal')
            text(table,f'noise-table-variance-{row}',165,y+2.2,b,5,'bold' if row==0 else 'normal')
        for name,x,y in placements:
            letter=name[5]
            ident=name.replace('/','-')
            ET.SubElement(layers[letter],tag('g'),{'id':master_group_ids.get(name, 'data-'+ident),'transform':f'translate({x},{y}) scale({PT})'})
        panel_g_only = False
    root.find(tag('title')).text = 'Figure 1 draft: selected panels a–g'
    # Replace only generated plot content, preserving the master document and placement.
    by_id={e.get('id'):e for e in root.iter()}
    migrate_g = 'data-panelG-error-scatter' not in by_id
    if migrate_g:
        target = by_id.pop('data-panelH')
        target.set('id', 'data-panelG-error-scatter')
        by_id['data-panelG-error-scatter'] = target
    for name,x,y in placements:
        if panel_g_only and not name.startswith('panelG/'):
            continue
        ident=name.replace('/','-')
        target_id = master_group_ids.get(name, 'data-'+ident)
        target = by_id[target_id] if target_id in by_id else by_id['data-'+ident]
        if migrate_g and name.startswith('panelG/'):
            target.set('transform', f'translate({x},{y}) scale({PT})')
        for child in list(target): target.remove(child)
        target.append(import_art(HERE/name.split('/')[0]/'generated'/(name.split('/')[1]+'.svg'),ident))
    # Add missing display letters from the saved layout; preserve existing hand edits.
    # Keep letters above plot backgrounds, including on a fresh assembly.
    for id_, layer_id, letter, x, y in panel_labels:
        if panel_g_only and letter != 'g':
            continue
        parent = next(e for e in root if e.get('id') == layer_id)
        label = next((e for e in parent if e.get('id') == id_), None)
        if label is None:
            label = text(parent, id_, x, y, letter, 7, 'bold')
        parent.remove(label)
        parent.append(label)
    # Preserve SVG text whitespace: pretty-printing inside xml:space=preserve text
    # inserts visible spaces and breaks multiline labels in Inkscape.
    for e in root.iter(tag('text')):
        if e.text and '\n' in e.text and not e.text.strip(): e.text=None
        for child in e.iter():
            if child.text and '\n' in child.text and not child.text.strip(): child.text=None
            if child.tail and '\n' in child.tail and not child.tail.strip(): child.tail=None
    tree.write(master,encoding='utf-8',xml_declaration=True)
    print(master)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--panel-g-only', action='store_true', help='refresh only the full master\'s panel g')
    assemble(panel_g_only=parser.parse_args().panel_g_only)
