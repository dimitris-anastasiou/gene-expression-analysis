# Test direction, sample alignment and adjustment independently of the real experiment.
set.seed(42)
design_samples <- data.frame(sample = paste0("s", 1:6), condition = rep(c("DMSO", "VOR"), each = 3))
x <- matrix(rnorm(600), 100, 6, dimnames = list(as.character(1:100), design_samples$sample))
x[1, 4:6] <- x[1, 4:6] + 10
x[2, 4:6] <- x[2, 4:6] - 10
result <- differential(x, design_samples)
stopifnot(result$logFC[1] > 0, result$logFC[2] < 0)
stopifnot(isTRUE(all.equal(result$adj.P.Val, p.adjust(result$P.Value, method = "BH"))))
stopifnot(inherits(try(differential(x[, 6:1], design_samples), silent = TRUE), "try-error"))
permutation <- c(4, 2, 6, 1, 3, 5)
shuffled <- differential(x[, permutation], design_samples[permutation, ])
stopifnot(isTRUE(all.equal(result$logFC, shuffled$logFC)))

# Test that strength and direction are separate and that zero hits are valid.
toy <- data.frame(id = 1:5, logFC = c(-3, 2, 1, 10, 0), adj.P.Val = c(0.05, 0.01, 0.02, 0.9, NA))
hits <- directional(toy, "logFC")
stopifnot(identical(hits$up$id, 2:3), identical(hits$down$id, 1L))
stopifnot(nrow(directional(toy, "logFC", 0.001)$up) == 0L)

# Discard ambiguous probes and align shuffled mappings by identifier.
mapping <- data.frame(PROBEID = c("3", "1", "2", "3", "4"), ENTREZID = c("a", "a", "a", "b", NA))
collapsed <- gene_expression(x, mapping)
stopifnot(identical(rownames(collapsed), "a"), all.equal(collapsed[1, ], colMeans(x[1:2, ])))
sets <- list(first = as.character(1:30), second = as.character(40:80), tiny = "1")
terms <- enrichment(result, sets)
stopifnot(setequal(terms$id, c("first", "second")), all(terms$sign %in% c(-1, 1)))
cat("Passed contrast, adjustment, direction, annotation and gene set checks\n")
