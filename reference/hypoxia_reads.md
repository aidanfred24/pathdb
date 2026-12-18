# Example Data: RNA-seq Read Counts of Human Cells under Hypoxia

Raw RNA-seq read counts of Human glioblastoma stem-like cells (U87MG
cell line) under hypoxia, treated with MRS1220 (an A3 adenosine receptor
antagonist) or a vehicle control, two samples each. Your own read counts
should have the same layout: one row per gene, one column per sample.

## Usage

``` r
hypoxia_reads
```

## Format

A data frame with 35,238 rows (genes, named by gene symbol) and 4
columns (samples) of read counts:

- MRS1220_hypoxia_rep1, MRS1220_hypoxia_rep2:

  Treated with MRS1220, replicates 1 and 2.

- vehicle_hypoxia_rep1, vehicle_hypoxia_rep2:

  Vehicle control, replicates 1 and 2.

## Source

GEO
[GSE100146](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE100146).

## See also

The example of
[`get_DEG()`](https://aidanfred24.github.io/pathdb/reference/get_DEG.md)
uses it for a complete enrichment analysis.

Other example data:
[`arabidopsis_genes`](https://aidanfred24.github.io/pathdb/reference/arabidopsis_genes.md),
[`hypoxia_GOBP`](https://aidanfred24.github.io/pathdb/reference/hypoxia_GOBP.md),
[`hypoxia_T2G`](https://aidanfred24.github.io/pathdb/reference/hypoxia_T2G.md),
[`hypoxia_deseq`](https://aidanfred24.github.io/pathdb/reference/hypoxia_deseq.md)

## Examples

``` r
dim(hypoxia_reads)
#> [1] 35238     4
head(hypoxia_reads)
#>         MRS1220_hypoxia_rep1 MRS1220_hypoxia_rep2 vehicle_hypoxia_rep1
#> A1BG                       9                   11                    4
#> A1CF                       6                    1                    4
#> A2M                        0                    0                    1
#> A2ML1                      1                    1                    0
#> A2MP1                      0                    2                    0
#> A3GALT2                    0                    0                    0
#>         vehicle_hypoxia_rep2
#> A1BG                       6
#> A1CF                       2
#> A2M                        0
#> A2ML1                      1
#> A2MP1                      0
#> A3GALT2                    1
```
