# Recompute every discovery count and check the directions of the exported shortlists.
counts <- read.csv("results/summary.csv")
stopifnot(identical(counts$level, c("transcripts", "genes", "processes")))
for (level in counts$level) {
    read_result <- function(name) {
        read.csv(file.path("results", paste0(name, ".csv")), colClasses = c(id = "character"))
    }
    result <- read_result(level)
    row <- counts[counts$level == level, ]
    effect <- if (level == "processes") result$sign else result$logFC
    raw_p <- if (level == "processes") result$PValue else result$P.Value
    stopifnot(nrow(result) == row$tested, !anyDuplicated(result$id), all(is.finite(effect)))
    stopifnot(all(is.finite(raw_p)), isTRUE(all.equal(result$adj.P.Val, p.adjust(raw_p, "BH"))))
    for (direction in c("up", "down")) {
        positive <- if (direction == "up") effect > 0 else effect < 0
        expected <- result$id[positive & result$adj.P.Val <= 0.05]
        hits <- read_result(paste0(level, "_", direction))
        stopifnot(length(expected) == row[[direction]], nrow(hits) == min(10, length(expected)))
        stopifnot(all(hits$id %in% expected))
    }
    message(sprintf("::notice title=%s::%d tested, %d up, %d down", level, row$tested, row$up, row$down))
}
stopifnot(file.size("results/qc.png") > 0)
