#' Connect to the Database of a Species
#'
#' Opens the database of a species for your own SQL queries. The database
#' is downloaded the first time, then reused. This step is optional: the
#' other pathdb functions open the database themselves.
#'
#' The connection is read-only. Close it with [DBI::dbDisconnect()] when
#' you are done.
#'
#' @section Downloads:
#' * A species database is downloaded once, the first time it is used by
#'   any pathdb function.
#' * Files come from <https://bioinformatics.sdstate.edu/data/> and are
#'   stored in `tools::R_user_dir("pathdb", "cache")`, or in the folder set
#'   with `options(pathdb.cache_dir = "path/to/folder")`. [pathdb_cache()]
#'   lists them with their size and [clear_cache()] deletes them.
#' * Local iDEP users: if the environment variable `IDEP_DATABASE` is set
#'   and iDEP has installed the release there (e.g.
#'   `IDEP_DATABASE/data115/demo/orgInfo.db` exists), pathdb uses iDEP's
#'   database files and saves a missing species in iDEP's folder
#'   `IDEP_DATABASE/data115/db`, as iDEP itself does. Existing files are
#'   never changed. Otherwise pathdb uses its own folder.
#' * A file is saved under a temporary name until the download is
#'   complete, so an interrupted download leaves no damaged file.
#' * pathdb allows each download at least 3000 seconds; on a slower
#'   connection, set a higher limit, e.g. `options(timeout = 6000)`.
#'
#' @section Database release:
#' pathdb uses release `"data115"` (about 15,800 species) by default. To use
#' the older release `"data113"` (about 13,400 species), run this at the
#' start of the R session, before any other pathdb function:
#'
#' `options(pathdb.db_version = "data113")`
#'
#' * Dataset names generally stay the same between releases, but a few
#'   species are added or removed. Check with [search_species()] after
#'   changing the release. Species IDs (pathdb 0.1.0) differ between
#'   releases; see [pathdb-deprecated].
#' * Each release has its own folder: data115 uses the subfolder `data115`
#'   of the download folder, data113 the download folder itself. pathdb
#'   stops with an error if a folder holds another release (recorded in
#'   the file `pathdb_release.txt`).
#' * All releases are listed at <https://bioinformatics.sdstate.edu/data/>.
#'
#' @param org_dataset Character. Dataset name of the species from
#'   [search_species()], e.g. `"hsapiens_gene_ensembl"` (Human). `NULL`
#'   (default) opens the species list (table `orgInfo`).
#' @inheritParams pathdb-deprecated
#'
#' @returns A read-only `SQLiteConnection`. A message gives the path and
#'   size of the database file. An error is raised if the dataset is not
#'   found, the download fails, or the file is empty or damaged.
#' @family database access
#' @export
#'
#' @examplesIf interactive() && curl::has_internet()
#' # Find the dataset name of the Indian cobra
#' search_species("Indian cobra")
#'
#' # Open its database (downloaded the first time) and query it with SQL
#' conn <- connect_database("nnaja_gene_ensembl")
#' DBI::dbListTables(conn)
#' DBI::dbGetQuery(conn, "select symbol, chromosome_name from geneInfo limit 5;")
#' DBI::dbDisconnect(conn)
#'
#' # The species list
#' conn <- connect_database()
#' DBI::dbGetQuery(conn, "select name, ensembl_dataset from orgInfo limit 5;")
#' DBI::dbDisconnect(conn)
#'
#' # Download a large database in advance, e.g. before working offline
#' # (Human: about 1.2 GB the first time)
#' DBI::dbDisconnect(connect_database("hsapiens_gene_ensembl"))
#' pathdb_cache()   # downloaded files and their size
connect_database <- function(org_dataset = NULL, species_id = NULL) {
    org_dataset <- resolve_dataset(org_dataset, species_id)
    if (!is.null(org_dataset)) {
        org_dataset <- find_species(org_dataset)$ensembl_dataset
    }
    conn <- open_database(org_dataset)
    db_file <- conn@dbname
    # close the connection if the file turns out to be damaged
    ok <- FALSE
    on.exit(if (!ok) DBI::dbDisconnect(conn), add = TRUE)
    check_database(conn, db_file, org_dataset)
    ok <- TRUE
    conn
}
