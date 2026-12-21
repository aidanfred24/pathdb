# Manage Downloaded Database Files

`pathdb_cache()` lists the downloaded database files and their sizes.
`clear_cache()` deletes them; a deleted file is downloaded again when it
is next needed.

## Usage

``` r
pathdb_cache()

clear_cache(org_dataset = NULL, all = FALSE, ask = interactive())
```

## Arguments

- org_dataset:

  Character vector. Dataset names from
  [`search_species()`](https://aidanfred24.github.io/pathdb/reference/search_species.md)
  whose database files are deleted.

- all:

  Logical. If `TRUE`, delete all downloaded files.

- ask:

  Logical. Ask before deleting. Default: `TRUE` in interactive sessions.

## Value

- `pathdb_cache()`: a data frame with columns `file`, `size_MB` and
  `modified`, largest file first. The folder is shown in a message.

- `clear_cache()`: the paths of the deleted files, invisibly.

## Details

Both functions use the download folder of the current database release
(see "Database release" in
[`connect_database()`](https://aidanfred24.github.io/pathdb/reference/connect_database.md)).

When pathdb uses the database folder of a local iDEP installation (see
"Downloads" in
[`connect_database()`](https://aidanfred24.github.io/pathdb/reference/connect_database.md)),
`pathdb_cache()` lists the files there; `clear_cache()` never deletes
them, as they belong to iDEP.

## See also

Other database access:
[`connect_database()`](https://aidanfred24.github.io/pathdb/reference/connect_database.md),
[`get_table()`](https://aidanfred24.github.io/pathdb/reference/get_table.md),
[`list_tables()`](https://aidanfred24.github.io/pathdb/reference/list_tables.md)

## Examples

``` r
# Where are the database files, and how large are they?
pathdb_cache()
#> pathdb database folder: /home/runner/.cache/R/pathdb/data115 (release data115)
#> [1] file     size_MB  modified
#> <0 rows> (or 0-length row.names)

if (FALSE) { # \dontrun{
# Delete the Human database (downloaded again when needed)
org_dataset <- "hsapiens_gene_ensembl"
clear_cache(org_dataset)

# Delete everything
clear_cache(all = TRUE)
} # }
```
