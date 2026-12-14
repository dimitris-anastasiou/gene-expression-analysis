# Testing

Use the environment in [Usage](usage.md) from the [project root](../README.md). See [Methodology](methodology.md) for the statistical assumptions.


---



## Table of Contents

- [Setup](#setup)
- [Test Suite](#test-suite)
- [Coverage](#coverage)
- [Important Notes](#important-notes)


---



## Setup

The full Debian setup includes lintr and covr. The lightweight tests require R, limma, affyio and Cairo graphics. Run from the checkout root in Bash using a configured R installation.


---



## Test Suite

| File | Checks |
|---|---|
| [statistics.R](../tests/unit/statistics.R) | Known effect directions, shuffled samples, BH adjustment, empty selections, mapping and process membership |
| [arrays.R](../tests/integration/arrays.R) | Real CEL identity, rejected label changes, reference QC and exports |
| [pipeline.R](../tests/full/pipeline.R) | Full normalization, annotation, counts, process signs and rendered volcano plot |

From the repository root with all dependencies installed, run the complete suite or select one level, file or listing.

```bash
Rscript --vanilla scripts/test.R
Rscript --vanilla scripts/test.R --light
Rscript --vanilla scripts/test.R unit
Rscript --vanilla scripts/test.R integration/arrays.R
Rscript --vanilla scripts/test.R --list
```

The lightweight command excludes the full platform run. Empty selections fail. A changed reference count warrants reviewing package versions, inputs and model assumptions before updating any fixture.


---



## Coverage

From the repository root in the full environment, run the code checks and instrument the package functions.

```bash
Rscript --vanilla scripts/quality.R
```

This lints R modules and scripts and collects fresh line counters across all test levels with `covr::file_coverage`. Only `R/` contributes to the denominator. Tests, runner scripts, report code and generated files are excluded. The terminal displays the summary. On a desktop with a browser, open the HTML report from the same directory.

```bash
Rscript --vanilla -e 'browseURL(normalizePath("results/coverage.html"))'
```


---



> ## IMPORTANT NOTES
>
> The [workflow](../.github/workflows/analysis.yml) verifies the complete output tables separately from coverage. Passing the tests establishes reproducibility for this design. It cannot validate assumptions about the experiment.
