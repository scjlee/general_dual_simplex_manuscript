# Hand-set label positions, version 3 (absolute UMAP positions of umap_corners_v3.csv; h: justification). TOFF: t-SNE labels of panel C, unchanged.
source(file.path(OUT, "label_offsets.R"))
OFF <- fread("map,corner,lx,ly,h
genes,1,-4.1,-5.2,1
genes,2,-2.0,5.75,0.5
genes,3,-2.7,-6.6,1
genes,4,5.4,-0.4,0
genes,5,4.6,3.45,0.5
genes,6,-1.0,-6.3,0
genes,7,1.8,7.4,0
genes,8,-3.9,2.75,1
genes,9,-1.3,-7.35,0
genes,10,-1.0,2.45,0
genes,11,9.2,1.6,0.8
genes,12,-7.6,6.0,0.4
tumors,1,0.6,-2.1,0
tumors,2,2.3,4.55,0.5
tumors,3,-3.65,0.15,0
tumors,4,-2.64,-2.0,0.5
tumors,5,-0.05,-3.25,1
tumors,6,-3.85,-0.38,0
tumors,7,3.45,-0.9,0.8
tumors,8,2.85,1.38,0
tumors,9,-3.1,1.72,0.5
tumors,10,1.04,1.12,0.5
tumors,11,-4.75,2.2,0.1
tumors,12,2.95,-3.3,0.6")
