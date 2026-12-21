#' Read a Table of a Species Database
#'
#' Reads one table of the database of a species.
#'
#' @section Database tables:
#' \describe{
#'   \item{geneInfo}{One row per gene: Ensembl gene ID
#'     (`ensembl_gene_id`), symbol, Entrez ID, description, type, location
#'     and structure. See [get_genes()].}
#'   \item{mapping}{All known IDs of each gene (`id`), with its Ensembl ID
#'     (`ens`) and ID type (`idType`). Large (Human: about 5 million rows);
#'     use [convert_id()] instead.}
#'   \item{idIndex}{Names of the ID types in `mapping`.}
#'   \item{pathway}{Genes of each pathway: `gene`, `pathwayID`, `category`.
#'     Very large (Human: about 108 million rows); use [get_pathways()]
#'     instead.}
#'   \item{pathwayInfo}{One row per pathway: `id`, `name`, `description`,
#'     `n` (number of genes), `memo` (web link) and `golevel` (GO level).}
#'   \item{categories}{Pathway categories and their sizes. See
#'     [path_categories()].}
#'   \item{source}{Origin, version and reference of each pathway category,
#'     in the columns `Category`, `Database`, `Source`, `Version`, `Link`,
#'     `Title`, `Citation`, `Author` and `PMID`. Only some species have
#'     this table (see [list_tables()]).}
#' }
#'
#' @param org_dataset Character. Dataset name of the species from
#'   [search_species()], e.g. `"hsapiens_gene_ensembl"` (Human). If `NULL`
#'   (default), the species list is read (table `orgInfo`, as in pathdb
#'   0.1.0); [search_species()] is easier to use.
#' @param table Character. Name of a table (see "Database tables").
#'   Default: `"geneInfo"`, or `"orgInfo"` for the species list.
#' @inheritParams pathdb-deprecated
#'
#' @returns A data frame with the whole table. An error is raised if the
#'   species has no such table.
#' @family database access
#' @export
#'
#' @examplesIf interactive() && curl::has_internet()
#' # Dataset name of Human, from search_species("Human")
#' org_dataset <- "hsapiens_gene_ensembl"
#'
#' # Tables of the Human database
#' list_tables(org_dataset)
#'
#' # Read the small tables
#' geneInfo   <- get_table(org_dataset, "geneInfo")
#' idIndex    <- get_table(org_dataset, "idIndex")
#' categories <- get_table(org_dataset, "categories")
#' source     <- get_table(org_dataset, "source")
#' head(geneInfo)
#'
#' # mapping     <- get_table(org_dataset, "mapping")
#' # pathway     <- get_table(org_dataset, "pathway")
#' # pathwayInfo <- get_table(org_dataset, "pathwayInfo")
#'
#' # The tables mapping (5 million rows) and pathway (108 million rows)
#' # are very large for Human. Use convert_id() and get_pathways() instead.
#'
get_table <- function(org_dataset = NULL,
                      table = NULL,
                      species_id = NULL){
    org_dataset <- resolve_dataset(org_dataset, species_id)
    conn <- open_database(org_dataset)
    on.exit(DBI::dbDisconnect(conn = conn))

    if (is.null(table)) {
        table <- if (is.null(org_dataset)) "orgInfo" else "geneInfo"
        message("No table provided, using ", table, " by default")
    } else if (!is.character(table)){
        stop("Table selection must be character type")
    }

    available <- DBI::dbListTables(conn)
    if (length(table) != 1 || !table %in% available) {
        stop("Table '", paste(table, collapse = ", "), "' not found. ",
             "Available tables: ", paste(available, collapse = ", "))
    }
    if (table == "pathway") {
        message("The 'pathway' table can be very large (Human: ~108 million",
                " rows). get_pathways() reads one category at a time.")
    }

    # Retrieve table from database file
    x <- DBI::dbGetQuery(
        conn = conn,
        statement = paste0("select * from ", table, ";")
    )

    return(x)
}
