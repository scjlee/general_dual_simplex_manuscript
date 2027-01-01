# Score 4: split Z into a part explained by the known proportions and a residual, per expression bin and scaling (real-data Figures 1F and 3B).
# Added after the plan: how the residual depends on expression (count-like or proportional noise).
source("analysis/dream/fun.R"); I <- readRDS(file.path(out, "input_s.rds")); R <- readRDS(file.path(out, "proj.rds"))
J <- CJ(dataset = names(I$V), set = c("all", "all-RNA", "coding0", "paper", "coding1"), type = TY, sorted = FALSE)
S <- rbindlist(mclapply(seq_len(nrow(J)), function(i) { n <- J$dataset[i]; q <- R[[J[i, paste(dataset, set, type)]]]; Y <- I$V[[n]][I$sets[[n]][[J$set[i]]], ]; H <- sweep(I$H[[n]], 2, I$s[[n]], "*")
  # weight per gene and sample that maps Y to Z; regression in the scaled space so that columns count as they do in the SVD
  wc <- q$b / sqrt(q$p$c); Z <- sweep(Y * (q$a / sqrt(q$p$r)), 2, wc, "*"); u <- sqrt(q$p$c); X <- cbind(u, t(sweep(H, 2, wc, "*"))); Q <- qr.Q(qr(X))   # the first component is part of the explained space, so residual + explained = total
  mid <- (Z %*% Q) %*% t(Q); Zc <- Z - (Z %*% u) %*% t(u); E <- Z - mid; m <- rowMeans(Y); bin <- cut(m, c(0, .01, .1, 1, 10, 100, 1e7))
  data.table(J[i], bin = bin, noise = rowSums(E^2), total = rowSums(Zc^2))[, .(genes = .N, noise = sum(noise), total = sum(total)), by = .(dataset, set, type, bin)] }, mc.cores = 6))
S[, group := ifelse(grepl("^DS", dataset), "in vitro", "in silico")]; S[, `:=`(share_total = total / sum(total), share_noise = noise / sum(total)), by = .(dataset, set, type)]; fwrite(S, file.path(res, "noise_by_bin.csv"))
cat("noise as % of total variance of Z (mean over datasets)\n"); T <- S[, .(noise = 100 * sum(noise) / sum(total)), by = .(dataset, group, set, type)]; print(dcast(T, group + set ~ type, value.var = "noise", fun.aggregate = function(x) round(mean(x), 1)))
cat("% of total variance held by each bin; and its noise\n"); print(dcast(S[group == "in vitro"], set + type ~ bin, value.var = "share_total", fun.aggregate = function(x) round(100 * mean(x)))); print(dcast(S[group == "in vitro"], set + type ~ bin, value.var = "share_noise", fun.aggregate = function(x) round(100 * mean(x))))
# noise CV^2 against expression, on proportions of the non-RNA genes
C <- rbindlist(lapply(names(I$V), function(n) { Y <- I$V[[n]][I$sets[[n]]$`all-RNA`, ]; H <- sweep(I$H[[n]], 2, I$s[[n]], "*"); Q <- qr.Q(qr(t(H))); e <- rowSums((Y - (Y %*% Q) %*% t(Q))^2) / (ncol(H) - nrow(H)); m <- rowMeans(Y); data.table(dataset = n, mean = m, cv2 = e / m^2) }))
C[, bin := cut(mean, 10^seq(-4, 5, 1))]; cat("median squared coefficient of variation of the residual by mean expression\n"); print(dcast(C, bin ~ dataset, value.var = "cv2", fun.aggregate = function(x) signif(median(x), 2)))
fwrite(C[, .(genes = .N, cv2 = median(cv2)), by = .(dataset, bin)], file.path(res, "residual_cv2.csv"))
