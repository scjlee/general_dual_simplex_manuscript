# Size factor s = coding (non-MT) total of each sample. TPM includes rRNA, whose content differs between samples, so coding genes follow W H diag(s) and not W H.
# Two finer models were tried and dropped: a free s per sample (not identifiable in DS1-DS3) and one RNA content per cell type fitted to the true H
# (lowered the residual share only from 0.08-0.19 to 0.07-0.19, with contents that disagreed between datasets).
source("figure/fig4A/source/fun.R"); I <- readRDS(file.path(out, "input.rds")); g <- I$anno$coding & !I$anno$MT
I$s <- lapply(I$V, function(V) { t <- colSums(V[g, ]); t / mean(t) }); saveRDS(I, file.path(out, "input_s.rds"))
t <- rbindlist(lapply(names(I$V), function(n) { V <- I$V[[n]]; Y <- V[g & rowMeans(V) >= 10, ]; Y <- Y / rowMeans(Y); H <- I$H[[n]]; rs <- function(s) { Q <- qr.Q(qr(t(H) * s)); sum((Y - (Y %*% Q) %*% t(Q))^2) / sum((Y - 1)^2) }
  data.table(dataset = n, rrna_share_min = min(colSums(V[I$anno$RNA, ]) / colSums(V)), rrna_share_max = max(colSums(V[I$anno$RNA, ]) / colSums(V)), s_min = min(I$s[[n]]), s_max = max(I$s[[n]]), resid_without = rs(rep(1, ncol(V))), resid_with = rs(I$s[[n]])) }))
fwrite(t, file.path(res, "size_factors.csv")); print(t, digits = 2)
