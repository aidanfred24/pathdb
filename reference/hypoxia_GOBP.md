# Example Data: GO Biological Process Gene Sets for the Hypoxia Genes

GO Biological Process gene sets in the TERM2GENE format of
clusterProfiler, for the genes of
[hypoxia_deseq](https://aidanfred24.github.io/pathdb/reference/hypoxia_deseq.md):
the result of
`T2G_prep("hsapiens_gene_ensembl", "GOBP", genes = rownames(hypoxia_deseq))`
with database release data115. The ORA and GSEA of
[`vignette("path-enrichment", package = "pathdb")`](https://aidanfred24.github.io/pathdb/articles/path-enrichment.md)
use it.

## Usage

``` r
hypoxia_GOBP
```

## Format

A data frame with 823,119 rows (one per gene and gene set; 12,168 gene
sets) and 2 columns:

- description:

  Gene set name, with its GO ID.

- gene:

  Ensembl gene ID.

## See also

Other example data:
[`arabidopsis_genes`](https://aidanfred24.github.io/pathdb/reference/arabidopsis_genes.md),
[`hypoxia_T2G`](https://aidanfred24.github.io/pathdb/reference/hypoxia_T2G.md),
[`hypoxia_deseq`](https://aidanfred24.github.io/pathdb/reference/hypoxia_deseq.md),
[`hypoxia_reads`](https://aidanfred24.github.io/pathdb/reference/hypoxia_reads.md)

## Examples

``` r
head(hypoxia_GOBP)
#>                             description            gene
#> 1 GO:0000012 Single strand break repair ENSG00000137074
#> 2 GO:0000012 Single strand break repair ENSG00000042088
#> 3 GO:0000012 Single strand break repair ENSG00000049167
#> 4 GO:0000012 Single strand break repair ENSG00000109674
#> 5 GO:0000012 Single strand break repair ENSG00000174405
#> 6 GO:0000012 Single strand break repair ENSG00000225830
# size of the gene sets
summary(as.vector(table(hypoxia_GOBP$description)))
#>     Min.  1st Qu.   Median     Mean  3rd Qu.     Max. 
#>     1.00     3.00     8.00    67.65    28.00 10847.00 
```
