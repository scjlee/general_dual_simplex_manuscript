# Render the Figure 1 R Markdown from the repository root.
script <- tempfile(fileext = ".R")
invisible(knitr::purl("figure/fig1/figure1_components.Rmd", output = script,
  documentation = 0, quiet = TRUE))
source(script, local = new.env())
