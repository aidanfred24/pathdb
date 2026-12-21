#' Open a species database, or the species list if `org_dataset` is `NULL`
#'
#' Used by all pathdb functions that read a database. The database is
#' downloaded the first time (see "Downloads" in [connect_database()]).
#' The exported `connect_database()` calls it.
#'
#' @param org_dataset Dataset name, species ID of pathdb 0.1.0, or `NULL`.
#' @returns A read-only `SQLiteConnection`; an error is raised if the
#'   species is not found or the download fails.
#' @noRd
open_database <- function(org_dataset = NULL) {
    db_ver <- db_release()
    db_url <- "https://bioinformatics.sdstate.edu/data/"

    if (!is.null(org_dataset)) check_species(org_dataset)

    # Allow downloads at least 3000 seconds (or the user's higher limit);
    # the user's setting is restored on exit
    old_timeout <- getOption("timeout")
    options(timeout = max(3000, old_timeout))
    on.exit(options(timeout = old_timeout), add = TRUE)

    idep <- idep_dir()
    if (!is.null(idep)) {
        # Local iDEP with this release installed: use its species list,
        # and keep species databases in its db folder, as iDEP does
        org_info_file <- file.path(idep, "demo", "orgInfo.db")
        species_dir <- file.path(idep, "db")
    } else {
        DATAPATH <- cache_dir(create = TRUE)
        check_release(DATAPATH, db_ver)
        org_info_file <- file.path(DATAPATH, "orgInfo.db")
        species_dir <- DATAPATH
    }
    db_file <- org_info_file

    # Species list (orgInfo.db), from the archive of the release; only in
    # pathdb's own folder (in the iDEP folder it always exists)

    if (!file.exists(org_info_file)) {
        temp <- tempfile()
        dir.create(temp)

        file_name <- paste0(db_ver, ".tar.gz")

        on.exit(unlink(temp, recursive = TRUE), add = TRUE)

        download_db(url = paste0(db_url, db_ver, "/", file_name),
                    destfile = paste0(temp, "/", file_name))
        untar(paste0(temp, "/", file_name),
              files = paste0(db_ver, "/demo/orgInfo.db"),
              exdir = temp)
        file.remove(paste0(temp, "/", file_name))

        # copy under a temporary name first, so that an interrupted copy
        # leaves no damaged file
        tmp_org <- tempfile(tmpdir = DATAPATH, fileext = ".part")
        on.exit(unlink(tmp_org), add = TRUE)
        if (!file.copy(from = paste0(temp, "/", db_ver, "/demo/orgInfo.db"),
                       to = tmp_org) ||
            !file.rename(tmp_org, org_info_file)) {
            stop("Could not save the species list to ", DATAPATH,
                 call. = FALSE)
        }
        writeLines(db_ver, file.path(DATAPATH, release_file))
    }

    # Database of one species, downloaded the first time
    if (!is.null(org_dataset)) {

        file <- find_species(org_dataset)$file

        db_file <- file.path(species_dir, file)

        if (!file.exists(db_file)) {
            file_name <- paste0(file, ".gz")

            # download and unzip under temporary names (see above)
            tmp_gz <- tempfile(tmpdir = species_dir, fileext = ".gz.part")
            tmp_db <- tempfile(tmpdir = species_dir, fileext = ".db.part")
            on.exit(unlink(c(tmp_gz, tmp_db)), add = TRUE)
            message("Downloading ", file, " (only needed once) ...")
            download_db(url = paste0(db_url, db_ver, "/db/", file_name),
                        destfile = tmp_gz)
            R.utils::gunzip(filename = tmp_gz, destname = tmp_db,
                            remove = TRUE)
            if (!file.rename(tmp_db, db_file)) {
                stop("Could not save the database file to ", species_dir,
                     call. = FALSE)
            }
        }
    }

    return(DBI::dbConnect(
        drv = RSQLite::dbDriver("SQLite"),
        dbname = db_file,
        flags = RSQLite::SQLITE_RO
    ))
}

#' Download a database file
#'
#' @param url Character. File URL.
#' @param destfile Character. Local file to write.
#' @returns Invisible `destfile`; raises an error if the download fails.
#' @noRd
download_db <- function(url, destfile) {
    tryCatch(
        suppressWarnings(
            download.file(url = url, destfile = destfile,
                          mode = "wb", quiet = FALSE)
        ),
        error = function(e) {
            unlink(destfile)
            stop("Could not download ", url, "\n", conditionMessage(e),
                 "\nPlease check your internet connection and retry.",
                 " For a slow connection, set a higher limit,",
                 " e.g. options(timeout = 6000).",
                 call. = FALSE)
        }
    )
    invisible(destfile)
}

#' Check that a database file has tables, and report its path and size
#'
#' @param conn Connection from `open_database()`.
#' @param db_file Character. Path of the database file.
#' @param org_dataset Character. Dataset name, or `NULL` for the species list.
#' @returns The file size in MB, invisibly; an error is raised if the
#'   database has no tables.
#' @noRd
check_database <- function(conn, db_file, org_dataset = NULL) {
    if (length(DBI::dbListTables(conn)) == 0) {
        if (is.null(org_dataset)) {
            stop("The species list is empty or damaged. Delete the",
                 " downloaded files with clear_cache(all = TRUE) and retry.",
                 call. = FALSE)
        }
        stop("The database of ", org_dataset, " is empty or damaged.",
             " Delete it with clear_cache(\"", org_dataset, "\") and retry.",
             call. = FALSE)
    }
    size_MB <- round(file.size(db_file) / 1024^2, 1)
    message("Database ready: ", db_file, " (", size_MB, " MB)")
    invisible(size_MB)
}
