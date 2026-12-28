# Corner names of the discussion figures (48, 56, 58, 68). Only Immune, Fibroblast, Muscle, HPV-associated, NRF2 and Technical are named.
# All other corners are C1, C2, ... without gaps within each fit. The numbers do not match between fits (user, 2026-12-28).
# Order of the numbers: the former names, which were matched between fits. For tumors + normals, 99% filter, k = 12, this gives C1 to C6 of Figure 5.
CORNER_COLORS <- c(
  "Immune" = "#1F77B4", "Fibroblast" = "#2CA02C", "Muscle" = "#8B0000", "HPV-associated" = "#D62728", "NRF2 + HPV" = "#B0479E", "NRF2" = "#8E5BBF", "Technical" = "#4D4D4D",
  "C1" = "#7B4B2A", "C2" = "#F28E1C", "C3" = "#D9B300", "C4" = "#E377C2", "C5" = "#00806A", "C6" = "#17BECF",
  "C7" = "#5C6BC0", "C8" = "#9BBF3B", "C9" = "#C49A6C", "C10" = "#F28B8B", "C11" = "#4F7F8F", "C12" = "#6B6B1E"
)
CORNER_NOTE <- "C numbers are given within each panel; the same number in two panels need not be the same corner."

# Labels of one fit. "C6 + HPV" is the HPV corner (AUC 0.86 and 0.91) of the two fits without another one; other names with C and "+" get a number.
renumber_corners <- function(label) {
  if (!"HPV-associated" %in% label) label[label == "C6 + HPV"] <- "HPV-associated"
  free <- which(!label %in% c("Immune", "Fibroblast", "Muscle", "HPV-associated", "NRF2 + HPV", "NRF2", "Technical"))
  former <- as.integer(sub("^C([0-9]+).*$", "\\1", label[free]))
  label[free] <- paste0("C", rank(former, ties.method = "first"))
  stopifnot(!anyNA(former), !anyDuplicated(label), all(label %in% names(CORNER_COLORS)))
  label
}
