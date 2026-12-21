#' Manage Downloaded Database Files
#'
#' `pathdb_cache()` lists the downloaded database files and their sizes.
#' `clear_cache()` deletes them; a deleted file is downloaded again when it
#' is next needed.
#'
#' @details
#' Both functions use the download folder of the current database release
#' (see "Database release" in [connect_database()]).
#'
#' When pathdb uses the database folder of a local iDEP installation (see
#' "Downloads" in [connect_database()]), `pathdb_cache()` lists the files
#' there; `clear_cache()` never deletes them, as they belong to iDEP.
#'
#' @param org_dataset Character vector. Dataset names from [search_species()]
#'   whose database files are deleted.
#' @param all Logical. If `TRUE`, delete all downloaded files.
#' @param ask Logical. Ask before deleting. Default: `TRUE` in interactive
#'   sessions.
#'
#' @returns
#' * `pathdb_cache()`: a data frame with columns `file`, `size_MB` and
#'   `modified`, largest file first. The folder is shown in a message.
#' * `clear_cache()`: the paths of the deleted files, invisibly.
#' @family database access
#' @export
#'
#' @examples
#' # Where are the database files, and how large are they?
#' pathdb_cache()
#'
#' \dontrun{
#' # Delete the Human database (downloaded again when needed)
#' org_dataset <- "hsapiens_gene_ensembl"
#' clear_cache(org_dataset)
#'
#' # Delete everything
#' clear_cache(all = TRUE)
#' }
pathdb_cache <- function() {
    idep <- idep_dir()
    if (!is.null(idep)) {
        message("pathdb uses the iDEP database folder ", idep,
                " (IDEP_DATABASE); its files belong to iDEP and are not ",
                "deleted by clear_cache()")
        files <- c(file.path(idep, "demo", "orgInfo.db"),
                   list.files(file.path(idep, "db"), "\\.db$",
                              full.names = TRUE))
    } else {
        path <- cache_dir(create = FALSE)
        message("pathdb database folder: ", path, " (release ",
                db_release(), ")")
        files <- list.files(path, full.names = TRUE)
        files <- files[!dir.exists(files)]
    }
    info <- file.info(files)
    out <- data.frame(file = basename(files),
                      size_MB = round(info$size / 1024^2, 1),
                      modified = info$mtime)
    out[order(-out$size_MB), , drop = FALSE]
}

#' @rdname pathdb_cache
#' @export
clear_cache <- function(org_dataset = NULL, all = FALSE, ask = interactive()) {
    if (!is.null(idep_dir())) {
        message("Files in the iDEP database folder (IDEP_DATABASE) are ",
                "never deleted; only pathdb's own folder is cleared")
    }
    path <- cache_dir(create = FALSE)
    if (all) {
        files <- list.files(path, full.names = TRUE)
        files <- files[!dir.exists(files)]
    } else if (!is.null(org_dataset)) {
        files <- file.path(path, vapply(org_dataset, function(s) {
            find_species(s)$file
        }, character(1)))
        files <- files[file.exists(files)]
    } else {
        stop("Give org_dataset, or all = TRUE to delete everything",
             call. = FALSE)
    }
    if (length(files) == 0) {
        message("Nothing to delete")
        return(invisible(character(0)))
    }
    size <- round(sum(file.info(files)$size) / 1024^2, 1)
    if (ask) {
        ok <- utils::askYesNo(paste0("Delete ", length(files), " file(s) (",
                                     size, " MB) from ", path, "?"))
        if (!isTRUE(ok)) return(invisible(character(0)))
    }
    unlink(files)
    message("Deleted ", length(files), " file(s), ", size, " MB")
    invisible(files)
}

#' Folder that holds the downloaded database files
#'
#' The base folder is `options(pathdb.cache_dir)` if set, otherwise the
#' pathdb user cache folder. data113 (the first release used by pathdb)
#' uses the base folder; other releases, including the default data115, get
#' a subfolder named after the release (e.g. `.../pathdb/data115`).
#' A local iDEP database folder is used instead when it holds the release
#' (see `idep_dir()`).
#'
#' @param create Logical. Create the folder if it does not exist.
#' @returns Character. Folder path.
#' @noRd
cache_dir <- function(create = TRUE) {
    path <- getOption("pathdb.cache_dir")
    if (is.null(path) || !nzchar(path[1])) {
        path <- tools::R_user_dir("pathdb", which = "cache")
    }
    release <- db_release()
    if (release != legacy_release) path <- file.path(path, release)
    if (create && !dir.exists(path)) dir.create(path, recursive = TRUE)
    path
}

#' Release folder of a local iDEP database, if iDEP installed the release
#'
#' Local iDEP keeps its databases in `IDEP_DATABASE/<release>/demo`
#' (species list) and `IDEP_DATABASE/<release>/db` (species). pathdb uses
#' this folder only when iDEP has installed the release there, i.e. when
#' `demo/orgInfo.db` exists; pathdb never creates it, because iDEP also
#' needs the other files of the release archive.
#'
#' @returns Character. The release folder, or `NULL`.
#' @noRd
idep_dir <- function() {
    root <- Sys.getenv("IDEP_DATABASE")
    if (!nzchar(root)) return(NULL)
    path <- file.path(sub("[/\\]+$", "", root), db_release())
    if (file.exists(file.path(path, "demo", "orgInfo.db"))) path else NULL
}

# session state: species IDs already translated (legacy_dataset())
pathdb_state <- new.env(parent = emptyenv())

default_release <- "data115"
# release stored directly in the base cache folder, so earlier downloads
# are still found
legacy_release <- "data113"
release_file <- "pathdb_release.txt"

#' Database release chosen with options(pathdb.db_version = ...)
#' @returns Character, e.g. "data113".
#' @noRd
db_release <- function() {
    release <- getOption("pathdb.db_version", default_release)
    if (!is.character(release) || length(release) != 1 ||
        !grepl("^data[0-9]+$", release)) {
        stop("options(pathdb.db_version) must be a release name such as \"",
             default_release, "\"; releases are listed at ",
             "https://bioinformatics.sdstate.edu/data/")
    }
    release
}

#' Stop if a folder holds files of another database release
#'
#' The release of a folder is stored in `pathdb_release.txt` when its
#' species list is downloaded. A folder with `.db` files but without that
#' file is refused (files not downloaded by pathdb), except the default
#' cache folder, which held only the default release before this file
#' existed and is marked as such.
#' @param path Character. Database folder.
#' @param release Character. Requested release.
#' @returns `NULL`, invisibly; raises an error on a mismatch.
#' @noRd
check_release <- function(path, release) {
    marker <- file.path(path, release_file)
    if (!file.exists(marker)) {
        has_db <- length(list.files(path, "\\.db$")) > 0
        legacy <- normalizePath(path, mustWork = FALSE) ==
            normalizePath(tools::R_user_dir("pathdb", which = "cache"),
                          mustWork = FALSE)
        if (legacy && release == legacy_release && has_db) {
            # the default folder only ever held downloads of the default
            # release before release files existed
            writeLines(release, marker)
        } else if (has_db) {
            stop("The folder ", path, " contains database files that were ",
                 "not downloaded by pathdb. pathdb only uses databases it ",
                 "downloads from the online server: choose an empty folder ",
                 "with options(pathdb.cache_dir = ...), or remove the ",
                 "option to use the default folder.", call. = FALSE)
        }
        return(invisible(NULL))
    }
    have <- trimws(readLines(marker, n = 1, warn = FALSE))
    if (!identical(have, release)) {
        stop("The database folder ", path, " holds release ", have,
             ", but release ", release, " was requested ",
             "(options(pathdb.db_version)). Species IDs and files differ ",
             "between releases, so each release needs its own folder.",
             call. = FALSE)
    }
    invisible(NULL)
}
