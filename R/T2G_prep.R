#' Make Gene Sets for Enrichment Analysis
#'
#' Makes gene sets (pathways and their genes) in the TERM2GENE format of
#' clusterProfiler, for [clusterProfiler::enricher()] and
#' [clusterProfiler::GSEA()].
#'
#' @param org_dataset Character. Dataset name of the species from
#'   [search_species()], e.g. `"hsapiens_gene_ensembl"` (Human).
#' @param category Character vector of pathway categories, e.g. `"GOBP"`
#'   (default), `"KEGG"` or `"GOCC"`. See [path_categories()]. Many
#'   categories give very large gene sets.
#' @param genes Character vector of gene IDs of any type: usually all genes
#'   measured in the experiment (the background), so that the gene sets
#'   contain only genes that could be detected. If `NULL` (default), all
#'   genes are used.
#' @param term Character. The name of each gene set:
#'   * `"description"` (default): the pathway name. Pathways with the same
#'     name (e.g. in two categories) are merged.
#'   * `"id"`: the pathway ID, which is unique. A third column,
#'     `description`, is added; use `t2g[, 1:2]` as `TERM2GENE` and
#'     `unique(t2g[, c(1, 3)])` as `TERM2NAME`.
#' @inheritParams pathdb-deprecated
#'
#' @returns A data frame with one row per gene and pathway, with the
#'   columns `description` (or `pathwayID` and `description` for
#'   `term = "id"`) and `gene` (Ensembl gene ID). `NULL` with a warning if
#'   no pathway is found.
#' @family pathways
#' @family enrichment
#' @export
#'
#' @seealso `vignette("path-enrichment", package = "pathdb")` for the
#'   enrichment of a gene list, and the example of [get_DEG()] for the
#'   whole analysis of a data frame.
#'
#' @examplesIf interactive() && curl::has_internet()
#' # Uses the Human database (about 1.2 GB download the first time)
#'
#' # Dataset name of Human, from search_species("Human")
#' org_dataset <- "hsapiens_gene_ensembl"
#'
#' # KEGG gene sets of Human
#' gene_sets <- T2G_prep(org_dataset = org_dataset, category = "KEGG")
#' head(gene_sets)
#'
#' # Only the genes measured in hypoxia_reads (the background)
#' gene_sets <- T2G_prep(org_dataset = org_dataset, category = "KEGG",
#'                       genes = rownames(hypoxia_reads))
#'
#' # Pathway IDs as names: use t2g[, 1:2] as TERM2GENE and
#' # unique(t2g[, c(1, 3)]) as TERM2NAME in clusterProfiler
#' t2g <- T2G_prep(org_dataset = org_dataset, category = "KEGG", term = "id")
#' head(t2g)
T2G_prep <- function(org_dataset = NULL,
                     category = "GOBP",
                     genes = NULL,
                     term = c("description", "id"),
                     species_id = NULL) {
    term <- match.arg(term)
    org_dataset <- resolve_dataset(org_dataset, species_id, required = TRUE)

    # Query pathways
    path_map <- pathway_map(org_dataset = org_dataset,
                            genes = genes,
                            category = category)

    if (nrow(path_map) == 0) {
        warning("No pathways found for the given criteria")
        return(NULL)
    }

    conn <- open_database(org_dataset)
    on.exit(DBI::dbDisconnect(conn))
    # Retrieve Pathway Info
    # Query unique pathway information
    pathway_ids <- unique(path_map$pathwayID)
    pathways <- query_ids(
        conn, pathway_ids,
        "select i.* from pathwayInfo i join tmp_ids t on t.id = i.id"
    )
    pathways <- trim_column(pathways, c("description", "memo"))

    # Ensure same data type between tables
    path_map$pathwayID <- as.character(path_map$pathwayID)
    pathways$id <- as.character(pathways$id)

    DB <- dplyr::left_join(x = path_map,
                           y = pathways,
                           by = c("pathwayID" = "id"))

    if ("description" %in% names(DB) && "gene" %in% names(DB)) {
        if (term == "id") {
            return(DB[, c("pathwayID", "gene", "description")])
        }
        return(DB[, c("description", "gene")])
    } else {
        warning("Pathway or gene columns not found in final data")
        return(NULL)
    }
}

