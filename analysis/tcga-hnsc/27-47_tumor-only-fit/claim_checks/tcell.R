# Where do immune genes sit? Stored fits only.
suppressMessages(library(data.table)); options(width=200)
best <- function(k) { r <- lapply(1:8,\(s) readRDS(sprintf("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/%d_0_1_%d.rds",k,s))); r[[which.min(sapply(r,`[[`,"loss"))]] }
g <- list(T=c("CD3D","CD3E","CD2","CD8A","TRAT1","CD4","FOXP3","CTLA4","GZMK","IL7R"),NK_cyto=c("NKG7","GNLY","PRF1","GZMB","IFNG"),Mac=c("CD68","CD163","C1QA","CSF1R","MRC1","CXCL9","CXCL10"),B=c("CD79A","MS4A1","CD19","MZB1"),IFN=c("GBP5","IDO1","STAT1"))
meta <- fread("/dev/null")
for (k in 9:13) { x <- best(k); P <- sweep(pmax(x$profile,0),2,colSums(pmax(x$profile,0)),"/"); Q <- P/rowSums(P)
 cat("\nk =",k,"\n"); u <- unlist(g); u <- u[u%in%rownames(Q)]; t<-Q[u,]; j<-apply(t,1,which.max)
 print(data.table(set=rep(names(g),lengths(g))[unlist(g)%in%rownames(Q)],gene=u,corner=j,part=round(t[cbind(seq_along(u),j)],2),second=apply(t,1,\(v) order(-v)[2]),part2=round(apply(t,1,\(v) sort(v,decreasing=T)[2]),2))[, .(genes=paste0(gene,":",corner,"(",part,")",collapse=" ")),by=set])
 }
