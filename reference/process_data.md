# Clean RNA-seq Read Counts

Prepares raw RNA-seq read counts for differential expression analysis,
for example with DESeq2. The steps are:

1.  If `data` has one character column, use it as row names (gene IDs).

2.  Replace missing values (see `missing_value`).

3.  Round the counts to whole numbers.

4.  Remove genes with low counts: a gene is kept if its counts per
    million (CPM) are at least `min_cpm` in at least `n_min_samples`
    samples. A message tells how many genes are kept and removed.

5.  If `rescale = TRUE` and some counts exceed 2 billion, divide all
    counts by a common factor.

6.  Sort the genes from most to least variable (standard deviation).

## Usage

``` r
process_data(
  data,
  missing_value = "geneMedian",
  min_cpm = 0.5,
  n_min_samples = 1,
  rescale = FALSE
)
```

## Arguments

- data:

  Numeric matrix or data frame of raw read counts: one row per gene and
  one column per sample (at least two), like `hypoxia_reads`.

- missing_value:

  Character. How to replace missing values: `"geneMedian"` (default;
  median of the gene), `"treatAsZero"` (zero) or `"groupMedian"` (median
  of the gene in its sample group, taken from the column names).

- min_cpm:

  Numeric. Minimum counts per million.

- n_min_samples:

  Numeric. Minimum number of samples that reach `min_cpm`.

- rescale:

  Logical. If `TRUE` and some counts exceed 2 billion, divide all counts
  by a common factor.

## Value

A numeric matrix of whole-number counts, with genes in rows (most
variable first) and samples in columns.

## Details

The counts are not normalized or log-transformed. If a sample has only
zeros, steps 4 and 5 are skipped.

As in iDEP, convert the gene IDs with
[`convert_id()`](https://aidanfred24.github.io/pathdb/reference/convert_id.md)
first and then clean the converted counts, so that rows of the same gene
are combined before genes with low counts are removed.

## See also

The example of
[`get_DEG()`](https://aidanfred24.github.io/pathdb/reference/get_DEG.md)
uses this function in the whole analysis of a data frame.

Other enrichment:
[`T2G_prep()`](https://aidanfred24.github.io/pathdb/reference/T2G_prep.md),
[`convert_id()`](https://aidanfred24.github.io/pathdb/reference/convert_id.md),
[`get_DEG()`](https://aidanfred24.github.io/pathdb/reference/get_DEG.md)

## Examples

``` r
# Raw read counts of the example data: genes in rows, 4 samples
dim(hypoxia_reads)
#> [1] 35238     4

# Keep the genes with at least 0.5 counts per million in at least
# 2 samples
counts <- process_data(data = hypoxia_reads,
                       missing_value = "geneMedian",
                       min_cpm = 0.5,
                       n_min_samples = 2)
#> 13,108 of 35,238 genes kept (at least 0.5 counts per million in at least 2 samples); 22,130 genes removed for low counts.
dim(counts)
#> [1] 13108     4
head(counts)
#>          MRS1220_hypoxia_rep1 MRS1220_hypoxia_rep2 vehicle_hypoxia_rep1
#> FTH1                   295557               301342               328799
#> VIM                    250642               247832               269108
#> SERPINE1               155149               147287               165520
#> EEF1A1                 198071               228044               195730
#> GAPDH                  163113               174065               158049
#> TMSB10                 108461               121423               111786
#>          vehicle_hypoxia_rep2
#> FTH1                   379017
#> VIM                    324018
#> SERPINE1               213030
#> EEF1A1                 247176
#> GAPDH                  211711
#> TMSB10                 154518
```
