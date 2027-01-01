# Anchor: the authors' DualSimplex package (1.2 here, 1.0 in the paper) with their DREAM settings (start "random_invertible": 1.2 rejects their "random" start) on the published gene filter and on all genes.
source("analysis/dream/fun.R"); suppressMessages(library(DualSimplex)); I <- readRDS(file.path(out, "input.rds"))
J <- CJ(set = c("paper", "all"), dataset = names(I$V), seed = 1:2, sorted = FALSE)
R <- mclapply(seq_len(nrow(J)), function(i) { set.seed(J$seed[i]); Y <- I$V[[J$dataset[i]]][I$sets[[J$dataset[i]]][[J$set[i]]], ]; k <- nrow(I$H[[J$dataset[i]]]); t0 <- Sys.time(); sink("/dev/null")
  r <- tryCatch({ o <- DualSimplexSolver$new(); o$set_data(Y, max_sinkhorn_iterations = 300, max_dim = min(ncol(Y), 30), sinkhorn_tol = 1e-17); o$project(k); o$init_solution("random_invertible"); suppressMessages(o$default_optimization()); o$finalize_solution() }, error = function(e) conditionMessage(e)); sink()
  list(sol = r, sec = as.numeric(difftime(Sys.time(), t0, units = "secs"))) }, mc.cores = as.integer(commandArgs(TRUE)[1]), mc.preschedule = FALSE)
saveRDS(list(J = J, R = R), file.path(out, "published.rds"))
S <- rbindlist(lapply(seq_len(nrow(J)), function(i) { s <- R[[i]]$sol; if (is.character(s)) { cat(J$dataset[i], J$set[i], s, "\n"); return(NULL) }; data.table(J[i], sec = R[[i]]$sec, score_paper(s$H, I$H[[J$dataset[i]]])) }))
S[, group := ifelse(grepl("^DS", dataset), "in vitro", "in silico")]; fwrite(S, file.path(res, "published_package.csv"))
print(S[, .(loss = round(median(loss), 3), rmse = round(median(rmse_mm, na.rm = TRUE), 3), sec = round(median(sec))), by = .(set, seed, group)])
# the authors' own numbers: Table S3 (reference-free) and S4 (marker-based), diagonal of each correlation matrix
rd <- function(f) { x <- fread(file.path("data/dream_deconv", f), skip = 1, header = TRUE); x[, r := { m <- as.matrix(.SD); suppressWarnings(as.numeric(m[cbind(seq_len(.N), match(asigned_cell_type, names(.SD)))])) }, .SDcols = 4:16]; x[!is.na(r), .(method, dataset, cell = asigned_cell_type, r)] }
X <- rbind(cbind(rd("S3_1.csv"), table = "S3"), cbind(rd("S4_1.csv"), table = "S4")); X[, group := ifelse(grepl("^DS", dataset), "in vitro", "in silico")]; fwrite(X, file.path(res, "published_tables.csv"))
print(X[, .(median_r = round(median(r), 2), loss = round(median(1 - r^2), 3), n = .N), by = .(table, method, group)][order(table, group, loss)], nrows = 100)
