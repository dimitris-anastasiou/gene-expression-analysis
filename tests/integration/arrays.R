# Verify all six source files and detect transposed labels and scan IDs.
manifest <- read_samples()
qc <- raw_qc(manifest)
reference <- read.csv("reports/raw_qc.csv")
stopifnot(isTRUE(all.equal(qc, reference)))
invalid <- manifest
invalid$condition <- rev(invalid$condition)
scratch <- tempfile(fileext = ".csv")
write.csv(invalid, scratch, row.names = FALSE)
stopifnot(inherits(try(read_samples(scratch), silent = TRUE), "try-error"))
invalid <- manifest
invalid$scan <- rev(invalid$scan)
stopifnot(inherits(try(raw_qc(invalid), silent = TRUE), "try-error"))

# Exercise plotting and CSV reports with a small deterministic matrix.
out <- tempfile()
dir.create(out)
set.seed(44)
values <- matrix(rnorm(600), 100, 6, dimnames = list(as.character(1:100), manifest$sample))
plot_qc(values, manifest, file.path(out, "qc.png"))
counts <- export_results(differential(values, manifest), "logFC", "check", out)
stopifnot(counts$tested == 100, file.size(file.path(out, "qc.png")) > 0)
stopifnot(nrow(read.csv(file.path(out, "check.csv"))) == 100L)
cat("Passed array identity, raw QC and export checks\n")
plot_effects(differential(values, manifest), file.path(out, "volcano.png"))
stopifnot(file.size(file.path(out, "volcano.png")) > 0)
