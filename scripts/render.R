# Render only after the exported results have passed the independent checks.
source("scripts/verify.R")
rmarkdown::render("GeneExpressionAnalysis.Rmd", output_dir = "results", quiet = TRUE)
stopifnot(file.size("results/GeneExpressionAnalysis.html") > 0)
