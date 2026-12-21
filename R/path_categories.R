#' List the Pathway Categories of a Species
#'
#' Lists the pathway categories of a species, such as `"KEGG"`, `"GOBP"`
#' or `"Curated.Reactome"`. Use these names in the `category` argument of
#' [get_pathways()] and [T2G_prep()]. Names can differ between species and
#' sources; STRING-db species, for example, use `"Reactome Pathways"`.
#'
#' @param org_dataset Character. Dataset name of the species from
#'   [search_species()], e.g. `"hsapiens_gene_ensembl"` (Human).
#' @inheritParams pathdb-deprecated
#'
#' @returns A data frame with one column, `category`, sorted
#'   alphabetically. Common names are `GOBP`, `GOMF` and `GOCC` (Gene
#'   Ontology biological process, molecular function and cellular
#'   component) and `KEGG`; other names have a prefix such as `Curated.`,
#'   `TF.Target.`, `miRNA.Target.` or `PPI.`.
#' @family pathways
#' @export
#'
#' @examplesIf interactive() && curl::has_internet()
#' # Dataset name of Human, from search_species("Human")
#' org_dataset <- "hsapiens_gene_ensembl"
#'
#' # Pathway categories of Human
#' categories <- path_categories(org_dataset = org_dataset)
#' head(categories)
#'
#' # The categories table has the same names and the size of each category
#' head(get_table(org_dataset, "categories"))
#'
path_categories <- function(org_dataset = NULL, species_id = NULL){

    org_dataset <- resolve_dataset(org_dataset, species_id, required = TRUE)

    conn <- open_database(org_dataset)
    on.exit(DBI::dbDisconnect(conn))

    # Query unique categories
    if ("categories" %in% DBI::dbListTables(conn)) {
        cats <- DBI::dbGetQuery(
            conn,
            statement = "select categories as category from categories
                         order by categories;"
        )
    } else {
        cats <- DBI::dbGetQuery(
            conn,
            statement = "select distinct category from pathway
                         order by category;"
        )
    }

    if (nrow(cats) == 0) {
        stop("No pathway categories found for ", org_dataset, call. = FALSE)
    }

    return(cats)
}
