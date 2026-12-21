#' Find Differentially Expressed Genes
#'
#' Compares two groups of samples with DESeq2 and gives the result for every
#' gene. Use it after [convert_id()] and [process_data()]; the significant
#' genes and the ranked measured genes then go to the enrichment analyses
#' (see the example below).
#'
#' @param counts Numeric matrix or data frame of read counts: one row per
#'   gene and one column per sample, e.g. the result of [process_data()].
#' @param groups Character vector with the group of each sample (column),
#'   e.g. `c("MRS1220", "MRS1220", "vehicle", "vehicle")`. There must be
#'   exactly two groups. If `NULL` (default), the groups are taken from the
#'   column names without the replicate number (e.g. `vehicle_hypoxia_rep1`
#'   becomes `vehicle_hypoxia`).
#' @param ref Character. The reference (control) group, e.g. `"vehicle"`.
#'   A positive `log2FoldChange` means higher in the other group. If `NULL`
#'   (default), the group of the first sample is the reference.
#' @param independent_filtering Logical. If `TRUE` (default, as in
#'   [DESeq2::results()]), genes with low mean counts are left out of the
#'   p-value adjustment and get `padj = NA`; this usually gives more
#'   significant genes. Use `FALSE` to adjust the p-values of all genes,
#'   e.g. to compare with iDEP when its "Independent filtering of lower
#'   counts" box is unchecked.
#'
#' @details
#' Needs the Bioconductor package DESeq2:
#' `BiocManager::install("DESeq2")`. The counts are rounded to whole numbers.
#' The comparison and the number of genes with an adjusted p-value below
#' 0.05 (up and down) are shown in a message.
#'
#' @returns A data frame with one row per gene, in the order of `counts`,
#' with the columns of [DESeq2::results()]:
#' \describe{
#'   \item{baseMean}{Mean of the normalized counts of all samples.}
#'   \item{log2FoldChange}{Log2 fold change, other group vs `ref`.}
#'   \item{lfcSE}{Standard error of the log2 fold change.}
#'   \item{stat}{Wald statistic.}
#'   \item{pvalue}{Wald test p-value.}
#'   \item{padj}{Benjamini-Hochberg adjusted p-value (`NA` for genes
#'     filtered out by DESeq2).}
#' }
#' @family enrichment
#' @export
#'
#' @examplesIf interactive() && curl::has_internet() && requireNamespace("DESeq2", quietly = TRUE) && requireNamespace("clusterProfiler", quietly = TRUE)
#' # Dataset name of Human, from search_species("Human")
#' org_dataset <- "hsapiens_gene_ensembl"
#'
#' # Needs the Bioconductor packages DESeq2 and clusterProfiler:
#' # BiocManager::install(c("DESeq2", "clusterProfiler"))
#'
#' # 1. Convert the gene symbols of the example data hypoxia_reads to
#' # Ensembl IDs, as in iDEP: rows of the same gene are added, and genes
#' # that cannot be converted keep their own IDs, so their reads count in
#' # the normalization
#' counts <- convert_id(genes = rownames(hypoxia_reads),
#'                      org_dataset = org_dataset,
#'                      data = hypoxia_reads,
#'                      keep_unmatched = TRUE)  # default; FALSE removes unconverted genes
#'
#' # 2. Clean the read counts: keep genes with at least 0.5 counts per
#' # million in at least 2 samples
#' counts <- process_data(data = counts,
#'                        missing_value = "geneMedian",
#'                        min_cpm = 0.5,
#'                        n_min_samples = 2)
#'
#' # 3. Differential expression: MRS1220 vs vehicle, and the significant
#' # genes (adjusted p-value < 0.05), up and down with MRS1220.
#' # (independent_filtering = FALSE adjusts the p-values of all genes)
#' res <- get_DEG(counts,
#'                groups = c("MRS1220", "MRS1220", "vehicle", "vehicle"),
#'                ref = "vehicle",
#'                independent_filtering = TRUE)
#' head(res)
#' sig <- res[which(res$padj < 0.05), ]
#' sig_lists <- list(UP = rownames(sig)[sig$log2FoldChange > 0],
#'                   DOWN = rownames(sig)[sig$log2FoldChange < 0])
#' lengths(sig_lists)
#'
#' # 4. GO Biological Process gene sets of the measured genes
#' gene_sets <- T2G_prep(org_dataset = org_dataset,
#'                       category = "GOBP",
#'                       genes = rownames(res))
#' head(gene_sets)
#'
#' # 5. Enrichment of the up and of the down genes (over-representation
#' # analysis), with the measured genes as the background.
#' # minGSSize / maxGSSize limit the gene set size. clusterProfiler counts
#' # only the genes in the background (universe); iDEP and ShinyGO count all
#' # genes of the genome, so the same limit removes more sets there.
#' ora <- lapply(sig_lists, function(genes) {
#'     result <- as.data.frame(
#'         clusterProfiler::enricher(gene = genes,
#'                                   TERM2GENE = gene_sets,
#'                                   universe = rownames(res),
#'                                   pvalueCutoff = 0.1,
#'                                   minGSSize = 5,
#'                                   maxGSSize = 2000))
#'     rownames(result) <- NULL
#'     result
#' })
#' head(ora$UP[, c("Description", "GeneRatio", "BgRatio",
#'                 "FoldEnrichment", "p.adjust")])
#' head(ora$DOWN[, c("Description", "GeneRatio", "BgRatio",
#'                   "FoldEnrichment", "p.adjust")])
#'
#' # 6. Gene set enrichment analysis (GSEA): all measured genes, ranked
#' # from most up to most down with MRS1220 by log2 fold change, as in iDEP
#' ranks <- res$log2FoldChange
#' names(ranks) <- rownames(res)
#' ranks <- sort(ranks[!is.na(ranks)], decreasing = TRUE)
#'
#' set.seed(1)  # GSEA uses permutations
#' gsea <- clusterProfiler::GSEA(geneList = ranks,
#'                               TERM2GENE = gene_sets,
#'                               pvalueCutoff = 0.1,
#'                               minGSSize = 5,
#'                               maxGSSize = 2000,
#'                               seed = TRUE)
#' result <- as.data.frame(gsea)
#' rownames(result) <- NULL
#' head(result[, c("Description", "setSize", "NES", "p.adjust")])
#'
get_DEG <- function(counts, groups = NULL, ref = NULL,
                    independent_filtering = TRUE) {
    counts <- as.matrix(counts)
    if (!is.numeric(counts) || ncol(counts) < 2) {
        stop("counts must be a numeric matrix or data frame with one column",
             " per sample", call. = FALSE)
    }
    if (anyNA(counts)) {
        stop("counts has missing values; replace them with process_data()",
             call. = FALSE)
    }
    if (is.null(groups)) groups <- detect_groups(colnames(counts))
    groups <- as.character(groups)
    if (length(groups) != ncol(counts)) {
        stop("groups must have one value per column of counts (",
             ncol(counts), ")", call. = FALSE)
    }
    levels <- unique(groups)
    if (length(levels) != 2) {
        stop("get_DEG() compares two groups; found ", length(levels), ": ",
             toString(levels), call. = FALSE)
    }
    if (is.null(ref)) ref <- groups[1]
    if (length(ref) != 1 || !ref %in% levels) {
        stop("ref must be one of: ", toString(levels), call. = FALSE)
    }
    other <- setdiff(levels, ref)
    if (!is.logical(independent_filtering) ||
        length(independent_filtering) != 1 || is.na(independent_filtering)) {
        stop("independent_filtering must be TRUE or FALSE", call. = FALSE)
    }
    if (!requireNamespace("DESeq2", quietly = TRUE)) {
        stop("get_DEG() needs the Bioconductor package DESeq2: ",
             "BiocManager::install(\"DESeq2\")", call. = FALSE)
    }

    counts <- round(counts)
    storage.mode(counts) <- "integer"
    samples <- data.frame(group = factor(groups, levels = c(ref, other)))
    dds <- DESeq2::DESeqDataSetFromMatrix(countData = counts,
                                          colData = samples,
                                          design = ~ group)
    dds <- suppressMessages(DESeq2::DESeq(dds))
    res <- as.data.frame(DESeq2::results(
        dds, independentFiltering = independent_filtering))
    sig <- which(res$padj < 0.05)
    message(other, " vs ", ref, ": ", length(sig),
            " genes with adjusted p-value < 0.05 (",
            sum(res$log2FoldChange[sig] > 0), " up, ",
            sum(res$log2FoldChange[sig] < 0), " down)")
    res
}
