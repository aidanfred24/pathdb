#' Find a Species and Its Dataset Name
#'
#' Finds species by name, dataset name, or NCBI taxonomy ID and returns
#' their dataset names. The other pathdb functions identify a species by its dataset name.
#'
#' @details
#' Names are matched in small or capital letters at the start of a word, so
#' `"homo"` finds *Homo sapiens* but not *Trichomonas*. A number is matched
#' against the NCBI taxonomy ID.
#'
#' A species is often available from several sources (Ensembl, NCBI,
#' STRING-db), and a name can match several species. Rows whose name is
#' exactly the search word are listed first; use the `name` and `group` columns to choose a row.
#'
#' Dataset names generally stay the same between database releases; the
#' species IDs used by pathdb 0.1.0 do not (see [pathdb-deprecated]).
#'
#' @param query Character or number. A species name or the start of one, a
#'   dataset name, or an NCBI taxonomy ID, e.g. `"Human"`, `"homo"`,
#'   `"hsapiens"` or `9606`.
#' @param name_type Character. The names to search: `"all"` (default:
#'   common name, scientific name, dataset name and taxonomy ID),
#'   `"primary"` (common name) or `"academic"` (scientific name).
#'   `"id"` (deprecated) finds a species by its species ID of pathdb 0.1.0.
#'
#' @returns A data frame with one row per species found, or `NULL` with a
#'   message if none is found:
#'   \describe{
#'     \item{org_dataset}{Dataset name, used by the other pathdb functions.}
#'     \item{name}{Species name and genome version.}
#'     \item{taxon_id}{NCBI taxonomy ID.}
#'     \item{academicName}{Scientific name.}
#'     \item{group}{Data source, e.g. ENSEMBL, EnsemblPlants, NCBI or
#'       STRINGv12.0.}
#'     \item{id}{Only with release data113
#'       (`options(pathdb.db_version = "data113")`): the species ID of
#'       pathdb 0.1.0, so that code written for 0.1.0 still runs. Species
#'       IDs are deprecated; see [pathdb-deprecated].}
#'   }
#' @family species
#' @export
#'
#' @examplesIf interactive() && curl::has_internet()
#' # Common name, in small or capital letters
#' search_species("human")
#' search_species("Mouse")
#'
#' # Scientific name, or its first word
#' search_species("Homo")
#' search_species("arabidopsis thaliana")
#'
#' # NCBI taxonomy ID
#' search_species(9606)     # Human
#' search_species("7955")   # Zebrafish
#'
#' # Pick a row and use its org_dataset in the next steps
#' org_dataset <- "hsapiens_gene_ensembl"
#' # list_tables(org_dataset)
#' # get_genes(org_dataset)
#'
search_species <- function(query,
                           name_type = "all"){

    types <- setNames(c("name2", "academicName"),
                      c("primary", "academic"))

    if (!name_type %in% c(names(types), "all", "id")){
        stop("name_type must be \"all\", \"primary\" or \"academic\"",
             call. = FALSE)
    }

    conn <- open_database()
    org <- DBI::dbGetQuery(conn, "select * from orgInfo;")
    DBI::dbDisconnect(conn)

    if (name_type == "id") {
        # species ID of pathdb 0.1.0 (release data113)
        ds <- tryCatch(legacy_dataset(query), error = function(e) {
            if (grepl("not found", conditionMessage(e))) NA_character_ else
                stop(e)
        })
        results <- org[org$ensembl_dataset %in% ds, ]
    } else {
        query_id <- suppressWarnings(as.numeric(query))
        if (name_type == "all" && !is.na(query_id)) {
            results <- org[org$taxon_id %in% query_id, ]
        } else {
            cols <- if (name_type == "all") {
                c(unname(types), "ensembl_dataset")
            } else {
                types[[name_type]]
            }
            result_ind <- Reduce(`|`, lapply(cols, function(col) {
                starts_word(query, org[[col]])
            }))
            if (name_type %in% c("all", "academic")) {
                no_academic <- is.na(org$academicName) | org$academicName == ""
                result_ind <- result_ind |
                    (no_academic & starts_word(query, org$name))
            }
            exact <- Reduce(`|`, lapply(cols, function(col) {
                !is.na(org[[col]]) &
                    tolower(org[[col]]) == tolower(trimws(query))
            }))
            results <- org[result_ind, ]
            results <- results[order(!exact[result_ind]), ]
        }
    }

    if (nrow(results) == 0) {
        results <- NULL
        message("No Species Found")
    } else {
        ids <- results$id
        results <- species_columns(results)
        # Release data113: also the species ID, as in pathdb 0.1.0, so that
        # code written for 0.1.0 (e.g. search_species("Human")$id) still
        # runs. Other releases have other IDs, which species_id would read
        # as data113 IDs, so they are not shown.
        if (db_release() == legacy_release) results$id <- ids
        message("Pick a row and use its org_dataset, e.g. list_tables(\"",
                results$org_dataset[1], "\")")
    }

    return(results)
}
