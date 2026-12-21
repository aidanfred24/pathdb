# Make Gene Sets for Enrichment Analysis

Makes gene sets (pathways and their genes) in the TERM2GENE format of
clusterProfiler, for
[`clusterProfiler::enricher()`](https://rdrr.io/pkg/clusterProfiler/man/enricher.html)
and
[`clusterProfiler::GSEA()`](https://rdrr.io/pkg/clusterProfiler/man/GSEA.html).

## Usage

``` r
T2G_prep(
  org_dataset = NULL,
  category = "GOBP",
  genes = NULL,
  term = c("description", "id"),
  species_id = NULL
)
```

## Arguments

- org_dataset:

  Character. Dataset name of the species from
  [`search_species()`](https://aidanfred24.github.io/pathdb/reference/search_species.md),
  e.g. `"hsapiens_gene_ensembl"` (Human).

- category:

  Character vector of pathway categories, e.g. `"GOBP"` (default),
  `"KEGG"` or `"GOCC"`. See
  [`path_categories()`](https://aidanfred24.github.io/pathdb/reference/path_categories.md).
  Many categories give very large gene sets.

- genes:

  Character vector of gene IDs of any type: usually all genes measured
  in the experiment (the background), so that the gene sets contain only
  genes that could be detected. If `NULL` (default), all genes are used.

- term:

  Character. The name of each gene set:

  - `"description"` (default): the pathway name. Pathways with the same
    name (e.g. in two categories) are merged.

  - `"id"`: the pathway ID, which is unique. A third column,
    `description`, is added; use `t2g[, 1:2]` as `TERM2GENE` and
    `unique(t2g[, c(1, 3)])` as `TERM2NAME`.

- species_id:

  Deprecated. Species ID of pathdb 0.1.0, e.g. `96` for Human; use
  `org_dataset` instead (see "Species IDs" in
  [pathdb-deprecated](https://aidanfred24.github.io/pathdb/reference/pathdb-deprecated.md)).

## Value

A data frame with one row per gene and pathway, with the columns
`description` (or `pathwayID` and `description` for `term = "id"`) and
`gene` (Ensembl gene ID). `NULL` with a warning if no pathway is found.

## See also

[`vignette("path-enrichment", package = "pathdb")`](https://aidanfred24.github.io/pathdb/articles/path-enrichment.md)
for the enrichment of a gene list, and the example of
[`get_DEG()`](https://aidanfred24.github.io/pathdb/reference/get_DEG.md)
for the whole analysis of a data frame.

Other pathways:
[`get_pathways()`](https://aidanfred24.github.io/pathdb/reference/get_pathways.md),
[`path_categories()`](https://aidanfred24.github.io/pathdb/reference/path_categories.md)

Other enrichment:
[`convert_id()`](https://aidanfred24.github.io/pathdb/reference/convert_id.md),
[`get_DEG()`](https://aidanfred24.github.io/pathdb/reference/get_DEG.md),
[`process_data()`](https://aidanfred24.github.io/pathdb/reference/process_data.md)

## Examples

``` r
if (FALSE) { # interactive() && curl::has_internet()
# Uses the Human database (about 1.2 GB download the first time)

# Dataset name of Human, from search_species("Human")
org_dataset <- "hsapiens_gene_ensembl"

# KEGG gene sets of Human
gene_sets <- T2G_prep(org_dataset = org_dataset, category = "KEGG")
head(gene_sets)

# Only the genes measured in hypoxia_reads (the background)
gene_sets <- T2G_prep(org_dataset = org_dataset, category = "KEGG",
                      genes = rownames(hypoxia_reads))

# Pathway IDs as names: use t2g[, 1:2] as TERM2GENE and
# unique(t2g[, c(1, 3)]) as TERM2NAME in clusterProfiler
t2g <- T2G_prep(org_dataset = org_dataset, category = "KEGG", term = "id")
head(t2g)
}
```
