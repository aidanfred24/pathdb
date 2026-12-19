#' Get the Pathways of a Species or of Your Genes
#'
#' Gives the pathways of a species in one or more categories: all of them,
#' or only those that contain the given genes. For gene sets to use in an
#' enrichment analysis, use [T2G_prep()].
#'
#' @param org_dataset Character. Dataset name of the species from
#'   [search_species()], e.g. `"hsapiens_gene_ensembl"` (Human).
#' @param genes Character vector of gene IDs of any type supported by
#'   [convert_id()]. If `NULL` (default), all pathways of the categories
#'   are returned.
#' @param category Character vector of pathway categories, e.g. `"GOBP"`
#'   (default), `"KEGG"` or `"GOCC"`. See [path_categories()].
#' @param keep_genes Logical. Used only with `genes`. If `FALSE` (default),
#'   one row per pathway; if `TRUE`, one row per gene and pathway, with the
#'   gene in the column `gene`.
#' @inheritParams pathdb-deprecated
#'
#' @returns A data frame with one row per pathway (or per gene and
#'   pathway). An error is raised if no pathway is found.
#'   \describe{
#'     \item{gene}{Ensembl gene ID (only with `keep_genes = TRUE`).}
#'     \item{id, pathwayID}{Pathway ID (`id` without `genes`, `pathwayID`
#'       with `genes`).}
#'     \item{category}{Pathway category.}
#'     \item{name}{Full pathway name.}
#'     \item{description}{Readable pathway name.}
#'     \item{n}{Number of genes in the pathway.}
#'     \item{memo}{Web link or note.}
#'     \item{golevel}{GO level (GO categories only).}
#'   }
#' @family pathways
#' @export
#'
#' @examplesIf interactive() && curl::has_internet()
#' # Dataset name of Human, from search_species("Human")
#' org_dataset <- "hsapiens_gene_ensembl"
#'
#' # GO Biological Process pathways of the genes in hypoxia_reads
#' path_info <- get_pathways(org_dataset = org_dataset,
#'                           genes = rownames(hypoxia_reads),
#'                           category = "GOBP")
#' head(path_info)
#'
#' # All KEGG pathways of Human
#' kegg <- get_pathways(org_dataset = org_dataset, category = "KEGG")
#'
#' # Which of these genes is in which KEGG pathway?
#' get_pathways(org_dataset = org_dataset,
#'              genes = c("TP53", "BRCA1", "EGFR"),
#'              category = "KEGG", keep_genes = TRUE)
#'
get_pathways <- function(org_dataset = NULL,
                         genes = NULL,
                         category = "GOBP",
                         keep_genes = FALSE,
                         species_id = NULL) {
    org_dataset <- resolve_dataset(org_dataset, species_id, required = TRUE)
    conn <- open_database(org_dataset)
    on.exit(DBI::dbDisconnect(conn))

    pathways <- DBI::dbGetQuery(conn, "select * from pathwayInfo")
    pathways <- trim_column(pathways, c("description", "memo"))
    pathways$id <- as.character(pathways$id)
    pathways$n  <- suppressWarnings(as.numeric(pathways$n))

    if (is.null(genes)) {
        path_ids <- pathway_pairs(conn, category = category,
                                  distinct_pathways = TRUE)
        path_ids$pathwayID <- as.character(path_ids$pathwayID)
        pathways <- merge(pathways, path_ids,
                          by.x = "id", by.y = "pathwayID")
    } else {
        path_map <- pathway_map(org_dataset, genes = genes, category = category)
        path_map$pathwayID <- as.character(path_map$pathwayID)

        pathways <- dplyr::left_join(x = path_map, y = pathways,
                                     by = c("pathwayID" = "id"))

        if (!keep_genes) {
            pathways <- unique(pathways[, names(pathways) != "gene"])
        }
    }
    rownames(pathways) <- NULL

    if (nrow(pathways) == 0) {
        stop("No pathways found. Check that the genes are known gene IDs ",
             "and the category exists (see path_categories()).",
             call. = FALSE)
    }

    return(pathways)
}
