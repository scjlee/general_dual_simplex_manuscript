# Which k = 12 Expression corners have a counterpart among nine components? Stored fits only.
suppressMessages({library(data.table); library(magrittr)}); options(width=220)
sig <- list(ct1_immune=c("IFNG","GBP5","BATF2","CXCL11","FASLG"),ct2_muscle=c("ACTA1","MYL1","CKM","MB"),ct3_airway=c("SCGB3A1","LYZ","CDHR4","AGR3"),ct4_xenobiotic=c("AKR1C1","GSTM1","CYP4F11","UGT1A1"),ct5_HPV=c("PAX1","VCAM1","SSTR2","IL1R2"),ct6_mucosal=c("MUC21","MAL","CRNN","SPRR3","KRT13"),ct7_fibroblast=c("COL1A1","POSTN","FAP","SPARC","FN1"),ct8_cornified=c("KRTDAP","LCE3D","LCE3E","LCE3A"),ct9_aggressive=c("CA9","AREG","CSF3","FST"))
share <- function(H) sweep(H,2,colSums(H),"/")
best <- function(k) { r <- lapply(1:8,\(s) readRDS(sprintf("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/%d_0_1_%d.rds",k,s))); r[[which.min(sapply(r,`[[`,"loss"))]] }
F <- lapply(c(k9=9,k12=12),best); S <- lapply(F,\(x) {h<-share(x$H_tilde); rownames(h)<-paste0("c",1:nrow(h)); h})
top <- function(P){P<-pmax(P,0); P<-sweep(P,2,colSums(P),"/"); sapply(1:ncol(P),\(j) paste(rownames(P)[order(-log2((P[,j]+1e-7)/(apply(P[,-j],1,max)+1e-7)))[1:6]],collapse=" "))}
cat("k9 markers\n");print(top(F$k9$profile));cat("k12 markers\n");print(top(F$k12$profile))
B <- readRDS("out/tcga-hnsc/fits/first-analysis/cd_best.rds")$B[["paper 535 uniform 9"]]
P <- share(B$H); W <- pmax(B$W,0); W<-sweep(W,2,colSums(W),"/")
lr <- sapply(1:9,\(j) log2((W[,j]+1e-7)/(apply(W[,-j],1,max)+1e-7))); rownames(lr)<-rownames(W)
hit <- sapply(sig,\(q) colMeans(apply(-lr,2,rank)[intersect(q,rownames(W)),,drop=F]<=.02*nrow(W))); cat("published-style k9 fit: signature hits (rows components)\n"); print(round(hit,2)); print(top(B$W))
rownames(P)<-paste0("p",1:9)
s <- intersect(colnames(P),colnames(S$k12)); cat(length(s),"tumours\n")
cr <- function(a,b) round(cor(t(a),t(b),method="s"),2)
cat("k12 (rows) vs published-style k9\n"); print(cr(S$k12[,s],P[,s])); cat("k12 (rows) vs own k9\n"); print(cr(S$k12,S$k9))
prof<-function(p){p<-log2(pmax(sweep(pmax(p,0),2,colSums(pmax(p,0)),"/")*1e6,0)+1); p-rowMeans(p)}
g<-Reduce(intersect,list(rownames(W),rownames(F$k12$profile),rownames(F$k9$profile))); cat(length(g),"genes; centred log profile r, k12 vs published-style k9\n"); print(round(cor(prof(F$k12$profile)[g,],prof(B$W)[g,]),2)); cat("k12 vs own k9 profiles\n");print(round(cor(prof(F$k12$profile),prof(F$k9$profile[rownames(F$k12$profile)[rownames(F$k12$profile)%in%rownames(F$k9$profile)],,drop=F][,])[0:0,]) ,2)) %>% try(silent=T)
h<-intersect(rownames(F$k12$profile),rownames(F$k9$profile)); print(round(cor(prof(F$k12$profile)[h,],prof(F$k9$profile)[h,]),2))
