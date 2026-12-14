# Install the two platform data packages missing from Debian's Bioconductor set.
packages <- c("pd.hugene.1.0.st.v1", "hugene10sttranscriptcluster.db")
options(timeout = 600)
repository <- "https://bioconductor.org/packages/3.20/data/annotation"
install.packages(packages, repos = repository, dependencies = FALSE, type = "source")
stopifnot(all(vapply(packages, requireNamespace, logical(1), quietly = TRUE)))
