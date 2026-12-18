# Example Data: KEGG Gene Sets for the Hypoxia Genes

KEGG gene sets in the TERM2GENE format of clusterProfiler, for the genes
of
[hypoxia_deseq](https://aidanfred24.github.io/pathdb/reference/hypoxia_deseq.md):
the result of
`T2G_prep("hsapiens_gene_ensembl", "KEGG", genes = rownames(hypoxia_deseq))`
with database release data115. In pathdb 0.1.0 it was made with release
data113 and had 25,291 rows.

## Usage

``` r
hypoxia_T2G
```

## Format

A data frame with 24,314 rows (one per gene and pathway; 367 pathways)
and 2 columns:

- description:

  Pathway name, with its KEGG ID.

- gene:

  Ensembl gene ID.

## See also

Other example data:
[`arabidopsis_genes`](https://aidanfred24.github.io/pathdb/reference/arabidopsis_genes.md),
[`hypoxia_GOBP`](https://aidanfred24.github.io/pathdb/reference/hypoxia_GOBP.md),
[`hypoxia_deseq`](https://aidanfred24.github.io/pathdb/reference/hypoxia_deseq.md),
[`hypoxia_reads`](https://aidanfred24.github.io/pathdb/reference/hypoxia_reads.md)

## Examples

``` r
head(hypoxia_T2G)
#>                                description            gene
#> 1 Path:hsa00010 Glycolysis/Gluconeogenesis ENSG00000117448
#> 2 Path:hsa00010 Glycolysis/Gluconeogenesis ENSG00000197894
#> 3 Path:hsa00010 Glycolysis/Gluconeogenesis ENSG00000143891
#> 4 Path:hsa00010 Glycolysis/Gluconeogenesis ENSG00000150768
#> 5 Path:hsa00010 Glycolysis/Gluconeogenesis ENSG00000091140
#> 6 Path:hsa00010 Glycolysis/Gluconeogenesis ENSG00000074800
```
