# Find a Species and Its Dataset Name

Finds species by name, dataset name, or NCBI taxonomy ID and returns
their dataset names. The other pathdb functions identify a species by
its dataset name.

## Usage

``` r
search_species(query, name_type = "all")
```

## Arguments

- query:

  Character or number. A species name or the start of one, a dataset
  name, or an NCBI taxonomy ID, e.g. `"Human"`, `"homo"`, `"hsapiens"`
  or `9606`.

- name_type:

  Character. The names to search: `"all"` (default: common name,
  scientific name, dataset name and taxonomy ID), `"primary"` (common
  name) or `"academic"` (scientific name). `"id"` (deprecated) finds a
  species by its species ID of pathdb 0.1.0.

## Value

A data frame with one row per species found, or `NULL` with a message if
none is found:

- org_dataset:

  Dataset name, used by the other pathdb functions.

- name:

  Species name and genome version.

- taxon_id:

  NCBI taxonomy ID.

- academicName:

  Scientific name.

- group:

  Data source, e.g. ENSEMBL, EnsemblPlants, NCBI or STRINGv12.0.

- id:

  Only with release data113 (`options(pathdb.db_version = "data113")`):
  the species ID of pathdb 0.1.0, so that code written for 0.1.0 still
  runs. Species IDs are deprecated; see
  [pathdb-deprecated](https://aidanfred24.github.io/pathdb/reference/pathdb-deprecated.md).

## Details

Names are matched in small or capital letters at the start of a word, so
`"homo"` finds *Homo sapiens* but not *Trichomonas*. A number is matched
against the NCBI taxonomy ID.

A species is often available from several sources (Ensembl, NCBI,
STRING-db), and a name can match several species. Rows whose name is
exactly the search word are listed first; use the `name` and `group`
columns to choose a row.

Dataset names generally stay the same between database releases; the
species IDs used by pathdb 0.1.0 do not (see
[pathdb-deprecated](https://aidanfred24.github.io/pathdb/reference/pathdb-deprecated.md)).

## Examples

``` r
if (FALSE) { # interactive() && curl::has_internet()
# Common name, in small or capital letters
search_species("human")
search_species("Mouse")

# Scientific name, or its first word
search_species("Homo")
search_species("arabidopsis thaliana")

# NCBI taxonomy ID
search_species(9606)     # Human
search_species("7955")   # Zebrafish

# Pick a row and use its org_dataset in the next steps
org_dataset <- "hsapiens_gene_ensembl"
# list_tables(org_dataset)
# get_genes(org_dataset)
}
```
