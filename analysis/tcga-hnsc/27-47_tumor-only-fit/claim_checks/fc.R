get_fold_change <- function(profile) {
  sapply(
    colnames(profile),
    \(j) log2((profile[, j] + 1e-7) / (apply(profile[, setdiff(colnames(profile), j)], 1, max) + 1e-7))
  )
}
