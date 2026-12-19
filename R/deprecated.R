#' Deprecated Functions and Arguments in pathdb
#'
#' This function and argument of pathdb 0.1.0 still work, with a warning,
#' so that existing code keeps running. They will be removed in a later
#' version.
#'
#' * `path_filter()`: use [get_pathways()] with `keep_genes = TRUE` (one row
#'   per gene and pathway, with the pathway names), or [T2G_prep()] for gene
#'   sets.
#' * The argument `species_id` (e.g. `species_id = 96` for Human): use
#'   `org_dataset` with the dataset name from [search_species()], e.g.
#'   `org_dataset = "hsapiens_gene_ensembl"`.
#'
#' To run code written for pathdb 0.1.0 unchanged, set
#' `options(pathdb.db_version = "data113")` at its start: pathdb then uses
#' release data113, as 0.1.0 did, and [search_species()] also returns the
#' column `id` with the species IDs of 0.1.0 (e.g. 96 for Human).
#'
#' @section Species IDs:
#' pathdb 0.1.0 identified a species by its ID in database release data113.
#' Species IDs differ between releases (in data115, the default, 96 is not
#' Human), so a species ID, given as `species_id` or as a number in
#' `org_dataset`, is always read as an ID of data113 and translated to its
#' dataset name; the warning shows that name. Dataset names generally stay
#' the same between releases. The data113 species list (a 20 MB download)
#' is downloaded once if needed.
#'
#' @param org_dataset Character. Dataset name of the species from
#'   [search_species()], e.g. `"hsapiens_gene_ensembl"` (Human).
#' @param species_id Deprecated. Species ID of pathdb 0.1.0, e.g. `96` for
#'   Human; use `org_dataset` instead (see "Species IDs" in
#'   [pathdb-deprecated]).
#' @param genes Character vector of gene IDs of any type supported by
#'   [convert_id()]. If `NULL` (default), all genes of the categories.
#' @param category Character vector of pathway categories, e.g. `"GOBP"`
#'   (default). See [path_categories()].
#'
#' @returns `path_filter()`: a data frame with one row per gene and
#'   pathway, with the columns `gene` (Ensembl gene ID), `pathwayID` and
#'   `category`.
#'
#' @name pathdb-deprecated
#' @aliases path_filter
#' @examplesIf interactive() && curl::has_internet()
#' # pathdb 0.1.0 code still works, with warnings:
#' pf <- path_filter(species_id = 99, category = "GOBP")   # Indian cobra
#'
#' # Now: use the dataset name, from search_species("Indian cobra")
#' gene_sets <- T2G_prep("nnaja_gene_ensembl", category = "GOBP")
NULL

#' @rdname pathdb-deprecated
#' @export
path_filter <- function(org_dataset = NULL,
                        genes = NULL,
                        category = "GOBP",
                        species_id = NULL) {
    .Deprecated(msg = paste(
        "path_filter() is deprecated. Use get_pathways(keep_genes = TRUE),",
        "or T2G_prep() for gene sets."))
    org_dataset <- resolve_dataset(org_dataset, species_id, required = TRUE)
    pathway_map(org_dataset = org_dataset, genes = genes, category = category)
}
