#' Convert Gene IDs to Ensembl or Entrez IDs
#'
#' Converts gene IDs (symbols, Entrez, RefSeq, UniProt and others) to
#' Ensembl gene IDs, which the pathway tables use, or to Entrez gene IDs.
#' To convert the row names of a table, also give the table in `data`.
#'
#' @details
#' * All ID types in the `mapping` table of the species can be converted;
#'   `get_table(org_dataset, "idIndex")` lists them. Letter case is ignored.
#' * Only the most common ID type in `genes` is used. IDs of other types
#'   are reported in a message and left out.
#' * If an ID matches several genes, one is kept. Without `data`, several
#'   IDs can match the same gene and all are listed. With `data`, the rows
#'   that match the same gene are combined into one with `multiple_map`,
#'   as in iDEP.
#' * A number can be an ID of several types (e.g. an Entrez ID and a
#'   GeneCards ID); prefer IDs that are not plain numbers.
#'
#' @param genes Character vector of gene IDs, e.g. `rownames(counts)`.
#'   Spaces at the start and end and quotes are removed, text after a
#'   space, tab or comma is ignored, and IDs shorter than two characters
#'   are left out.
#' @param data Optional matrix or data frame with `genes` as row names or
#'   in a column. If given, it is returned with the converted IDs.
#' @param org_dataset Character. Dataset name of the species from
#'   [search_species()], e.g. `"hsapiens_gene_ensembl"` (Human).
#' @param id_type Character. `"ens"` (default) for Ensembl gene IDs or
#'   `"entrez"` for Entrez gene IDs. Not all genes have an Entrez ID, and
#'   several genes can share one.
#' @param multiple_map Character. How to combine the rows of `data` that
#'   match the same gene: `"sum"` (default, e.g. transcript counts to gene
#'   counts), `"mean"`, `"median"`, `"max"` (of each sample), or `"max_sd"`
#'   (keep only the row with the highest standard deviation; nothing is
#'   added, so counts are never counted twice). Missing values
#'   are ignored. Only used with `data`.
#' @param keep_unmatched Logical. Only used with `data` and
#'   `id_type = "ens"`. `TRUE` (default) keeps the rows whose ID cannot be
#'   converted, with their own ID (upper case) as row name. Their reads
#'   still count in the normalization, as in iDEP; they are in no pathway,
#'   so the enrichment ignores them. `FALSE` removes them, so all row names
#'   are Ensembl IDs.
#' @inheritParams pathdb-deprecated
#'
#' @returns A data frame, or `NULL` with a message if `org_dataset` is missing,
#'   `id_type` is invalid or no ID is found.
#'   * Without `data`: one row per converted gene, in the order of `genes`,
#'     with the columns `id` (input ID, upper case) and `ens` or
#'     `entrezgene_id`.
#'   * With `data`: `data` with Ensembl IDs as row names
#'     (`id_type = "ens"`) or with an added column `entrez`
#'     (`id_type = "entrez"`). Rows that cannot be converted keep their
#'     own ID (`keep_unmatched = TRUE`, default) or are removed
#'     (`keep_unmatched = FALSE`, and always with `id_type = "entrez"`).
#' @family genes and IDs
#' @family enrichment
#' @export
#'
#' @seealso The example of [get_DEG()] uses this function in the
#'   whole analysis of a data frame. As in iDEP, convert the IDs of read
#'   counts first, then clean them with [process_data()].
#'
#' @examplesIf interactive() && curl::has_internet()
#' # Uses the Human database (about 1.2 GB download the first time)
#'
#' # Dataset name of Human, from search_species("Human")
#' org_dataset <- "hsapiens_gene_ensembl"
#'
#' # Gene symbols to Ensembl gene IDs
#' convert_id(genes = c("TP53", "BRCA1", "EGFR"), org_dataset = org_dataset)
#'
#' # ... or to Entrez gene IDs
#' convert_id(genes = c("TP53", "BRCA1", "EGFR"), org_dataset = org_dataset,
#'            id_type = "entrez")
#'
#' # Convert the row names (gene symbols) of the example data
#' counts <- convert_id(genes = rownames(hypoxia_reads),
#'                      data = hypoxia_reads,
#'                      org_dataset = org_dataset)
#' head(counts)
#'
#' # Genes that cannot be converted keep their own IDs;
#' # keep_unmatched = FALSE removes them, so all row names are Ensembl IDs
#' counts <- convert_id(genes = rownames(hypoxia_reads),
#'                      data = hypoxia_reads,
#'                      org_dataset = org_dataset,
#'                      keep_unmatched = FALSE)
convert_id <- function(genes,
                       data = NULL,
                       org_dataset = NULL,
                       id_type = "ens",
                       multiple_map = c("sum", "mean", "median", "max",
                                        "max_sd"),
                       keep_unmatched = TRUE,
                       species_id = NULL) {
    multiple_map <- match.arg(multiple_map)
    if (!is.logical(keep_unmatched) || length(keep_unmatched) != 1 ||
        is.na(keep_unmatched)) {
        stop("keep_unmatched must be TRUE or FALSE", call. = FALSE)
    }
    org_dataset <- resolve_dataset(org_dataset, species_id)
    if (is.null(org_dataset)) {
        message("Please give a dataset name, e.g. \"hsapiens_gene_ensembl\";",
                " find it with search_species()")
        return(NULL)
    } else if (!id_type %in% c("ens", "entrez")){
        message("Invalid ID type selected")
        return(NULL)
    }

    # Clean the raw genes vector
    # Remove quotes, raises SQL error
    cl_genes <- gsub(pattern = "[\"']", replacement = "", x = trimws(genes))

    # Split genes by tabs, whitespace, newlines; take first element
    # nothing is preserved following whitespace
    cl_genes <- sapply(strsplit(cl_genes, split = "[\t \n,]+"), function(x) x[1])

    # Make uppercase, trim any other whitespace
    cl_genes <- toupper(trimws(cl_genes))

    # genes should have at least two characters
    valid_id <- which(nchar(cl_genes) > 1)
    cl_genes <- cl_genes[valid_id]

    conn_db <- open_database(org_dataset)
    on.exit(DBI::dbDisconnect(conn_db))

    result <- query_ids(
        conn_db, cl_genes,
        "select m.id, m.ens, m.idType from mapping m
         join tmp_ids t on t.id = m.id"
    )

    if (nrow(result) == 0) {
        message("No gene matches found")
        return(NULL)
    }

    if (id_type == "entrez"){
        entrez <- query_ids(
            conn_db, toupper(result$ens),
            "select g.ensembl_gene_id, g.entrezgene_id from geneInfo g
             join tmp_ids t on t.id = upper(g.ensembl_gene_id)"
        )
        entrez$ens_key <- toupper(entrez$ensembl_gene_id)
        result$ens_key <- toupper(result$ens)
        result <- merge(x = result,
                        y = entrez[, c("ens_key", "entrezgene_id")],
                        by = "ens_key",
                        all.x = TRUE)
        result$ens_key <- NULL

        result <- result[!is.na(result$entrezgene_id),]
    }

    # resolve multiple ID types, get the most matched
    best_id_type <- as.integer(
        names(
            sort(
                table(result$idType),
                decreasing = TRUE
            )
        )[1]
    )
    dropped <- setdiff(result$id, result$id[result$idType == best_id_type])
    if (length(dropped) > 0) {
        message(length(dropped), " ID(s) of a different ID type were not ",
                "converted (only the most common ID type is used): ",
                paste(utils::head(dropped, 10), collapse = ", "),
                if (length(dropped) > 10) ", ...")
    }
    result <- result[result$idType == best_id_type, ]

    # Put the results in input order. An ID that matches several genes
    # keeps only its first match in the mapping table.
    result <- result[order(match(result$id, cl_genes)), ]
    result <- result[!duplicated(result$id), ]
    out_col <- if (id_type == "ens") "ens" else "entrezgene_id"
    n_kept <- 0  # rows kept with their own ID (keep_unmatched)

    if (is.null(data) || is.null(dim(data))) {
        result <- result[, c("id", out_col)]
        rownames(result) <- NULL
    } else {
        # Row names before converting: a matrix can repeat a row name (e.g.
        # one row per transcript), which as.data.frame() would change
        data_rownames <- rownames(data)
        if (is.matrix(data)) data <- as.data.frame(data, optional = TRUE)
        if (length(genes) != nrow(data)) {
            stop("genes must have one ID per row of data, e.g. ",
                 "genes = rownames(data)", call. = FALSE)
        }
        # genes are the row names of data, or one of its columns
        match_idx <- which(vapply(data, function(col) {
            identical(as.character(col), as.character(genes))
        }, logical(1)))
        gene_col <- colnames(data)[match_idx][1]

        if (is.na(gene_col)) {
            if (identical(data_rownames, as.character(genes))) {
                gene_col <- "rownames"
                data$rownames <- data_rownames
            } else {
                stop("genes must be the row names or a column of data",
                     call. = FALSE)
            }
        }

        # Leave out the IDs shorter than two characters
        data <- data[valid_id, , drop = FALSE]
        # Replace gene column with cleaned gene IDs
        data[[gene_col]] <- cl_genes

        conversion_table <- result[, c("id", out_col)]

        colnames(conversion_table) <- c(gene_col, id_type)

        result <- dplyr::left_join(
            x = conversion_table,
            y = data,
            by = gene_col
        )

        # Rows that cannot be converted: keep them with their own ID, as
        # iDEP does, in the order of data
        unmatched <- data[!data[[gene_col]] %in% conversion_table[[gene_col]],
                          , drop = FALSE]
        if (keep_unmatched && id_type == "ens" && nrow(unmatched) > 0) {
            unmatched[[id_type]] <- unmatched[[gene_col]]
            n_kept <- length(unique(unmatched[[gene_col]]))
            result <- rbind(result, unmatched[, names(result)])
            result <- result[order(match(result[[gene_col]],
                                         data[[gene_col]])), ]
            message(nrow(unmatched), " row(s) whose ID could not be ",
                    "converted are kept with their own ID, as in iDEP; ",
                    "keep_unmatched = FALSE removes them")
        } else if (nrow(unmatched) > 0) {
            message(nrow(unmatched), " row(s) whose ID could not be ",
                    "converted are removed",
                    if (id_type == "ens") " (keep_unmatched = FALSE)")
        }

        # Several rows for one gene: combine them (as iDEP does)
        result <- combine_rows(result, key = id_type,
                               multiple_map = multiple_map)

        if (id_type == "ens"){
            # check.names = FALSE keeps sample names such as "1h_rep1"
            result <- data.frame(result[, -2, drop = FALSE],
                                 row.names = result[, 2],
                                 check.names = FALSE)
        }

        if (gene_col == "rownames") result$rownames <- NULL
    }

    message(paste(nrow(result) - n_kept, "genes found with selected ID type"))
    return(result)
}

#' Combine Rows That Map to the Same Gene
#'
#' Rows with the same value in column `key` are combined into one row, at
#' the place of the first of them. Numeric columns are combined with
#' `multiple_map` (missing values are ignored; all missing gives `NA`);
#' other columns keep the value of the first row, or of the kept row for
#' `"max_sd"`. Follows the "Multiple mapped IDs" option of iDEP.
#'
#' @param df Data frame.
#' @param key Name of the column with the gene IDs.
#' @param multiple_map `"sum"`, `"mean"`, `"median"`, `"max"` or
#'   `"max_sd"` (keep the row with the highest standard deviation; on ties,
#'   the first row).
#' @returns `df` with one row per value of `key`.
#' @noRd
combine_rows <- function(df, key, multiple_map) {
    groups <- split(seq_len(nrow(df)), factor(df[[key]],
                                             levels = unique(df[[key]])))
    multi <- groups[lengths(groups) > 1]
    if (length(multi) == 0) return(df)

    numeric_cols <- which(vapply(df, is.numeric, logical(1)) &
                              names(df) != key)
    first <- vapply(multi, function(i) i[1], integer(1))

    if (multiple_map == "max_sd") {
        row_sd <- rep(0, nrow(df))
        if (length(numeric_cols) > 0) {
            row_sd <- apply(as.matrix(df[, numeric_cols, drop = FALSE]), 1,
                            stats::sd, na.rm = TRUE)
            row_sd[is.na(row_sd)] <- 0
        }
        keep <- vapply(multi, function(i) i[which.max(row_sd[i])], integer(1))
        df[first, ] <- df[keep, ]
    } else {
        fun <- switch(multiple_map, sum = sum, mean = mean,
                      median = stats::median, max = max)
        for (j in numeric_cols) {
            df[first, j] <- vapply(multi, function(i) {
                x <- df[[j]][i]
                if (all(is.na(x))) NA_real_ else as.numeric(fun(x, na.rm = TRUE))
            }, numeric(1))
        }
    }
    message(sum(lengths(multi)), " rows match ", length(multi),
            " gene(s) with more than one row; combined into one row per ",
            "gene (multiple_map = \"", multiple_map, "\")")
    df[-setdiff(unlist(multi), first), , drop = FALSE]
}
