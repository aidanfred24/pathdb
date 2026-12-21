# Get the Pathways of a Species or of Your Genes

Gives the pathways of a species in one or more categories: all of them,
or only those that contain the given genes. For gene sets to use in an
enrichment analysis, use
[`T2G_prep()`](https://aidanfred24.github.io/pathdb/reference/T2G_prep.md).

## Usage

``` r
get_pathways(
  org_dataset = NULL,
  genes = NULL,
  category = "GOBP",
  keep_genes = FALSE,
  species_id = NULL
)
```

## Arguments

- org_dataset:

  Character. Dataset name of the species from
  [`search_species()`](https://aidanfred24.github.io/pathdb/reference/search_species.md),
  e.g. `"hsapiens_gene_ensembl"` (Human).

- genes:

  Character vector of gene IDs of any type supported by
  [`convert_id()`](https://aidanfred24.github.io/pathdb/reference/convert_id.md).
  If `NULL` (default), all pathways of the categories are returned.

- category:

  Character vector of pathway categories, e.g. `"GOBP"` (default),
  `"KEGG"` or `"GOCC"`. See
  [`path_categories()`](https://aidanfred24.github.io/pathdb/reference/path_categories.md).

- keep_genes:

  Logical. Used only with `genes`. If `FALSE` (default), one row per
  pathway; if `TRUE`, one row per gene and pathway, with the gene in the
  column `gene`.

- species_id:

  Deprecated. Species ID of pathdb 0.1.0, e.g. `96` for Human; use
  `org_dataset` instead (see "Species IDs" in
  [pathdb-deprecated](https://aidanfred24.github.io/pathdb/reference/pathdb-deprecated.md)).

## Value

A data frame with one row per pathway (or per gene and pathway). An
error is raised if no pathway is found.

- gene:

  Ensembl gene ID (only with `keep_genes = TRUE`).

- id, pathwayID:

  Pathway ID (`id` without `genes`, `pathwayID` with `genes`).

- category:

  Pathway category.

- name:

  Full pathway name.

- description:

  Readable pathway name.

- n:

  Number of genes in the pathway.

- memo:

  Web link or note.

- golevel:

  GO level (GO categories only).

## See also

Other pathways:
[`T2G_prep()`](https://aidanfred24.github.io/pathdb/reference/T2G_prep.md),
[`path_categories()`](https://aidanfred24.github.io/pathdb/reference/path_categories.md)

## Examples

``` r
if (FALSE) { # interactive() && curl::has_internet()
# Dataset name of Human, from search_species("Human")
org_dataset <- "hsapiens_gene_ensembl"

# GO Biological Process pathways of the genes in hypoxia_reads
path_info <- get_pathways(org_dataset = org_dataset,
                          genes = rownames(hypoxia_reads),
                          category = "GOBP")
head(path_info)

# All KEGG pathways of Human
kegg <- get_pathways(org_dataset = org_dataset, category = "KEGG")

# Which of these genes is in which KEGG pathway?
get_pathways(org_dataset = org_dataset,
             genes = c("TP53", "BRCA1", "EGFR"),
             category = "KEGG", keep_genes = TRUE)
}
```
