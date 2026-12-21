# List the Tables of a Species Database

Lists the tables in the database of a species. The tables are described
in
[`get_table()`](https://aidanfred24.github.io/pathdb/reference/get_table.md).

## Usage

``` r
list_tables(org_dataset = NULL, species_id = NULL)
```

## Arguments

- org_dataset:

  Character. Dataset name of the species from
  [`search_species()`](https://aidanfred24.github.io/pathdb/reference/search_species.md),
  e.g. `"hsapiens_gene_ensembl"` (Human). If `NULL` (default), the
  tables of the species list (as in pathdb 0.1.0).

- species_id:

  Deprecated. Species ID of pathdb 0.1.0, e.g. `96` for Human; use
  `org_dataset` instead (see "Species IDs" in
  [pathdb-deprecated](https://aidanfred24.github.io/pathdb/reference/pathdb-deprecated.md)).

## Value

A character vector of table names. Not all species have the same tables;
for example, `source` exists only for some species.

## See also

Other database access:
[`connect_database()`](https://aidanfred24.github.io/pathdb/reference/connect_database.md),
[`get_table()`](https://aidanfred24.github.io/pathdb/reference/get_table.md),
[`pathdb_cache()`](https://aidanfred24.github.io/pathdb/reference/pathdb_cache.md)

## Examples

``` r
if (FALSE) { # interactive() && curl::has_internet()
# Dataset name of Human, from search_species("Human")
org_dataset <- "hsapiens_gene_ensembl"

# Tables of the Human database
list_tables(org_dataset)

# The source table (origin and version of the pathway data, see
# get_table()) exists only for some species:
# Human has one, the Indian cobra has not
"source" %in% list_tables(org_dataset)
"source" %in% list_tables("nnaja_gene_ensembl")
}
```
