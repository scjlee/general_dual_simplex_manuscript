# With and without the 99% distance filter: (1) corners for which one sample holds more than 20% of the summed proportions; (2) agreement of each start with the best start when only corners of zero mass are dropped, not those below 1e-3.
# Sample codes: 11 = normal tissue, 01 = primary tumor. NA: the start has fewer corners than the best start.
library(data.table);source("analysis/tcga-hnsc/shared/hnsc_functions.R")
B<-"out/tcga-hnsc/fits/tumor-normal_q99"; N<-"out/tcga-hnsc/fits/tumor-normal_no-distance-filter/fits/"
P<-function(m,fl,k) if(fl) sprintf("%s%s/fits/%d_%d.rds",B,if(m=="U")"_uniform" else if(k==7)"_empirical_k-5-7" else "_empirical",k,1:8) else sprintf("%s%s_%d_%d.rds",N,c(U="uniform",E="expression")[[m]],k,1:8)
for(m in c("U","E"))for(k in c(7,9,11,12))for(fl in c(F,T)){x<-lapply(P(m,fl,k),readRDS);b<-best_fit(x);s<-pmax(get_share(b)[is_kept(b),],0)
s<-sweep(s,2,colSums(s),"/");t1<-apply(s,1,\(v)max(v)/sum(v));top<-colnames(b$H_tilde)[apply(s,1,which.max)][t1>.2]
r<-sapply(x,\(y){ok<-b$mass>0;oy<-y$mass>0; if(sum(oy)<sum(ok)) return(NA); round(min(match_corners(get_share(b)[ok,],get_share(y)[oy,])$r,na.rm=T),2)})
cat(m,k,if(fl)"99%" else "none","| corners with one sample >20%:",sum(t1>.2),"max",round(max(t1),2),paste(substr(top,14,15),collapse=","),length(unique(top)),"| lowest r, zero-mass corners only dropped:",r,"\n")}
