# Read a Table of a Species Database

Reads one table of the database of a species.

## Usage

``` r
get_table(org_dataset = NULL, table = NULL, species_id = NULL)
```

## Arguments

- org_dataset:

  Character. Dataset name of the species from
  [`search_species()`](https://aidanfred24.github.io/pathdb/reference/search_species.md),
  e.g. `"hsapiens_gene_ensembl"` (Human). If `NULL` (default), the
  species list is read (table `orgInfo`, as in pathdb 0.1.0);
  [`search_species()`](https://aidanfred24.github.io/pathdb/reference/search_species.md)
  is easier to use.

- table:

  Character. Name of a table (see "Database tables"). Default:
  `"geneInfo"`, or `"orgInfo"` for the species list.

- species_id:

  Deprecated. Species ID of pathdb 0.1.0, e.g. `96` for Human; use
  `org_dataset` instead (see "Species IDs" in
  [pathdb-deprecated](https://aidanfred24.github.io/pathdb/reference/pathdb-deprecated.md)).

## Value

A data frame with the whole table. An error is raised if the species has
no such table.

## Database tables

- geneInfo:

  One row per gene: Ensembl gene ID (`ensembl_gene_id`), symbol, Entrez
  ID, description, type, location and structure. See
  [`get_genes()`](https://aidanfred24.github.io/pathdb/reference/get_genes.md).

- mapping:

  All known IDs of each gene (`id`), with its Ensembl ID (`ens`) and ID
  type (`idType`). Large (Human: about 5 million rows); use
  [`convert_id()`](https://aidanfred24.github.io/pathdb/reference/convert_id.md)
  instead.

- idIndex:

  Names of the ID types in `mapping`.

- pathway:

  Genes of each pathway: `gene`, `pathwayID`, `category`. Very large
  (Human: about 108 million rows); use
  [`get_pathways()`](https://aidanfred24.github.io/pathdb/reference/get_pathways.md)
  instead.

- pathwayInfo:

  One row per pathway: `id`, `name`, `description`, `n` (number of
  genes), `memo` (web link) and `golevel` (GO level).

- categories:

  Pathway categories and their sizes. See
  [`path_categories()`](https://aidanfred24.github.io/pathdb/reference/path_categories.md).

- source:

  Origin, version and reference of each pathway category, in the columns
  `Category`, `Database`, `Source`, `Version`, `Link`, `Title`,
  `Citation`, `Author` and `PMID`. Only some species have this table
  (see
  [`list_tables()`](https://aidanfred24.github.io/pathdb/reference/list_tables.md)).

## See also

Other database access:
[`connect_database()`](https://aidanfred24.github.io/pathdb/reference/connect_database.md),
[`list_tables()`](https://aidanfred24.github.io/pathdb/reference/list_tables.md),
[`pathdb_cache()`](https://aidanfred24.github.io/pathdb/reference/pathdb_cache.md)

## Examples

``` r
if (FALSE) { # interactive() && curl::has_internet()
# Dataset name of Human, from search_species("Human")
org_dataset <- "hsapiens_gene_ensembl"

# Tables of the Human database
list_tables(org_dataset)

# Read the small tables
geneInfo   <- get_table(org_dataset, "geneInfo")
idIndex    <- get_table(org_dataset, "idIndex")
categories <- get_table(org_dataset, "categories")
source     <- get_table(org_dataset, "source")
head(geneInfo)

# mapping     <- get_table(org_dataset, "mapping")
# pathway     <- get_table(org_dataset, "pathway")
# pathwayInfo <- get_table(org_dataset, "pathwayInfo")

# The tables mapping (5 million rows) and pathway (108 million rows)
# are very large for Human. Use convert_id() and get_pathways() instead.
}
```
