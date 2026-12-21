#' Get Gene Information
#'
#' Gives information on the genes of a species: all genes, or the genes in
#' a list of IDs of any type.
#'
#' @param org_dataset Character. Dataset name of the species from
#'   [search_species()], e.g. `"hsapiens_gene_ensembl"` (Human).
#' @param genes Character vector of gene IDs of any type supported by
#'   [convert_id()]. If `NULL` (default), all genes are returned.
#' @inheritParams pathdb-deprecated
#'
#' @returns A data frame from the `geneInfo` table, one row per gene. With
#'   `genes`, only the genes found are returned, in input order, and the
#'   input ID is added as the first column, `input_id`. Some columns are
#'   empty for some species:
#'   \describe{
#'     \item{ensembl_gene_id}{Ensembl gene ID, or the gene ID of the source
#'       database.}
#'     \item{symbol, entrezgene_id}{Gene symbol and Entrez gene ID.}
#'     \item{description}{Gene name.}
#'     \item{gene_biotype}{Gene type, e.g. protein_coding or lncRNA.}
#'     \item{chromosome_name, band, start_position}{Location.}
#'     \item{genomeSpan, transcript_count, transcript_length, cds_length,
#'       FiveUTR, ThreeUTR, nExons}{Gene structure.}
#'     \item{percentage_gc_content}{GC content in percent.}
#'   }
#' @family genes and IDs
#' @export
#'
#' @examplesIf interactive() && curl::has_internet()
#' # Dataset name of Human, from search_species("Human")
#' org_dataset <- "hsapiens_gene_ensembl"
#'
#' # The example data hypoxia_reads has gene symbols as row names
#' head(rownames(hypoxia_reads))
#'
#' # Information on these genes. Any ID type works, because the IDs are
#' # matched to Ensembl IDs first (see convert_id()). Column input_id shows
#' # the ID you gave.
#' genes <- get_genes(org_dataset = org_dataset,
#'                    genes = rownames(hypoxia_reads))
#' head(genes)
#'
#' # Information on all genes of Human
#' all_genes <- get_genes(org_dataset = org_dataset)
#' head(all_genes)
#'
get_genes <- function(org_dataset = NULL,
                      genes = NULL,
                      species_id = NULL) {
    org_dataset <- resolve_dataset(org_dataset, species_id, required = TRUE)

    gene_table <- get_table(org_dataset = org_dataset,
                            table = "geneInfo")
    for (col in intersect(c("symbol", "description"), names(gene_table))) {
        gene_table[[col]] <- trimws(gene_table[[col]])
    }

    if (!is.null(genes)) {
        genes <- convert_id(genes = genes,
                            org_dataset = org_dataset)

        if (is.null(genes)) {
            return(cbind(input_id = character(0), gene_table[0, ]))
        }
        ix <- match(toupper(genes$ens), toupper(gene_table$ensembl_gene_id))
        gene_table <- cbind(input_id = genes$id, gene_table[ix, ])
        gene_table <- gene_table[!is.na(ix), ]
        rownames(gene_table) <- NULL
    }

    return(gene_table)
}
