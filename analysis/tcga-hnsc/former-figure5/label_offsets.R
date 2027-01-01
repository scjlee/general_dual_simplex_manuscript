# Hand-set label positions. OFF: gene UMAP, absolute positions; h: justification; lead: draw a line to the group center. TOFF: t-SNE, relative to the center.
OFF <- fread("corner,lx,ly,h,lead
1,2.6,5.0,0,TRUE
2,1.3,-4.3,0,FALSE
3,2.6,6.6,0,TRUE
4,3.7,-1.3,1,FALSE
5,2.2,-8.5,0.5,FALSE
6,2.6,5.8,0,TRUE
7,-2.2,-7.7,1,FALSE
8,-3.9,-2.8,1,FALSE
9,2.6,7.4,0,TRUE
10,1.1,-5.5,0,FALSE
11,-2.0,6.3,1,TRUE
12,-6.9,-6.0,0.3,FALSE")
TOFF <- data.table(type = c("T cells", "B_Plasma cells", "Macrophages", "Dendritic cells", "Mast cells", "Fibroblasts", "Endothelial cells", "Myocytes", "Epithelial cells", "Malignant cells"), 
  dx = c(-3, 5, 0, 3, -1.5, 5, 0, 0, 1.5, 1), dy = c(-6, 9, 2, -3, 0, -2, 0, -2.5, -9, 3), h = c(0.5, 0.5, 0.5, 0.5, 1, 0.5, 0.5, 0.5, 0, 0.5))
