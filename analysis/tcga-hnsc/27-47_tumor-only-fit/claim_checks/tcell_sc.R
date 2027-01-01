suppressMessages({library(data.table);library(magrittr);library(Matrix)}); source("analysis/tcga-hnsc/27-47_tumor-only-fit/claim_checks/fc.R")
best <- function(k) { r <- lapply(1:8,\(s) readRDS(sprintf("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/%d_0_1_%d.rds",k,s))); r[[which.min(sapply(r,`[[`,"loss"))]] }
cd <- fread(cmd="zcat data/gse181919/GSE181919_Barcode_metadata.txt.gz | tail -n +2",header=F); setnames(cd,c("cell","patient","sample","sex","age","tissue","subsite","hpv","type")); cd$cell<-gsub("-",".",cd$cell,fixed=T)
M <- readRDS("out/shared/gse181919_lognorm.rds")[,cd$cell]
b <- setNames(cut(rank(rowMeans(M),ties.method="first"),24,labels=F),rownames(M)); G<-split(names(b),b)
sc <- function(g){set.seed(1);g<-intersect(g,rownames(M));cc<-unique(unlist(lapply(g,\(x) sample(G[[b[[x]]]],100))));colMeans(M[g,])-colMeans(M[cc,])}
auc<-\(s,i)(mean(rank(s)[i])-(sum(i)+1)/2)/sum(!i)
for(k in 9:13){x<-best(k);kp<-x$mass>1e-3;fc<-get_fold_change(x$profile[,kp]);j<-which.max(x$profile["CD3D",kp]);m<-names(sort(fc[,j],decreasing=T))[1:100];s<-sc(m)
 cat("\nk",k,"corner",j,":",head(m,30),"\n T genes in 100:",intersect(m,c("CD3D","CD3E","CD3G","CD2","CD8A","CD8B","TRAT1","CD4","FOXP3","CTLA4","GZMK","GZMA","GZMH","GZMB","PRF1","NKG7","FASLG","IFNG","ICOS","LAG3","TIGIT","SLAMF7","CXCR6","CXCR3","ZAP70","LCK","SH2D1A","UBASH3A","CD96","SIT1")),"\n")
 for(t in c("T.cells","Macrophages","Dendritic.cells","B_Plasma.cells")) cat(" ",t,"mean",round(mean(s[cd$type==t]),3),"AUC",round(auc(s,cd$type==t),2),"AUC against non-immune",{q<-cd$type==t|!cd$type%in%c("T.cells","Macrophages","Dendritic.cells","B_Plasma.cells","Mast.cells");round(auc(s[q],(cd$type==t)[q]),2)},"\n")}
