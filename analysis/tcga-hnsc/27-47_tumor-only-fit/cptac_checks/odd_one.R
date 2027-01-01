suppressMessages({library(data.table);library(magrittr)}); f<-glue::glue; source("analysis/tcga-hnsc/shared/hnsc_functions.R")
fit<-best_fit(lapply(1:8,\(s)readRDS(f("out/tcga-hnsc/fits/cptac_k12/fits/cptac_12_{s}.rds")))); S<-get_share(fit)
R<-read_matrix("data/cptac_hnscc/HS_CPTAC_HNSCC_RNAseq_RSEM_UQ_log2_Tumor.cct"); cl<-fread("data/cptac_hnscc/HS_CPTAC_HNSCC_CLI.tsi")[-1]
colnames(S)<-colnames(R); o<-setdiff(colnames(R),cl$case_id); cat("no clinical row:",o,"\n"); print(round(S[,o],2))
for(j in 1:12) cat("corner",j,"rank of this tumour",rank(-S[j,])[o],"part of corner total",round(max(S[j,o],0)/sum(pmax(S[j,],0)),3),"\n")
cat("top corner 3:",paste(names(sort(-S[3,])[1:4]),round(sort(S[3,],decreasing=T)[1:4],2)),"\n")
h<-intersect(c("CDKN2A","SYCP2","TAF7L","SOX30","STAG3","SMC1B","CCND1","RB1"),rownames(R)); print(round(rbind(this=R[h,o],median=apply(R[h,],1,median,na.rm=T),rank=apply(-R[h,],1,\(x)rank(x)[match(o,colnames(R))])),1))
M<-read_matrix("data/cptac_hnscc/HS_CPTAC_HNSCC_SomaticMutations_gene_level.cbt"); cat("TP53 mutated in it:",M["TP53",o],"; overall",mean(M["TP53",]>0),"NRF2:",M[c("NFE2L2","KEAP1","CUL3"),o],"\n")
