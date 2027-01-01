# Exploratory, after seeing the matches: what is CPTAC corner 3 (matched to the HPV corner)? Stored fits only.
suppressMessages({library(data.table);library(magrittr)}); f<-glue::glue; options(width=200); source("analysis/tcga-hnsc/shared/hnsc_functions.R")
r<-lapply(1:8,\(s)readRDS(f("out/tcga-hnsc/fits/cptac_k12/fits/cptac_12_{s}.rds"))); fit<-best_fit(r); S<-get_share(fit); P<-fit$profile
tf<-best_fit(lapply(1:8,\(s)readRDS(f("out/tcga-hnsc/fits/tumor_q99.9_empirical/fits/12_0_1_{s}.rds")))); Tp<-tf$profile
cl<-fread("data/cptac_hnscc/HS_CPTAC_HNSCC_CLI.tsi",na.strings=c("NA",""))[-1]
id<-strsplit(readLines("data/cptac_hnscc/HS_CPTAC_HNSCC_RNAseq_RSEM_UQ_log2_Tumor.cct",1),"\t")[[1]][-1]; cl<-cl[match(id,case_id)]
cat("HPV table\n");print(table(cl$HPV_inference,useNA="a"))
auc<-\(s,i){k<-!is.na(i);s<-s[k];i<-i[k];(mean(rank(s)[i])-(sum(i)+1)/2)/sum(!i)}
cat("AUC per corner for each transcriptomic subtype\n");print(round(sapply(unique(na.omit(cl$transcriptomic_subtype)),\(u)apply(S,1,auc,cl$transcriptomic_subtype==u)),2))
p16<-grepl("^Positive",cl$P16);n16<-cl$P16=="Negative"; cat("p16+",sum(p16),"p16-",sum(n16,na.rm=T),"AUC corner 3:",auc(S[3,p16|n16],p16[p16|n16]),"\n")
cat("largest shares corner 3:",round(sort(S[3,],decreasing=T)[1:5],2),"\n")
g<-intersect(rownames(P),rownames(Tp)); a<-centred_log(Tp[g,]);b<-centred_log(P[g,]); mt<-1e6*as.vector(Tp[g,]%*%tf$mass); mp<-1e6*as.vector(P[g,]%*%fit$mass)
m<-c(1,9,4,2,6,5,4,7,11,12,8,10); m[2]<-3;m[3]<-9;m[4]<-2
for(th in c(0,1,5,20)){q<-pmin(mt,mp)>=th; cat("mean TPM >=",th,"genes",sum(q),"matched r:",round(sapply(1:12,\(i)cor(a[i,q],b[m[i],q])),2),"\n")}
cat("closest CPTAC corner, genes >= 5 TPM\n");q<-pmin(mt,mp)>=5;print(round(cor(t(a[,q]),t(b[,q])),2))
h<-c("CDKN2A","PAX1","SOX30","TAF7L","SYCP2","MYB","STAG3","MCM5","RIBC2","ZNF541","SMC1B","TOP2A"); h<-intersect(h,g); cat("HPV-type genes: part in TCGA corner 2 / CPTAC corner 3\n");print(round(rbind(tcga2=Tp[h,2]/rowSums(Tp[h,]),cptac3=P[h,3]/rowSums(P[h,]),cptac_top=max.col(P[h,])),2))
y<-as.numeric(cl$CD3_IHC_count);t<-cor.test(S[6,],y,method="s",exact=F);cat("CD3",t$estimate,t$p.value,"\n");gr<-as.numeric(substr(cl$histologic_grade,2,2));t<-cor.test(S[9,],gr,method="s",exact=F);cat("grade",t$estimate,t$p.value,"\n")
cat("shares of corner 9 and 8 cor:",cor(S[9,],S[8,],method="s"),"\n")
