# GSE181919 (HNSCC single cells, raw UMI): pseudobulk per cell type and per malignant sample, for naming components.
suppressMessages({library(data.table); library(Matrix)}); p <- "data/gse181919/"
h <- scan(pipe(paste0("zcat ", p, "GSE181919_UMI_counts.txt.gz | head -1")), "", quiet = TRUE)
x <- fread(cmd = paste0("zcat ", p, "GSE181919_UMI_counts.txt.gz"), skip = 1, header = FALSE)
g <- x[[1]]; x <- as.matrix(x[, -1]); storage.mode(x) <- "integer"; h <- tail(h, ncol(x)); dimnames(x) <- list(g, h)
md <- read.delim(gzfile(paste0(p, "GSE181919_Barcode_metadata.txt.gz"))); 
rownames(md) <- gsub("-", ".", rownames(md)); colnames(x) <- gsub("-", ".", colnames(x)); stopifnot(all(colnames(x) %in% rownames(md))); md <- md[colnames(x), ]
print(table(md$cell.type, md$tissue.type)); print(table(md$hpv))
S <- Matrix(x, sparse = TRUE); rm(x); gc()
agg <- function(f) { f <- factor(f); m <- as.matrix(S %*% sparse.model.matrix(~ 0 + f)); colnames(m) <- levels(f); m }
saveRDS(list(S = S, md = md, type = agg(md$cell.type), type_sample = agg(paste(md$cell.type, md$sample.id, md$tissue.type, md$hpv, sep = "|"))), "out/tcga-hnsc/fits/first-analysis/sc.rds")
