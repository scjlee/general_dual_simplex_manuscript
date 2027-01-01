# Score 1: how much of each true proportion the k-dimensional subspace can explain (no solver).
source("analysis/dream/fun.R"); I <- readRDS(file.path(out, "input_s.rds"))
if (!file.exists(file.path(out, "proj.rds"))) {   # projections take a few minutes
J <- CJ(set = names(I$sets$AA), type = TY, dataset = names(I$V), sorted = FALSE)
R <- mclapply(seq_len(nrow(J)), function(i) { n <- J$dataset[i]; Y <- I$V[[n]][I$sets[[n]][[J$set[i]]], ]; w <- NULL; q <- withCallingHandlers(tryCatch(project(Y, J$type[i], nrow(I$H[[n]])), error = function(e) conditionMessage(e)), warning = function(x) { w <<- conditionMessage(x); invokeRestart("muffleWarning") }); if (is.character(q)) return(list(err = q)); q$warn <- w; q }, mc.cores = 12, mc.preschedule = FALSE)
J[, `:=`(err = sapply(R, function(q) if (is.null(q$err)) "" else q$err), conv = sapply(R, function(q) isTRUE(q$conv)))]; print(J[err != "" | !conv])
names(R) <- J[, paste(dataset, set, type)]; saveRDS(R, file.path(out, "proj.rds")) }
R <- readRDS(file.path(out, "proj.rds")); J <- as.data.table(tstrsplit(names(R), " ", names = c("dataset", "set", "type"))); J[, err := ""]
S <- rbindlist(lapply(which(J$err == ""), function(i) { q <- R[[i]]; H <- I$H[[J$dataset[i]]]; s <- I$s[[J$dataset[i]]]; v <- subspace_r2(h_space(q, s), H); v0 <- subspace_r2(h_space(q), H); Lp <- sweep(q$p$Psi[2:q$k, ]^2, 2, q$p$c, "*"); Lg <- sweep(q$p$Phi[2:q$k, ]^2, 2, q$p$r, "*")
  data.table(J[i, .(set, type, dataset)], cell = rownames(H), raw = v[, "raw"], adj = v[, "adj"], adj_no_s = v0[, "adj"], ratio = q$sigma[q$k + 1] / q$sigma[q$k], max_sample = max(Lp), axes_sample = sum(apply(Lp, 1, max) > .5), max_gene = max(Lg), axes_gene = sum(apply(Lg, 1, max) > .5), top_gene = colnames(Lg)[which(Lg == max(Lg), arr.ind = TRUE)[1, 2]]) }))
S[, group := ifelse(grepl("^DS", dataset), "in vitro", "in silico")]; fwrite(S, file.path(res, "subspace.csv"))
S[, set := factor(set, unique(J$set))]; S[, type := factor(type, TY)]
cat("median chance-adjusted share of variance, all cell types\n"); print(dcast(S, group + set ~ type, value.var = "adj", fun.aggregate = function(x) round(median(x), 2)))
cat("per dataset, mean over cell types\n"); print(dcast(S[set %in% c("all", "names", "mad", "paper", "coding0", "coding1", "coding10", "coding100", "markers")], set + type ~ dataset, value.var = "adj", fun.aggregate = function(x) round(mean(x), 2)))
u <- unique(S[, .(set, type, dataset, axes_sample, axes_gene, top_gene, max_sample = round(max_sample, 2))]); print(dcast(u[set %in% c("all", "names", "mad", "paper", "coding0", "coding1", "coding10")], set + type ~ dataset, value.var = c("axes_sample", "axes_gene")))
