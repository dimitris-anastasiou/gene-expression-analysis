# PC3 Gene Expression Analysis

Compare three VOR-labeled and three DMSO-labeled Affymetrix Human Gene 1.0 ST arrays. The analysis uses a single VOR minus DMSO contrast for transcript clusters, genes and Gene Ontology biological processes.

- **Sample identity.** Verify the six files against a manifest, embedded scanner identifiers, platform and checksums.
- **Expression.** Normalize whole-transcript arrays with oligo, then estimate log2 differences with limma.
- **Interpretation.** Separate effect direction from statistical significance. Report adjusted results, diagnostic plots and environment details.

| Document | Contents |
|---|---|
| [Methodology](docs/methodology.md) | Sample provenance, assumptions, annotation and statistical tests |
| [Results](docs/results.md) | Verified counts, quality checks and interpretation |
| [Usage](docs/usage.md) | Container setup, analysis commands and outputs |
| [Testing](docs/testing.md) | Regression tests, lint and coverage |


---



## Table of Contents

- [Installation](#installation)
- [Usage](#usage)
- [Important Notes](#important-notes)


---



## Installation

Install Git and Docker. From the parent directory for the checkout, run these commands in Bash.

```bash
git clone --branch dev https://github.com/dimitris-anastasiou/gene-expression-analysis.git
cd gene-expression-analysis
docker build -t pc3-analysis .
```

The image uses Debian 13 and the platform annotation packages specified in [setup](scripts/setup.sh). See [Usage](docs/usage.md) for the equivalent R environment.


---



## Usage

From the repository root after building the image, create a local results directory and render the report.

```bash
mkdir -p results
docker run --rm -v "$PWD/results:/project/results" pc3-analysis
```

Open `results/GeneExpressionAnalysis.html`. The [summary](reports/summary.csv) records the reference counts for comparison.


---



> ## IMPORTANT NOTES
>
> The filenames identify PC3, and the embedded scanner names distinguish DMSO from SAHA. The original pancreatic cell and BET inhibitor description lacked supporting evidence. The expression differences are exploratory.
