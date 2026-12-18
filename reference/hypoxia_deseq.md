# Example Data: DESeq2 Results for the Hypoxia Read Counts

Differentially expressed genes of
[hypoxia_reads](https://aidanfred24.github.io/pathdb/reference/hypoxia_reads.md),
MRS1220 compared with the vehicle control: the result of
[`get_DEG()`](https://aidanfred24.github.io/pathdb/reference/get_DEG.md)
in
[`vignette("path-enrichment", package = "pathdb")`](https://aidanfred24.github.io/pathdb/articles/path-enrichment.md),
made with database release data115. With
[hypoxia_GOBP](https://aidanfred24.github.io/pathdb/reference/hypoxia_GOBP.md)
it lets you run the enrichment analysis of the vignette without
downloading a database.

## Usage

``` r
hypoxia_deseq
```

## Format

A data frame with 13,108 rows (genes, sorted from the most to the least
variable gene) and 6 columns. The row names are Ensembl gene IDs (12,103
genes), or the gene's own ID for the 1,005 genes that could not be
converted.

- baseMean:

  Mean of the normalized counts of all samples.

- log2FoldChange:

  Log2 fold change, MRS1220 vs vehicle.

- lfcSE:

  Standard error of the log2 fold change.

- stat:

  Wald statistic.

- pvalue:

  Wald test p-value.

- padj:

  Benjamini-Hochberg adjusted p-value; `NA` for genes removed by
  independent filtering.

## Source

GEO
[GSE100146](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE100146).

## Details

The read counts were converted with
[`convert_id()`](https://aidanfred24.github.io/pathdb/reference/convert_id.md)
(genes that cannot be converted keep their own IDs, as in iDEP), cleaned
with
[`process_data()`](https://aidanfred24.github.io/pathdb/reference/process_data.md)
(`min_cpm = 0.5`, `n_min_samples = 2`) and compared with DESeq2. 147
genes have an adjusted p-value below 0.05 (89 up, 58 down), as in iDEP.
In pathdb 0.1.0 this dataset was made with release data113 and had
13,818 genes.

## See also

Other example data:
[`arabidopsis_genes`](https://aidanfred24.github.io/pathdb/reference/arabidopsis_genes.md),
[`hypoxia_GOBP`](https://aidanfred24.github.io/pathdb/reference/hypoxia_GOBP.md),
[`hypoxia_T2G`](https://aidanfred24.github.io/pathdb/reference/hypoxia_T2G.md),
[`hypoxia_reads`](https://aidanfred24.github.io/pathdb/reference/hypoxia_reads.md)

## Examples

``` r
head(hypoxia_deseq)
#>                 baseMean log2FoldChange     lfcSE       stat      pvalue
#> ENSG00000167996 325292.7    -0.22557305 0.1047160 -2.1541422 0.031229022
#> ENSG00000026025 271979.3    -0.22881759 0.1073195 -2.1321156 0.032997342
#> ENSG00000106366 169468.8    -0.29927382 0.1160320 -2.5792343 0.009901961
#> ENSG00000156508 216500.0    -0.03177694 0.1215311 -0.2614717 0.793728765
#> ENSG00000111640 175932.2    -0.10685660 0.1224239 -0.8728407 0.382749912
#> ENSG00000034510 123399.1    -0.18469486 0.1302999 -1.4174602 0.156348422
#>                      padj
#> ENSG00000167996 0.3041711
#> ENSG00000026025 0.3076348
#> ENSG00000106366 0.1703853
#> ENSG00000156508 0.9294626
#> ENSG00000111640 0.7229252
#> ENSG00000034510 0.5462389
# significant genes
table(hypoxia_deseq$padj < 0.05)
#> 
#> FALSE  TRUE 
#>  8132   147 
```
