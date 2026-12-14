# Reference results

The [reference run](https://github.com/dimitris-anastasiou/gene-expression-analysis/actions/runs/49202314058) completed the analysis, verified the tables and rendered the report. The [reference counts](../reports/summary.csv) are regression fixtures for subsequent runs. See [Methodology](methodology.md), [Usage](usage.md), [Testing](testing.md) and the [README](../README.md).


---



## Table of Contents

- [Raw Arrays](#raw-arrays)
- [Adjusted Results](#adjusted-results)
- [Important Notes](#important-notes)


---



## Raw Arrays

The [raw audit](../reports/raw_qc.csv) covers all six CEL files. Median raw intensities range from 74 to 93 and interquartile ranges from 155 to 197. Scanner flags range from 20,994 to 27,788 cells per array. Flagged cells alone do not establish that an array should be removed.


---



## Adjusted Results

| Testing family | Tested | Higher in VOR | Lower in VOR |
|---|---:|---:|---:|
| Core transcript clusters | 33,297 | 3,035 | 4,335 |
| Mapped genes | 18,866 | 3,020 | 3,509 |
| GO biological processes | 4,218 | 343 | 380 |

All counts use a within-family adjusted p-value cutoff of 0.05. For processes, higher and lower refer to the direction of competitive enrichment. Gene and transcript counts are different units and cannot be added.

The report includes normalized boxplots, a sample PCA, a volcano plot and direction-specific tables. Full CSV files let readers inspect estimates beyond the displayed shortlists.


---



> ## IMPORTANT NOTES
>
> With three arrays per condition, an unmodeled batch difference could affect the entire comparison. The counts depend on the supplied annotations and design. They are not an independent replication.
