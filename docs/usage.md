# Usage

See the [README](../README.md) for the Docker build, [Methodology](methodology.md) for the analysis and [Testing](testing.md) for software verification.


---



## Table of Contents

- [Environment](#environment)
- [Analysis Commands](#analysis-commands)
- [Outputs](#outputs)
- [Important Notes](#important-notes)


---



## Environment

The [Dockerfile](../Dockerfile) uses Debian 13. The [setup script](../scripts/setup.sh) installs R, limma, oligo, annotation databases, report tools and checks. The [annotation installer](../scripts/install.R) uses the Bioconductor 3.20 data repository for the two HuGene packages. Package versions can change within a release. Keep the generated session information with the report.

Alternatively, from a fresh Debian 13 environment with root access, network access and this checkout as the working directory, run the setup script once.

```bash
sh scripts/setup.sh
```

Run the remaining commands as a regular user in the configured environment.


---



## Analysis Commands

From the repository root with the dependencies installed, run the audit first. The audit reads all raw intensities and requires only R and affyio.

```bash
Rscript --vanilla scripts/run.R audit
```

For a complete run in the same directory, use the full environment.

```bash
Rscript --vanilla scripts/run.R full
Rscript --vanilla scripts/render.R
```

The second command rechecks counts, adjustment and directional membership before rendering. These commands also run together as `make analysis`.


---



## Outputs

| Path under `results/` | Contents |
|---|---|
| `raw_qc.csv` | Raw diagnostics in manifest order |
| `qc.png`, `volcano.png` | Normalized distributions, sample PCA and gene effects |
| `transcripts.csv`, `genes.csv`, `processes.csv` | All tests within each family |
| `*_up.csv`, `*_down.csv` | Up to ten qualifying rows per direction |
| `summary.csv` | Tested and selected counts |
| `session.txt` | R and loaded package versions |
| `GeneExpressionAnalysis.html` | Self-contained review report |

The [workflow](../.github/workflows/analysis.yml) uploads results as `expression-report` after successful execution. See [Results](results.md) for the reference counts.


---



> ## IMPORTANT NOTES
>
> Each run writes to the same directory. Inspect the command exit status before using existing results. Running the audit alone does not refresh the differential expression tables.
