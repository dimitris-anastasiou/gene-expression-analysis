#!/bin/sh
set -eu
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends ca-certificates r-base-core r-bioc-oligo r-bioc-affyio \
    r-bioc-limma r-bioc-annotationdbi r-bioc-go.db r-bioc-org.hs.eg.db r-cran-testthat r-cran-covr \
    r-cran-lintr r-cran-dt r-cran-htmlwidgets r-cran-rmarkdown pandoc fonts-dejavu-core r-cran-rsqlite r-cran-dbi
Rscript --vanilla scripts/install.R
