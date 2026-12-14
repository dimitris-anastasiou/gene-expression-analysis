# Exercise the platform libraries end to end in a fresh directory.
destination <- tempfile()
dir.create(destination)
analyze(read_samples(), destination)
actual <- read.csv(file.path(destination, "summary.csv"))
expected <- read.csv("reports/summary.csv")
stopifnot(identical(actual, expected))

# Recheck annotation alignment and directional consistency on exported tables.
genes <- read.csv(file.path(destination, "genes.csv"))
terms <- read.csv(file.path(destination, "processes.csv"))
stopifnot(!anyDuplicated(genes$id), !anyDuplicated(terms$id))
stopifnot(all(terms$Direction %in% c("Up", "Down")), all(terms$NGenes >= 20 & terms$NGenes <= 500))
stopifnot(all(terms$sign == ifelse(terms$Direction == "Up", 1, -1)))
stopifnot(file.size(file.path(destination, "volcano.png")) > 0)
cat("Passed the complete six-array reference comparison\n")
