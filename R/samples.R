# Read the six archived samples and check identity before assigning conditions.
read_samples <- function(path = "samples.csv") {
    samples <- read.csv(path, stringsAsFactors = FALSE, colClasses = "character")
    required <- c("sample", "condition", "replicate", "scan", "file", "md5")
    stopifnot(all(required %in% names(samples)), nrow(samples) == 6L, !anyNA(samples))
    stopifnot(!anyDuplicated(samples$sample), !anyDuplicated(samples$file), !anyDuplicated(samples$md5))
    stopifnot(all(samples$condition %in% c("DMSO", "VOR")), all(samples$replicate %in% LETTERS[1:3]))
    stopifnot(length(unique(paste(samples$condition, samples$replicate))) == 6L)

    # Match the identifiers in the filenames to the manifest independently of directory order.
    parts <- strsplit(basename(samples$file), "_", fixed = TRUE)
    stopifnot(all(lengths(parts) == 5L))
    fields <- do.call(rbind, parts)
    stopifnot(all(fields[, 1] == samples$sample), all(fields[, 3] == "PC3"))
    stopifnot(all(fields[, 4] == samples$condition), all(fields[, 5] == paste0(samples$replicate, ".CEL.gz")))
    stopifnot(all(file.exists(samples$file)), all(tools::md5sum(samples$file) == samples$md5))
    rownames(samples) <- samples$sample
    samples
}


# Check embedded scanner identifiers and compute descriptive raw array diagnostics.
raw_qc <- function(samples) {
    rows <- lapply(seq_len(nrow(samples)), function(i) {
        # The scanner stores sample names in UTF-16 big-endian text in the Calvin header.
        handle <- gzfile(samples$file[i], "rb")
        on.exit(close(handle))
        header <- readBin(handle, "raw", n = 65536)
        token <- iconv(samples$scan[i], to = "UTF-16BE", toRaw = TRUE)[[1]]
        stopifnot(length(grepRaw(token, header, fixed = TRUE)) > 0L)
        marker <- if (samples$condition[i] == "DMSO") "_DMSO-" else "_SAHA-"
        stopifnot(grepl(marker, samples$scan[i], fixed = TRUE))

        # Keep flagged features in the summary and report their counts explicitly.
        cel <- affyio::read.celfile(samples$file[i])
        stopifnot(cel$HEADER$cdfName == "HuGene-1_0-st-v1")
        values <- cel$INTENSITY$MEAN
        stopifnot(length(values) == 1050L * 1050L, all(is.finite(values)), all(values >= 0))
        data.frame(sample = samples$sample[i], condition = samples$condition[i],
                   median = median(values), iqr = IQR(values), flagged = nrow(cel$OUTLIERS))
    })
    do.call(rbind, rows)
}
