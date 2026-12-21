# List the Pathway Categories of a Species

Lists the pathway categories of a species, such as `"KEGG"`, `"GOBP"` or
`"Curated.Reactome"`. Use these names in the `category` argument of
[`get_pathways()`](https://aidanfred24.github.io/pathdb/reference/get_pathways.md)
and
[`T2G_prep()`](https://aidanfred24.github.io/pathdb/reference/T2G_prep.md).
Names can differ between species and sources; STRING-db species, for
example, use `"Reactome Pathways"`.

## Usage

``` r
path_categories(org_dataset = NULL, species_id = NULL)
```

## Arguments

- org_dataset:

  Character. Dataset name of the species from
  [`search_species()`](https://aidanfred24.github.io/pathdb/reference/search_species.md),
  e.g. `"hsapiens_gene_ensembl"` (Human).

- species_id:

  Deprecated. Species ID of pathdb 0.1.0, e.g. `96` for Human; use
  `org_dataset` instead (see "Species IDs" in
  [pathdb-deprecated](https://aidanfred24.github.io/pathdb/reference/pathdb-deprecated.md)).

## Value

A data frame with one column, `category`, sorted alphabetically. Common
names are `GOBP`, `GOMF` and `GOCC` (Gene Ontology biological process,
molecular function and cellular component) and `KEGG`; other names have
a prefix such as `Curated.`, `TF.Target.`, `miRNA.Target.` or `PPI.`.

## See also

Other pathways:
[`T2G_prep()`](https://aidanfred24.github.io/pathdb/reference/T2G_prep.md),
[`get_pathways()`](https://aidanfred24.github.io/pathdb/reference/get_pathways.md)

## Examples

``` r
if (FALSE) { # interactive() && curl::has_internet()
# Dataset name of Human, from search_species("Human")
org_dataset <- "hsapiens_gene_ensembl"

# Pathway categories of Human
categories <- path_categories(org_dataset = org_dataset)
head(categories)

# The categories table has the same names and the size of each category
head(get_table(org_dataset, "categories"))
}
```
