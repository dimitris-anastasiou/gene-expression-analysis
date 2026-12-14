# Read the manifest in its specified order and normalize whole-transcript arrays.
normalize_arrays <- function(samples) {
    raw <- oligo::read.celfiles(samples$file, pkgname = "pd.hugene.1.0.st.v1", verbose = FALSE)
    stopifnot(identical(basename(Biobase::sampleNames(raw)), basename(samples$file)))
    normalized <- oligo::rma(raw, target = "core")
    expression <- Biobase::exprs(normalized)
    stopifnot(identical(colnames(expression), Biobase::sampleNames(raw)))
    colnames(expression) <- samples$sample
    expression
}


# Render sample distributions and principal components without excluding samples.
plot_qc <- function(expression, samples, path) {
    fit <- prcomp(t(expression), center = TRUE, scale. = FALSE)
    variance <- 100 * fit$sdev^2 / sum(fit$sdev^2)
    labels <- paste(samples$condition, samples$replicate, sep = "-")
    colors <- ifelse(samples$condition == "VOR", "#B34328", "#126377")
    png(path, width = 1350, height = 630, res = 115, type = "cairo")
    on.exit(dev.off())
    par(mfrow = c(1, 2), mar = c(6, 5, 4, 1))
    boxplot(expression, names = labels, las = 2, col = colors, outline = FALSE,
            ylab = "Log2 expression", main = "RMA distributions")
    plot(fit$x[, 1:2], col = colors, pch = 19, cex = 1.5,
         xlab = sprintf("PC1 (%.1f%%)", variance[1]), ylab = sprintf("PC2 (%.1f%%)", variance[2]),
         main = "Sample projection", ylim = range(fit$x[, 2]) + c(-1, 1) * diff(range(fit$x[, 2])) * 0.15)
    text(fit$x[, 1:2], labels = labels, pos = 3, cex = 0.8, xpd = TRUE)
}


# Export complete results and direction-specific summaries without padding short lists.
export_results <- function(table, effect, prefix, directory) {
    write.csv(table, file.path(directory, paste0(prefix, ".csv")), row.names = FALSE)
    selected <- directional(table, effect)
    for (direction in names(selected)) {
        filename <- paste0(prefix, "_", direction, ".csv")
        write.csv(head(selected[[direction]], 10), file.path(directory, filename), row.names = FALSE)
    }
    data.frame(level = prefix, tested = nrow(table), up = nrow(selected$up), down = nrow(selected$down))
}


# Run the full platform-specific analysis and retain an audit trail of all tested features.
analyze <- function(samples, directory) {
    expression <- normalize_arrays(samples)
    plot_qc(expression, samples, file.path(directory, "qc.png"))
    probes <- differential(expression, samples)

    # Resolve probe IDs using the HuGene 1.0 ST transcript cluster database.
    annotation <- hugene10sttranscriptcluster.db::hugene10sttranscriptcluster.db
    mapping <- AnnotationDbi::select(annotation, keys = rownames(expression),
                                     keytype = "PROBEID", columns = "ENTREZID")
    genes <- differential(gene_expression(expression, mapping), samples)
    human <- org.Hs.eg.db::org.Hs.eg.db
    valid <- intersect(genes$id, AnnotationDbi::keys(human, keytype = "ENTREZID"))
    symbols <- AnnotationDbi::mapIds(human, keys = valid, keytype = "ENTREZID",
                                     column = "SYMBOL", multiVals = "asNA")
    genes$symbol <- unname(symbols[genes$id])
    plot_effects(genes, file.path(directory, "volcano.png"))

    # Include inherited process annotations and count a gene once per term.
    go <- AnnotationDbi::select(human, keys = valid, keytype = "ENTREZID", columns = c("GOALL", "ONTOLOGYALL"))
    bp <- unique(subset(go, ONTOLOGYALL == "BP", select = c("ENTREZID", "GOALL")))
    processes <- enrichment(genes, split(bp$ENTREZID, bp$GOALL))
    terms <- AnnotationDbi::mapIds(GO.db::GO.db, keys = processes$id, keytype = "GOID", column = "TERM")
    processes$term <- unname(terms[processes$id])

    # Record separate multiple-testing families for probes, genes and processes.
    counts <- rbind(export_results(probes, "logFC", "transcripts", directory),
                    export_results(genes, "logFC", "genes", directory),
                    export_results(processes, "sign", "processes", directory))
    write.csv(counts, file.path(directory, "summary.csv"), row.names = FALSE)
    writeLines(capture.output(sessionInfo()), file.path(directory, "session.txt"))
    print(counts)
}

# Show effect size and adjusted evidence separately without hiding nonsignificant rows.
plot_effects <- function(table, path) {
    stopifnot(all(is.finite(table$logFC)), all(is.finite(table$adj.P.Val)))
    colors <- rep("#9AA4AD80", nrow(table))
    significant <- table$adj.P.Val <= 0.05
    colors[significant & table$logFC > 0] <- "#B3432880"
    colors[significant & table$logFC < 0] <- "#12637780"
    png(path, width = 1050, height = 750, res = 120, type = "cairo")
    on.exit(dev.off())
    plot(table$logFC, -log10(pmax(table$adj.P.Val, .Machine$double.xmin)), pch = 16,
         cex = 0.55, col = colors, xlab = "Log2 fold change (VOR minus DMSO)",
         ylab = "-log10 BH-adjusted p-value", main = "Gene-level expression differences")
    abline(v = 0, h = -log10(0.05), lty = 2, col = "#39434A")
}
