# Sample identity and methodology

Read this alongside [Results](results.md), [Usage](usage.md) and [Testing](testing.md). Return to the [project overview](../README.md).


---



## Table of Contents

- [Source Records](#source-records)
- [Processing](#processing)
- [Statistical Model](#statistical-model)
- [Process Analysis](#process-analysis)
- [Important Notes](#important-notes)


---



## Source Records

The [manifest](../samples.csv) binds each GEO accession to a relative filename, group, replicate suffix, scanner identifier and MD5 checksum. The files were present at commit `b855750`. The checksums detect accidental changes to these archived inputs.

| Filename label | Scanner header | GEO sample records |
|---|---|---|
| PC3 DMSO | DMSO 1–3 | [GSM4512644](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSM4512644), [GSM4512645](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSM4512645), [GSM4512646](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSM4512646) |
| PC3 VOR | SAHA 1–3 | [GSM4512647](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSM4512647), [GSM4512648](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSM4512648), [GSM4512649](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSM4512649) |

SAHA is another name for vorinostat. The source labels support the recorded comparison. Accession links are provided for provenance. The study protocol, timing, dose and independence of replicates have not been independently confirmed. Check upstream reuse conditions separately from the [code license](../LICENSE).


---



## Processing

[samples.R](../R/samples.R) verifies a complete set of six distinct files and checks scanner labels in the binary headers. Each raw intensity grid has 1,050 rows and 1,050 columns. The audit reports raw medians, interquartile ranges and scanner flag counts.

[analysis.R](../R/analysis.R) uses `pd.hugene.1.0.st.v1` for core-level robust multi-array average (RMA) normalization with oligo. The normalized distributions and sample PCA are descriptive. The workflow retains all six arrays.

Transcript clusters map to Entrez IDs through `hugene10sttranscriptcluster.db`. Discard unmapped and ambiguous assignments, then average log2 expression for multiple clusters mapping to one gene. Match by identifier before aggregation. Gene symbols are display labels only.


---



## Statistical Model

[statistics.R](../R/statistics.R) fits independent group means through an intercept and treatment indicator. The coefficient is mean log2 expression in VOR minus mean log2 expression in DMSO. Limma moderates the variance estimates across features. The analysis assumes independent samples and uses no pairing or batch adjustment.

For each testing family, apply Benjamini–Hochberg correction across that family. Keep adjusted p-values at or below 0.05. Separate positive and negative effects before sorting by adjusted p-value and then absolute effect size. Show at most ten per direction. No minimum fold change is imposed.


---



## Process Analysis

Use human biological process memberships from `org.Hs.eg.db` including inherited GO terms. Intersect each set with the mapped gene universe and retain 20 to 500 distinct genes. CAMERA-PR compares signed moderated t statistics for each set with the rest of the universe. The inter-gene correlation is fixed at 0.01, a modeling assumption.

This replaces the previous Fisher and permutation-based GSEA sections with one directional competitive test. Its output is a direction and adjusted p-value. It does not produce a GSEA normalized enrichment score.


---



> ## IMPORTANT NOTES
>
> Expression direction depends on the contrast. Process direction describes a relative shift in the gene set. Neither establishes pathway activation, inhibition or clinical effects.
