# Fit the same explicit VOR minus DMSO contrast at every stage.
differential <- function(expression, samples) {
    stopifnot(is.matrix(expression), all(is.finite(expression)), !anyDuplicated(rownames(expression)))
    stopifnot(!is.null(rownames(expression)), identical(colnames(expression), samples$sample))

    # Make the control the reference and verify that both groups are present.
    treatment <- factor(samples$condition, levels = c("DMSO", "VOR"))
    stopifnot(!anyNA(treatment), all(table(treatment) >= 2))
    design <- model.matrix(~ treatment)
    fit <- limma::eBayes(limma::lmFit(expression, design))
    table <- limma::topTable(fit, coef = "treatmentVOR", number = Inf, sort.by = "none", adjust.method = "BH")
    data.frame(id = rownames(table), table, row.names = NULL)
}


# Rank significant effects within each direction. Keep empty results empty.
directional <- function(table, effect, alpha = 0.05) {
    stopifnot(alpha > 0, alpha < 1, effect %in% names(table))
    keep <- is.finite(table$adj.P.Val) & table$adj.P.Val <= alpha & is.finite(table[[effect]])
    selected <- table[keep, , drop = FALSE]
    selected <- selected[order(selected$adj.P.Val, -abs(selected[[effect]])), , drop = FALSE]
    list(up = selected[selected[[effect]] > 0, , drop = FALSE],
         down = selected[selected[[effect]] < 0, , drop = FALSE])
}


# Match by probe ID and retain only unambiguous gene assignments.
gene_expression <- function(expression, mapping) {
    mapping <- unique(mapping[!is.na(mapping$ENTREZID), c("PROBEID", "ENTREZID")])
    ambiguous <- duplicated(mapping$PROBEID) | duplicated(mapping$PROBEID, fromLast = TRUE)
    mapping <- mapping[!ambiguous, , drop = FALSE]
    genes <- mapping$ENTREZID[match(rownames(expression), mapping$PROBEID)]
    keep <- !is.na(genes)
    stopifnot(any(keep))

    # Average log expression for transcript clusters assigned to the same gene.
    total <- rowsum(expression[keep, , drop = FALSE], genes[keep])
    total / as.numeric(table(genes[keep])[rownames(total)])
}


# Test GO biological processes using signed moderated statistics and BH correction.
enrichment <- function(table, sets) {
    scores <- setNames(table$t, table$id)
    stopifnot(all(is.finite(scores)), !anyDuplicated(names(scores)))
    index <- limma::ids2indices(sets, names(scores))
    index <- index[lengths(index) >= 20 & lengths(index) <= 500]
    stopifnot(length(index) >= 2L)

    # Use the full mapped gene universe and a predeclared correlation assumption.
    result <- limma::cameraPR(scores, index, inter.gene.cor = 0.01)
    result$id <- rownames(result)
    result$adj.P.Val <- p.adjust(result$PValue, method = "BH")
    result$sign <- ifelse(result$Direction == "Up", 1, -1)
    result
}
