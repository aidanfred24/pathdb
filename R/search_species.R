#' Search for Species by Name
#'
#' Searches the organism database for species matching a query string.
#'
#' @param query Character. The species name, partial name, or ID to search for.
#' @param name_type Character. The type of name to search against. Options:
#'   - `"all"`: Default. Searches both primary and academic names.
#'   - `"academic"`: Scientific name. (note: not available for all species)
#'   - `"primary"`: Primary name in database (common name or academic).
#'   - `"id"`: Exact species ID match.
#'
#' @returns A data frame containing information for all matching species.
#'   Throws an error if no species are found.
#' @md
#' @export
#'
#' @examplesIf interactive() && curl::has_internet()
#' # Search all names for "Human"
#' search_species(query = "Human", name_type = "all")
#'
#' # Search primary names for "Human"
#' search_species(query = "Human", name_type = "primary")
#'
#' # Search academic names for "Homo sapiens"
#' search_species(query = "Homo sapiens", name_type = "academic")
#'
#' # Search by species ID
#' search_species(query = 96, name_type = "id")
#'
search_species <- function(query,
                           name_type = "all"){

    types <- setNames(c("name2", "academicName"),
                      c("primary", "academic"))

    if (!name_type %in% c(names(types), "all", "id")){
        stop("Invalid name type entered, see documentation")
    }

    org <- suppressMessages(get_table())

    if (name_type == "id") {
        results <- dplyr::filter(org, id == query)
    } else if (name_type == "all") {
        matched1 <- grepl(query, org[[types[1]]], ignore.case = TRUE)
        matched2 <- grepl(query, org[[types[2]]], ignore.case = TRUE)

        results <- org[matched1 | matched2, ]
    } else {
        matched <- grepl(query, org[[types[[name_type]]]], ignore.case = TRUE)

        results <- org[matched, ]
    }

    if (nrow(results) == 0) {
        results <- NULL
        message("No Species Found")
    }

    return(results)
}
