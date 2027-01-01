# Inputs for the Figure 5 exploration. Run from the repository root.
library(data.table)
K <- "data/kleverov2026"; T <- "data/tcga_hnsc"; out <- "out/tcga-hnsc/fits/first-analysis"
tpm <- as.matrix(readRDS(file.path(K, "large/x/HNSC.Rda")))
tpm <- tpm[!duplicated(rownames(tpm)), ]                      # first row per symbol, as in their script
s1 <- fread(file.path(K, "supp/s1/sheet1.xml.tsv"), skip = 1)
curated <- intersect(s1$gene_name[s1$filtered_out == 0], rownames(tpm))
coding <- scan(file.path(K, "paper_repo/data/gene_annotation_lists/CODING_ENSEMBL.txt"), "", quiet = TRUE)
coding <- setdiff(intersect(coding, rownames(tpm)), grep("^MT-", rownames(tpm), value = TRUE))
expressed <- coding[rowMeans(tpm[coding, ] >= 1) >= 0.10]
detected  <- coding[rowMeans(tpm[coding, ] > 0) >= 0.20]

# raw counts for the same samples (Xena stores log2(count + 1))
cnt <- fread(cmd = paste("zcat", file.path(T, "TCGA-HNSC.star_counts.tsv.gz")))
map <- fread(file.path(T, "gencode.v36.annotation.gtf.gene.probemap"))
id <- cnt[[1]]; cnt <- round(2^as.matrix(cnt[, -1]) - 1)
sym <- map$gene[match(id, map$id)]
keep <- !duplicated(sym) & !is.na(sym); cnt <- cnt[keep, ]; rownames(cnt) <- sym[keep]
s16 <- substr(colnames(tpm), 1, 16)
common <- s16 %in% colnames(cnt)
cat("samples with counts:", sum(common), "of", ncol(tpm), " duplicated 16-char:", anyDuplicated(s16), "\n")

pt <- fread(file.path(T, "patient.tsv"), na.strings = "NA")
meta <- data.table(barcode = colnames(tpm), sample = substr(colnames(tpm), 1, 15), s16 = s16, patient = substr(colnames(tpm), 1, 12))
meta[, type := c("01" = "tumour", "06" = "metastasis", "11" = "normal")[substr(barcode, 14, 15)]]
meta <- cbind(meta, pt[match(meta$patient, pt$patient), -1])
ab <- fread(file.path(T, "TCGA_mastercalls.abs_tables_JSedit.fixed.txt"))
meta[, purity := ab$purity[match(sample, ab$array)]]
lk <- fread(file.path(T, "leuk.tsv"), header = FALSE)
lk <- lk[, .(l = mean(V3)), by = .(s = substr(V2, 1, 16))]
meta[, leukocyte := lk$l[match(s16, lk$s)]]
vi <- fread(file.path(T, "viral.tsv")); meta[, hpv_reads := vi$HPV[match(s16, vi$SampleBarcode)]]
tc <- fread(file.path(T, "mitcr.tsv")); meta[, tcr_reads := tc$totTCR_reads[match(s16, tc$SampleBarcode)]]
st <- fread(file.path(T, "TCGASubtype.tsv")); meta[, mrna_subtype := st$Subtype_mRNA[match(patient, st$pan.samplesID)]]
meta[, meth_subtype := st$Subtype_DNAmeth[match(patient, st$pan.samplesID)]]
g <- fread(file.path(T, "gistic_hnsc.tsv")); gm <- as.matrix(g[, -1]); rownames(gm) <- g[[1]]; gs <- substr(colnames(gm), 1, 15)
for (x in c("CCND1", "SOX2", "TP63", "EGFR", "CDKN2A", "FADD", "PIK3CA")) meta[[paste0("cn_", x)]] <- gm[x, match(meta$sample, gs)]
maf <- fread(file.path(T, "maf_hnsc.tsv"), header = FALSE, col.names = c("gene", "class", "sample", "filter"))
seqd <- unique(maf$sample)
ns <- maf[class %in% c("Missense_Mutation", "Nonsense_Mutation", "Frame_Shift_Del", "Frame_Shift_Ins", "Splice_Site", "In_Frame_Del", "In_Frame_Ins", "Nonstop_Mutation", "Translation_Start_Site")]
mut <- function(genes) ifelse(meta$sample %in% seqd, meta$sample %in% ns[gene %in% genes]$sample, NA)
meta[, `:=`(mut_NRF2 = mut(c("NFE2L2", "KEAP1", "CUL3")), mut_CASP8 = mut("CASP8"), mut_HRAS = mut("HRAS"), mut_NSD1 = mut("NSD1"), mut_TP53 = mut("TP53"), mut_NOTCH1 = mut("NOTCH1"), mut_FAT1 = mut("FAT1"), mut_AJUBA = mut("AJUBA"), mut_KMT2D = mut("KMT2D"))]
meta[type != "tumour", grep("^(purity|leuk|mut_|cn_|mrna|meth|SUBTYPE|GRADE)", names(meta), value = TRUE) := NA]
meta[, site := fcase(ICD_10 %in% c("C32.9", "C32.1", "C32.0", "C32.3", "C32.2", "C32.8"), "larynx", ICD_10 %in% c("C01", "C09.9", "C09.0", "C09.1", "C10.9", "C10.3", "C10.2", "C10.0"), "oropharynx", ICD_10 %like% "^C0[2-6]|^C00", "oral", ICD_10 %like% "^C1[34]", "hypopharynx/other", default = NA_character_)]
u <- unique(c(curated, expressed, detected))
saveRDS(list(tpm = tpm[u, ], counts = { m <- matrix(NA_real_, length(u), ncol(tpm), dimnames = list(u, colnames(tpm))); r <- intersect(u, rownames(cnt)); m[r, common] <- cnt[r, s16[common]]; m },
             depth = setNames(colSums(cnt)[s16], colnames(tpm)), curated = curated, expressed = expressed, detected = detected, meta = meta), file.path(out, "input.rds"))
fwrite(meta, "out/tcga-hnsc/tables/sample_meta.csv")
cat("genes:", length(curated), length(expressed), length(detected), " curated in expressed:", mean(curated %in% expressed), "\n")
print(meta[type == "tumour", .(n = .N, purity = sum(!is.na(purity)), leuk = sum(!is.na(leukocyte)), hpv = paste(table(SUBTYPE), collapse = "/"), tcr = sum(!is.na(tcr_reads)), sub = sum(!is.na(mrna_subtype)))])
for (v in c(grep("mut_|cn_", names(meta), value = TRUE), "mrna_subtype", "site", "GRADE", "type", "meth_subtype")) { cat(v, ": "); print(table(meta[[v]])) }
m <- rowMeans(tpm); cat("TPM share of total: curated", sum(m[curated]) / 1e6, "expressed", sum(m[expressed]) / 1e6, "\n"); print(quantile(m[curated], c(0, .1, .25, .5, .75, .9, 1))); print(quantile(m[expressed], c(0, .1, .25, .5, .75, .9, 1)))
