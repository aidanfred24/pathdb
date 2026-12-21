# Connect to the Database of a Species

Opens the database of a species for your own SQL queries. The database
is downloaded the first time, then reused. This step is optional: the
other pathdb functions open the database themselves.

## Usage

``` r
connect_database(org_dataset = NULL, species_id = NULL)
```

## Arguments

- org_dataset:

  Character. Dataset name of the species from
  [`search_species()`](https://aidanfred24.github.io/pathdb/reference/search_species.md),
  e.g. `"hsapiens_gene_ensembl"` (Human). `NULL` (default) opens the
  species list (table `orgInfo`).

- species_id:

  Deprecated. Species ID of pathdb 0.1.0, e.g. `96` for Human; use
  `org_dataset` instead (see "Species IDs" in
  [pathdb-deprecated](https://aidanfred24.github.io/pathdb/reference/pathdb-deprecated.md)).

## Value

A read-only `SQLiteConnection`. A message gives the path and size of the
database file. An error is raised if the dataset is not found, the
download fails, or the file is empty or damaged.

## Details

The connection is read-only. Close it with
[`DBI::dbDisconnect()`](https://dbi.r-dbi.org/reference/dbDisconnect.html)
when you are done.

## Downloads

- A species database is downloaded once, the first time it is used by
  any pathdb function.

- Files come from <https://bioinformatics.sdstate.edu/data/> and are
  stored in `tools::R_user_dir("pathdb", "cache")`, or in the folder set
  with `options(pathdb.cache_dir = "path/to/folder")`.
  [`pathdb_cache()`](https://aidanfred24.github.io/pathdb/reference/pathdb_cache.md)
  lists them with their size and
  [`clear_cache()`](https://aidanfred24.github.io/pathdb/reference/pathdb_cache.md)
  deletes them.

- Local iDEP users: if the environment variable `IDEP_DATABASE` is set
  and iDEP has installed the release there (e.g.
  `IDEP_DATABASE/data115/demo/orgInfo.db` exists), pathdb uses iDEP's
  database files and saves a missing species in iDEP's folder
  `IDEP_DATABASE/data115/db`, as iDEP itself does. Existing files are
  never changed. Otherwise pathdb uses its own folder.

- A file is saved under a temporary name until the download is complete,
  so an interrupted download leaves no damaged file.

- pathdb allows each download at least 3000 seconds; on a slower
  connection, set a higher limit, e.g. `options(timeout = 6000)`.

## Database release

pathdb uses release `"data115"` (about 15,800 species) by default. To
use the older release `"data113"` (about 13,400 species), run this at
the start of the R session, before any other pathdb function:

`options(pathdb.db_version = "data113")`

- Dataset names generally stay the same between releases, but a few
  species are added or removed. Check with
  [`search_species()`](https://aidanfred24.github.io/pathdb/reference/search_species.md)
  after changing the release. Species IDs (pathdb 0.1.0) differ between
  releases; see
  [pathdb-deprecated](https://aidanfred24.github.io/pathdb/reference/pathdb-deprecated.md).

- Each release has its own folder: data115 uses the subfolder `data115`
  of the download folder, data113 the download folder itself. pathdb
  stops with an error if a folder holds another release (recorded in the
  file `pathdb_release.txt`).

- All releases are listed at <https://bioinformatics.sdstate.edu/data/>.

## See also

Other database access:
[`get_table()`](https://aidanfred24.github.io/pathdb/reference/get_table.md),
[`list_tables()`](https://aidanfred24.github.io/pathdb/reference/list_tables.md),
[`pathdb_cache()`](https://aidanfred24.github.io/pathdb/reference/pathdb_cache.md)

## Examples

``` r
if (FALSE) { # interactive() && curl::has_internet()
# Find the dataset name of the Indian cobra
search_species("Indian cobra")

# Open its database (downloaded the first time) and query it with SQL
conn <- connect_database("nnaja_gene_ensembl")
DBI::dbListTables(conn)
DBI::dbGetQuery(conn, "select symbol, chromosome_name from geneInfo limit 5;")
DBI::dbDisconnect(conn)

# The species list
conn <- connect_database()
DBI::dbGetQuery(conn, "select name, ensembl_dataset from orgInfo limit 5;")
DBI::dbDisconnect(conn)

# Download a large database in advance, e.g. before working offline
# (Human: about 1.2 GB the first time)
DBI::dbDisconnect(connect_database("hsapiens_gene_ensembl"))
pathdb_cache()   # downloaded files and their size
}
```
