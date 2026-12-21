# Pathway Enrichment Analysis

## Introduction

This vignette shows pathway enrichment analysis with pathdb and the
clusterProfiler package, in two parts:

1.  **Analysis of read counts**: from the raw read counts
    `hypoxia_reads` (Human glioblastoma stem-like cells under hypoxia,
    MRS1220 vs. vehicle, two samples each), we find the differentially
    expressed genes and test them with over-representation analysis
    (ORA) and gene set enrichment analysis (GSEA).
2.  **Analysis of a gene list**: we test `arabidopsis_genes`, 20
    Arabidopsis genes, with ORA and plot the result.

Steps that need a species database or DESeq2 are not run when this
vignette is built; their stored results are shown instead. The
enrichment itself does run: it uses the example data `hypoxia_deseq`
(differentially expressed genes) and `hypoxia_GOBP` (gene sets), so you
can repeat it without a download. All steps, from raw read counts to ORA
and GSEA, are also in one block in the example of
[`?get_DEG`](https://aidanfred24.github.io/pathdb/reference/get_DEG.md).

``` r

library(pathdb)
# BiocManager::install(c("DESeq2", "clusterProfiler"))
```

## Part 1: Analysis of Read Counts

### Preparing the Read Counts

``` r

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

As in iDEP, we first convert the gene IDs and then clean the read
counts.

[`convert_id()`](https://aidanfred24.github.io/pathdb/reference/convert_id.md)
converts the gene symbols to Ensembl IDs, the IDs of the pathway
database, using the dataset name of the species from
[`search_species()`](https://aidanfred24.github.io/pathdb/reference/search_species.md).
As in iDEP, rows of the same gene are summed, and genes that cannot be
converted keep their own IDs (see
[`?convert_id`](https://aidanfred24.github.io/pathdb/reference/convert_id.md)).

``` r

org_dataset <- "hsapiens_gene_ensembl"   # Human, from search_species("Human")
```

``` r

counts <- convert_id(
  genes = rownames(hypoxia_reads),
  data = hypoxia_reads,
  org_dataset = org_dataset,
  keep_unmatched = TRUE  # default; FALSE removes unconverted genes
)
```

[`process_data()`](https://aidanfred24.github.io/pathdb/reference/process_data.md)
then replaces missing values (`missing_value`) and removes genes with
very few reads: a gene is kept if it has at least `min_cpm` counts per
million in at least `n_min_samples` samples.

``` r

counts <- process_data(
  data = counts,
  missing_value = "geneMedian",
  min_cpm = 0.5,
  n_min_samples = 2
)
#> 13,108 of 35,237 genes kept (at least 0.5 counts per million in at least 2 samples); 22,129 genes removed for low counts.
dim(counts)
#> [1] 13108     4
# converted to Ensembl IDs; the others keep their own IDs
sum(grepl("^ENSG", rownames(counts)))
#> [1] 12103
```

### Identifying Differentially Expressed Genes (DEGs)

[`get_DEG()`](https://aidanfred24.github.io/pathdb/reference/get_DEG.md)
compares two groups of samples using DESeq2: the other group against the
reference group (`ref`). Without `groups`, the groups are the column
names without the replicate number; without `ref`, the reference is the
group of the first sample.

The result has the columns of
[`DESeq2::results()`](https://rdrr.io/pkg/DESeq2/man/results.html); we
use the fold change (`log2FoldChange`) and the adjusted p-value
(`padj`). By default (`independent_filtering = TRUE`, as in DESeq2),
genes with very low counts get no adjusted p-value, which gives more
power to the others. With `FALSE`, the p-values of all genes are
adjusted, which usually gives fewer significant genes; this matches iDEP
with “Independent filtering of lower counts” unchecked.

``` r

deg <- get_DEG(
  counts,
  groups = c("MRS1220", "MRS1220", "vehicle", "vehicle"),
  ref = "vehicle",
  independent_filtering = TRUE  # default; FALSE adjusts the p-values of all genes
)
#> MRS1220 vs vehicle: 147 genes with adjusted p-value < 0.05 (89 up, 58 down)
```

The result is the example data `hypoxia_deseq`, which we use from here
on:

``` r

deg <- hypoxia_deseq
head(deg)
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
```

The significant genes have an adjusted p-value below 0.05; genes without
one (`NA`) are not significant. We test the up-regulated genes (positive
`log2FoldChange`) and the down-regulated genes separately, so we make
one list of each.

``` r

sig <- deg[which(deg$padj < 0.05), ]
deg_lists <- list(UP = rownames(sig)[sig$log2FoldChange > 0],
                  DOWN = rownames(sig)[sig$log2FoldChange < 0])
lengths(deg_lists)
#>   UP DOWN 
#>   89   58
```

### Preparing the Gene Sets

The clusterProfiler functions `enricher()` and `GSEA()` need gene sets
in TERM2GENE format: one row per pathway (TERM) and gene (GENE).
[`T2G_prep()`](https://aidanfred24.github.io/pathdb/reference/T2G_prep.md)
makes them from the pathdb database.

Giving all measured genes in `genes` keeps only the genes that could
have been detected, which makes them the background. Without `genes`,
all genes of the species are used. Here we use GO Biological Process
(`"GOBP"`, the default); `category` can also be several categories,
e.g. `c("KEGG", "GOBP")`, and `path_categories(org_dataset)` lists them
all.

``` r

bg_genes <- T2G_prep(
  org_dataset = org_dataset,
  category = "GOBP",
  genes = rownames(deg)
)
```

The result is the example data `hypoxia_GOBP`:

``` r

bg_genes <- hypoxia_GOBP
head(bg_genes)
#>                             description            gene
#> 1 GO:0000012 Single strand break repair ENSG00000137074
#> 2 GO:0000012 Single strand break repair ENSG00000042088
#> 3 GO:0000012 Single strand break repair ENSG00000049167
#> 4 GO:0000012 Single strand break repair ENSG00000109674
#> 5 GO:0000012 Single strand break repair ENSG00000174405
#> 6 GO:0000012 Single strand break repair ENSG00000225830
# number of gene sets and of gene-set/gene pairs
c(pathways = length(unique(bg_genes$description)), pairs = nrow(bg_genes))
#> pathways    pairs 
#>    12168   823119
```

### Over-Representation Analysis (ORA)

ORA tests whether pathways are over-represented (enriched) in a gene
list, such as our lists of up- and down-regulated genes.

We run `enricher()` on both lists, with all measured genes as the
background (`universe`). `minGSSize` and `maxGSSize` limit the size of
the gene sets that are tested. clusterProfiler counts only the genes in
the background; iDEP and ShinyGO count all genes of the genome, so the
same limits remove more gene sets there.

[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) gives the
significant pathways: p-value and adjusted p-value below `pvalueCutoff`,
and q-value below `qvalueCutoff` (default 0.2). We sort them by adjusted
p-value.

``` r

res <- lapply(deg_lists, function(genes) {
  clusterProfiler::enricher(
    gene = genes,
    TERM2GENE = bg_genes,
    universe = rownames(deg),
    pvalueCutoff = 0.1,
    minGSSize = 5,
    maxGSSize = 2000
  )
})

# Significant pathways of each direction, by adjusted p-value
ora <- lapply(res, function(x) {
  result <- as.data.frame(x)
  rownames(result) <- NULL
  result[order(result$p.adjust), ]
})
sapply(ora, nrow)
#>   UP DOWN 
#>   98    5

cols <- c("Description", "GeneRatio", "BgRatio", "FoldEnrichment", "p.adjust")
head(ora$UP[, cols])
#>                                                 Description GeneRatio
#> 1                     GO:0048514 Blood vessel morphogenesis     14/78
#> 2                        GO:0001944 Vasculature development     15/78
#> 3 GO:0051239 Regulation of multicellular organismal process     30/78
#> 4                       GO:0001568 Blood vessel development     14/78
#> 5                                   GO:0001525 Angiogenesis     12/78
#> 6                             GO:0009888 Tissue development     22/78
#>      BgRatio FoldEnrichment    p.adjust
#> 1  430/10847       4.527668 0.004411377
#> 2  523/10847       3.988454 0.004411377
#> 3 1868/10847       2.233364 0.004951116
#> 4  499/10847       3.901598 0.005967928
#> 5  373/10847       4.473912 0.005967928
#> 6 1257/10847       2.433898 0.018976756
head(ora$DOWN[, cols])
#>                                                                               Description
#> 1 GO:1903557 Positive regulation of tumor necrosis factor superfamily cytokine production
#> 2                        GO:0071706 Tumor necrosis factor superfamily cytokine production
#> 3          GO:1903555 Regulation of tumor necrosis factor superfamily cytokine production
#> 4                                       GO:0099010 Modification of postsynaptic structure
#> 5                      GO:0032760 Positive regulation of tumor necrosis factor production
#>   GeneRatio   BgRatio FoldEnrichment   p.adjust
#> 1      5/49  65/10847       17.02826 0.02071975
#> 2      5/49 103/10847       10.74599 0.06437103
#> 3      5/49 103/10847       10.74599 0.06437103
#> 4      3/49  23/10847       28.87400 0.07253021
#> 5      4/49  63/10847       14.05507 0.07253506
```

`GeneRatio` is the number of significant genes in the pathway out of all
significant genes with a pathway; `BgRatio` is the same for the
background; `FoldEnrichment` is their ratio.

### Gene Set Enrichment Analysis (GSEA)

ORA needs a threshold to define the significant genes; GSEA uses all
genes. It tests whether the genes of a pathway tend to be at the top
(positive `NES`) or bottom (negative `NES`) of a ranked gene list.

We rank the genes by `log2FoldChange`, as iDEP does. The DESeq2 Wald
statistic (`stat`) is an alternative that gives less weight to the noisy
fold changes of genes with few reads.

``` r

geneList <- setNames(deg$log2FoldChange, rownames(deg))
geneList <- sort(geneList[!is.na(geneList)], decreasing = TRUE)
head(geneList)
#>  RP13-1032I1.10   RP11-603J24.9    RP11-468E2.4 ENSG00000172578    RP3-382I10.7 
#>        3.995220        3.615023        3.370670        2.892398        2.861379 
#> ENSG00000149646 
#>        2.846619
```

We run `GSEA()` with the same gene sets as ORA. GSEA uses random
permutations, so [`set.seed()`](https://rdrr.io/r/base/Random.html) and
`seed = TRUE` make the result reproducible. The warnings of `GSEA()` are
hidden here; they change only a few borderline pathways.

``` r

set.seed(1)
gsea <- clusterProfiler::GSEA(
  geneList = geneList,
  TERM2GENE = bg_genes,
  pvalueCutoff = 0.1,
  minGSSize = 5,
  maxGSSize = 2000,
  seed = TRUE
)

# Significant pathways, by adjusted p-value
gsea_res <- as.data.frame(gsea)
rownames(gsea_res) <- NULL
nrow(gsea_res)
#> [1] 34
head(gsea_res[order(gsea_res$p.adjust),
              c("Description", "enrichmentScore", "setSize", "NES", "p.adjust")])
#>                                                    Description enrichmentScore
#> 25 GO:0006357 Regulation of transcription by rna polymerase ii       0.3352224
#> 26               GO:0006366 Transcription by rna polymerase ii       0.3275234
#> 1      GO:0009142 Nucleoside triphosphate biosynthetic process      -0.5342077
#> 2  GO:0009201 Ribonucleoside triphosphate biosynthetic process      -0.5329650
#> 7        GO:0009152 Purine ribonucleotide biosynthetic process      -0.4886169
#> 9               GO:0009260 Ribonucleotide biosynthetic process      -0.4672505
#>    setSize       NES     p.adjust
#> 25    1765  1.516899 3.806500e-07
#> 26    1869  1.484166 3.806500e-07
#> 1       97 -2.377494 2.993944e-05
#> 2       90 -2.358314 4.232550e-05
#> 7      113 -2.187175 4.232550e-05
#> 9      128 -2.147934 7.063879e-05
```

ORA and GSEA give complementary views: ORA looks only at the significant
genes, GSEA at the ranking of all genes.

## Part 2: Analysis of a Gene List

Often we only have a list of genes, not read counts. The example gene
list `arabidopsis_genes` has 20 *Arabidopsis thaliana* genes (TAIR IDs)
of flavonoid biosynthesis. Its dataset name, `"athaliana_eg_gene"`
(TAIR10, Ensembl Plants), comes from
`search_species("arabidopsis thaliana")`.

``` r

arabidopsis_genes
#>  [1] "AT2G37040" "AT3G53260" "AT2G30490" "AT1G51680" "AT1G65060" "AT5G13930"
#>  [7] "AT3G55120" "AT3G51240" "AT5G07990" "AT5G08640" "AT5G42800" "AT4G22880"
#> [13] "AT1G61720" "AT5G17050" "AT5G17220" "AT3G59030" "AT1G56650" "AT1G66390"
#> [19] "AT4G09820" "AT5G24520"
```

We make KEGG gene sets with
[`T2G_prep()`](https://aidanfred24.github.io/pathdb/reference/T2G_prep.md)
and test the list with `enricher()`, with the same settings as above.
Here we leave out `universe`, so all genes in the gene sets are the
background. For a list from an experiment, give the measured genes as
`universe`, as in the ORA above.

``` r

kegg_sets <- T2G_prep(org_dataset = "athaliana_eg_gene", category = "KEGG")
head(kegg_sets)

ora <- clusterProfiler::enricher(
  gene = arabidopsis_genes,
  TERM2GENE = kegg_sets,
  pvalueCutoff = 0.1,
  minGSSize = 5,
  maxGSSize = 2000
)

# Significant pathways, by adjusted p-value
result <- as.data.frame(ora)
rownames(result) <- NULL
nrow(result)
cols <- c("Description", "GeneRatio", "BgRatio", "FoldEnrichment", "p.adjust")
result[order(result$p.adjust), cols]
```

    #>                                description      gene
    #> 1 Path:ath00010 Glycolysis/Gluconeogenesis AT1G01090
    #> 2 Path:ath00010 Glycolysis/Gluconeogenesis AT1G09780
    #> 3 Path:ath00010 Glycolysis/Gluconeogenesis AT1G09870
    #> 4 Path:ath00010 Glycolysis/Gluconeogenesis AT1G12000
    #> 5 Path:ath00010 Glycolysis/Gluconeogenesis AT1G13440
    #> 6 Path:ath00010 Glycolysis/Gluconeogenesis AT1G16300
    #> [1] 7
    #>                                                          Description GeneRatio
    #> 1                               Path:ath00941 Flavonoid biosynthesis      9/17
    #> 2                Path:ath01110 Biosynthesis of secondary metabolites     14/17
    #> 3                         Path:ath00940 Phenylpropanoid biosynthesis      5/17
    #> 4  Path:ath00130 Ubiquinone and other terpenoid-quinone biosynthesis      3/17
    #> 5                             Path:ath00360 Phenylalanine metabolism      2/17
    #> 6                               Path:ath04712 Circadian rhythm-plant      2/17
    #> 7 Path:ath00945 Stilbenoid diarylheptanoid and gingerol biosynthesis      1/17
    #>     BgRatio FoldEnrichment     p.adjust
    #> 1   25/6133     129.875294 1.304261e-17
    #> 2 1339/6133       3.771998 8.245741e-07
    #> 3  127/6133      14.203335 5.350663e-05
    #> 4   40/6133      27.057353 3.691798e-04
    #> 5   33/6133      21.864528 6.535077e-03
    #> 6   43/6133      16.779754 9.163371e-03
    #> 7    9/6133      40.084967 3.174186e-02

A pathway with a high `FoldEnrichment` and a small adjusted p-value is
enriched in the gene list. Very large gene sets, e.g. general metabolic
pathways, can be significant with a small `FoldEnrichment`; a smaller
`maxGSSize` removes them.

A lollipop chart shows the result at a glance. FDR is the adjusted
p-value.

``` r

library(ggplot2)
result$Pathway <- sub("^[^ ]+ ", "", result$Description)   # drop the ID
result$Pathway <- reorder(result$Pathway, result$FoldEnrichment)
ggplot(result, aes(FoldEnrichment, Pathway, color = -log10(p.adjust))) +
  geom_segment(aes(x = 0, xend = FoldEnrichment, yend = Pathway),
               linewidth = 1) +
  geom_point(aes(size = Count)) +
  scale_color_gradient(low = "blue", high = "red") +
  labs(x = "Fold Enrichment", y = NULL, size = "Number of genes",
       color = "-log10(FDR)")
```

![Lollipop chart of the KEGG pathways enriched in
arabidopsis_genes](path-enrichment_files/figure-html/lollipop-1.png)
