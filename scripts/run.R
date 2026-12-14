# Run from the repository root. The audit mode only requires affyio.
source("R/samples.R")
source("R/statistics.R")
source("R/analysis.R")
options(stringsAsFactors = FALSE)
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 1L, args %in% c("audit", "full"))
samples <- read_samples()
qc <- raw_qc(samples)
print(qc)
dir.create("results", showWarnings = FALSE)
write.csv(qc, "results/raw_qc.csv", row.names = FALSE)
if (args == "full") {
    analyze(samples, "results")
}
