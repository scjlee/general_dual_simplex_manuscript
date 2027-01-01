# Gene sets, truth and annotations for the DREAM datasets. Run from the repository root.
suppressMessages(library(data.table)); K <- "data/kleverov2026/paper_repo/data/gene_annotation_lists/"; D <- "data/dream_deconv/"; out <- "out/figures/fig4A"; dir.create(out, showWarnings = FALSE, recursive = TRUE)
V <- lapply(readRDS(paste0(D, "DREAM_datasets.rds")), as.matrix); P <- lapply(readRDS(paste0(D, "DREAM_proportions.rds")), as.matrix)
H <- lapply(names(V), function(n) { p <- P[[n]][, colnames(V[[n]])]; rbind(p, cancer = 1 - colSums(p)) }); names(H) <- names(V)
gs <- function(f) scan(paste0(K, f), "", quiet = TRUE)
gmt <- unlist(lapply(c("c5.go.cc", "c5.go.bp"), function(x) strsplit(readLines(paste0("data/msigdb/", x, ".v2023.2.Hs.symbols.gmt")), "\t")), recursive = FALSE)   # msigdbr is not installed; same GO collections, release 2023.2
nm <- vapply(gmt, `[`, "", 1); path <- function(p) unique(unlist(lapply(gmt[grepl(p, nm)], `[`, -(1:2))))
g <- rownames(V$AA); A <- data.table(gene = g, coding = g %in% gs("CODING_ENSEMBL.txt"), CC = g %in% gs("CC.txt"), HK = g %in% gs("HK.txt"),
  MITO = g %in% path("^GO[[:alnum:]].*MITOCHOND.*"), RIBO = g %in% path("^GO[[:alnum:]].*RIBOSOM.*"), RNA = grepl("RNA.*", g),
  NAMES = grepl("^(RPL|RPS).+|^LOC\\d+|^C\\w+orf\\d+|^SNOR.+", g, ignore.case = TRUE), MT = grepl("^MT-", g))
mk <- function(f) { x <- as.list(fread(paste0(D, f))); lapply(x, function(z) z[!is.na(z) & z != ""]) }; M20 <- mk("DREAM_markers_lima_20.csv")
cancer <- c(DS1 = "Breast_C", DS2 = "CRC_C", DS3 = "Breast_C", DS4 = "CRC_C", AA = "Breast_C", AB = "CRC_C", AE = "Breast_C", AF = "CRC_C")
sets <- lapply(names(V), function(n) { v <- V[[n]]; m <- rowMeans(v); a <- m > 0; L <- list(); L$all <- a
  L$names <- a & !A$NAMES; mad <- matrixStats::rowMads(v); s <- which(L$names); s <- s[order(-mad[s])][1:15000]; L$mad <- seq_along(m) %in% s
  extra <- A$CC | A$HK | A$MITO | A$RIBO | A$RNA; L$paper <- L$mad & !extra
  for (x in c("CC", "HK", "MITO", "RIBO", "RNA")) L[[paste0("all-", x)]] <- a & !A[[x]]
  L$`all_mad` <- a & rank(-mad, ties.method = "first") <= 15000; L$`all-extra` <- a & !extra
  for (t in c(0, .1, 1, 10, 100)) L[[paste0("coding", t)]] <- a & A$coding & m >= t
  L$markers <- a & g %in% unlist(M20[c(setdiff(rownames(H[[n]]), "cancer"), cancer[[n]])]); L }); names(sets) <- names(V)
G <- as.matrix(read.csv(paste0(D, "DREAM_GSE199324_symbol_counts.csv.gz"), row.names = 1))[g, ]
saveRDS(list(V = V, H = H, anno = A, sets = sets, markers = M20, cancer = cancer, counts = G), file.path(out, "input.rds"))
s <- rbindlist(lapply(names(V), function(n) data.table(dataset = n, set = names(sets[[n]]), genes = sapply(sets[[n]], sum), tpm_share = sapply(sets[[n]], function(i) sum(V[[n]][i, ]) / sum(V[[n]])))))
fwrite(s, "out/figures/fig4A/gene_sets.csv"); print(dcast(s, set ~ dataset, value.var = "genes")); print(dcast(s[, .(set, dataset, x = round(tpm_share, 3))], set ~ dataset, value.var = "x"))
