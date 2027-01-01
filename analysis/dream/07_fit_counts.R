# Fits for the sweep's filters and for counts (in vitro; in silico has TPM only). Same solver as 04_fit.R, 4 starts.
source("analysis/dream/fun.R"); I <- readRDS(file.path(out, "input_s.rds")); nc <- as.integer(commandArgs(TRUE)[1])
J <- rbind(CJ(unit = "counts", set = c("all", "all-RNA", "coding0", "coding1", "paper", "markers", "low1", "top400", "low1top400"), dataset = paste0("DS", 1:4), type = TY, sorted = FALSE),
           CJ(unit = "TPM", set = c("low1", "top400", "low1top400"), dataset = names(I$V), type = TY, sorted = FALSE))
pick <- function(n, set) { V <- I$V[[n]]; m <- rowMeans(V); a <- m > 0; if (!set %in% c("low1", "top400", "low1top400")) return(I$sets[[n]][[set]]); a & (m >= 1 | set == "top400") & (rank(-m) > 400 | set == "low1") }
r <- mclapply(seq_len(nrow(J)), function(i) { n <- J$dataset[i]; V <- I$V[[n]]; k <- pick(n, J$set[i]); if (J$unit[i] == "counts") { V <- I$counts[, colnames(V)]; V <- sweep(V, 2, colSums(V), "/") * 1e6 }; k <- k & rowSums(V) > 0
  q <- suppressWarnings(project(V[k, ], J$type[i], nrow(I$H[[n]]))); f <- lapply(1:4, function(s) fit(q, s)); l <- sapply(f, `[[`, "loss"); H <- lapply(f, `[[`, "H"); b <- H[[which.min(l)]]
  list(H = b, loss = min(l), min_r = min(sapply(H, function(h) { S <- cor(t(b), t(h)); S[is.na(S)] <- 0; min(S[cbind(best_perm(S), seq_len(ncol(S)))]) }))) }, mc.cores = nc, mc.preschedule = FALSE)
J[, `:=`(loss = sapply(r, `[[`, "loss"), min_r = sapply(r, `[[`, "min_r"))]; saveRDS(list(J = J, H = lapply(r, `[[`, "H")), file.path(out, "count_fits.rds"))
# scores: 16_rescore.R
