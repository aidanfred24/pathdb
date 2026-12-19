#' Clean RNA-seq Read Counts
#'
#' Prepares raw RNA-seq read counts for differential expression analysis,
#' for example with DESeq2. The steps are:
#' 1. If `data` has one character column, use it as row names (gene IDs).
#' 2. Replace missing values (see `missing_value`).
#' 3. Round the counts to whole numbers.
#' 4. Remove genes with low counts: a gene is kept if its counts per
#'    million (CPM) are at least `min_cpm` in at least `n_min_samples`
#'    samples. A message tells how many genes are kept and removed.
#' 5. If `rescale = TRUE` and some counts exceed 2 billion, divide all
#'    counts by a common factor.
#' 6. Sort the genes from most to least variable (standard deviation).
#'
#' @details
#' The counts are not normalized or log-transformed. If a sample has only
#' zeros, steps 4 and 5 are skipped.
#'
#' As in iDEP, convert the gene IDs with [convert_id()] first and then clean
#' the converted counts, so that rows of the same gene are combined before
#' genes with low counts are removed.
#'
#' @param data Numeric matrix or data frame of raw read counts: one row per
#'   gene and one column per sample (at least two), like `hypoxia_reads`.
#' @param missing_value Character. How to replace missing values:
#'   `"geneMedian"` (default; median of the gene), `"treatAsZero"` (zero)
#'   or `"groupMedian"` (median of the gene in its sample group, taken from
#'   the column names).
#' @param min_cpm Numeric. Minimum counts per million.
#' @param n_min_samples Numeric. Minimum number of samples that reach
#'   `min_cpm`.
#' @param rescale Logical. If `TRUE` and some counts exceed 2 billion,
#'   divide all counts by a common factor.
#'
#' @returns A numeric matrix of whole-number counts, with genes in rows
#'   (most variable first) and samples in columns.
#' @family enrichment
#' @export
#' @seealso The example of [get_DEG()] uses this function in the
#'   whole analysis of a data frame.
#'
#' @examples
#' # Raw read counts of the example data: genes in rows, 4 samples
#' dim(hypoxia_reads)
#'
#' # Keep the genes with at least 0.5 counts per million in at least
#' # 2 samples
#' counts <- process_data(data = hypoxia_reads,
#'                        missing_value = "geneMedian",
#'                        min_cpm = 0.5,
#'                        n_min_samples = 2)
#' dim(counts)
#' head(counts)
process_data <- function(data,
                         missing_value = "geneMedian",
                         min_cpm = 0.5,
                         n_min_samples = 1,
                         rescale = FALSE) {
    missing_value <- match.arg(missing_value,
                               c("geneMedian", "treatAsZero", "groupMedian"))

    # Check for gene ids in data frame
    if (is.data.frame(data)) {
        char_cols <- sapply(data, function(x) is.character(x) || is.factor(x))

        if (sum(char_cols) > 1) {
            stop("Data frame must have only one column of character ",
                 "or factor (gene IDs) data.", call. = FALSE)

        } else if (sum(char_cols) == 1) {

            # Assign gene ids to rownames
            id_col <- which(char_cols)
            rownames(data) <- trimws(as.character(data[, id_col]))
            data <- data[, !char_cols]

        }
    }
    # Sort by standard deviation
    data <- data[order(-apply(data, 1, sd, na.rm = TRUE)), ]

    # Missing values in expression data
    if (sum(is.na(data)) > 0) {
        if (missing_value == "geneMedian") {
            # Get row medians
            row_medians <- apply(data, 1, function(y) median(y, na.rm = TRUE))
            # Find missing vals in each column, replace with respective median
            for (i in seq_len(ncol(data))) {
                val_miss_row <- which(is.na(data[, i]))
                data[val_miss_row, i] <- row_medians[val_miss_row]
            }
        } else if (missing_value == "treatAsZero") {
            # Enter 0 for any NA
            data[is.na(data)] <- 0
        } else if (missing_value == "groupMedian") {
            # Detect column names in same experimental group
            sample_groups <- detect_groups(colnames(data))

            for (group in unique(sample_groups)) {
                samples <- which(sample_groups == group)
                # Row medians of sample group
                row_medians <- apply(
                    data[, samples, drop = FALSE],
                    1,
                    function(y) median(y, na.rm = TRUE)
                )
                # Find missing vals in each column, replace with group median
                for (i in samples) {
                    missing <- which(is.na(data[, i]))
                    if (length(missing) > 0) {
                        data[missing, i] <- row_medians[missing]
                    }
                }
            }
            # If any NAs left, replace with row median
            if (sum(is.na(data)) > 0) {
                row_medians <- apply(
                    data,
                    1,
                    function(y) median(y, na.rm = TRUE)
                )
                for (i in seq_len(ncol(data))) {
                    missing <- which(is.na(data[, i]))
                    data[missing, i] <- row_medians[missing]
                }
            }
        }
    }

    data <- round(data, 0)
    # a sample with only zeros has no CPM: skip the filter
    if (any(apply(data, 2, function(col) all(col == 0)))) {
        message("A sample has only zeros, so genes with low counts were ",
                "not removed.")
        return(as.matrix(data))
    }

    # Keep genes with at least min_cpm counts per million in at least
    # n_min_samples samples
    counts <- as.matrix(data)
    cpm <- t(t(counts) / colSums(counts)) * 1e6
    n_genes <- nrow(data)
    data <- data[which(rowSums(cpm >= min_cpm) >= n_min_samples), ,
                 drop = FALSE]
    message(format_count(nrow(data)), " of ", format_count(n_genes),
            " genes kept (at least ", min_cpm, " counts per million in at ",
            "least ", n_min_samples,
            if (n_min_samples == 1) " sample); " else " samples); ",
            format_count(n_genes - nrow(data)),
            " genes removed for low counts.")
    if (nrow(data) == 0) {
        warning("No gene has at least ", min_cpm, " counts per million in ",
                n_min_samples, " samples; lower min_cpm or n_min_samples",
                call. = FALSE)
        return(as.matrix(data))
    }

    if (max(data) > 2e9) {

        if (rescale){
            # ratio of max data (problematic value) to largest integer
            scale_factor <- max(data) / (2^32 - 1)
            # round scale_factor up to a multiple of 10
            scale_factor <- ceiling(scale_factor / 10 + 1) * 10
            # divide by scale factor and round to the nearest integer,
            # for the entire matrix,
            data <- round(data / scale_factor)

            message("Count data divided by ", scale_factor,
                    " and rounded to the nearest integer")

        } else {
            message("Data contains values greater than 2 billion, which ",
                    "can cause integer overflow errors in other packages. ",
                    "Consider rescale = TRUE.")
        }
    }

    # Sort by row standard deviation
    data <- data[order(-apply(data, 1, sd)), , drop = FALSE]

    return(as.matrix(data))
}

#' Number with a thousands separator, e.g. 13,038
#'
#' @param x Number.
#' @returns Character.
#' @noRd
format_count <- function(x) {
    format(x, big.mark = ",", scientific = FALSE, trim = TRUE)
}

#' Sample groups from sample names
#'
#' Removes the replicate number from the end of each sample name, e.g.
#' `vehicle_hypoxia_rep1` and `vehicle_hypoxia_Rep2` become
#' `vehicle_hypoxia`.
#'
#' @param sample_names Character vector of sample (column) names.
#' @returns Character vector with the group of each sample.
#' @noRd
detect_groups <- function(sample_names) {
    sample_group <- gsub("[0-9]*$", "", sample_names)
    sample_group <- gsub("_$", "", sample_group)
    sample_group <- gsub("_(Rep|rep|REP)$", "", sample_group)
    as.character(sample_group)
}
