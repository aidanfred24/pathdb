#' Query a database for a (possibly very long) list of IDs
#'
#' Writes `ids` to a temporary table `tmp_ids` (column `id`) and runs `sql`,
#' which should join against `tmp_ids`. Safer and faster than pasting
#' thousands of IDs into an `IN (...)` clause, which can exceed SQLite's
#' maximum statement length and breaks on IDs containing quotes.
#'
#' @param conn A connection from `open_database()`.
#' @param ids Character vector of IDs.
#' @param sql Character. SQL query that uses the table `tmp_ids`.
#' @param params Optional list of values for the `?` in `sql`.
#' @returns A data frame with the query result.
#' @noRd
query_ids <- function(conn, ids, sql, params = NULL) {
    DBI::dbWriteTable(conn, "tmp_ids",
                      data.frame(id = unique(as.character(ids))),
                      temporary = TRUE, overwrite = TRUE)
    on.exit(DBI::dbRemoveTable(conn, "tmp_ids", temporary = TRUE))
    DBI::dbGetQuery(conn, sql, params = params)
}

#' Gene-pathway pairs of a species, for all genes or the given genes
#'
#' Reads the gene-pathway pairs of one or more pathway categories, for all
#' genes or for the given genes only. Used by [T2G_prep()] and by the
#' deprecated `path_filter()`.
#'
#' @param org_dataset Dataset name of the species.
#' @param genes Optional character vector of gene IDs of any supported ID
#'   type; they are converted with [convert_id()].
#' @param category Character vector of pathway categories. A warning is
#'   given for names that do not exist.
#'
#' @returns A data frame with one row per gene-pathway pair: `gene` (Ensembl
#'   or source database ID), `pathwayID` and `category`. STRING-db species
#'   have an additional column `IEA`. For large species and categories the
#'   result can be big (Human GOBP: ~1.4 million rows).
#' @noRd
pathway_map <- function(org_dataset,
                        genes = NULL,
                        category = "GOBP") {
    conn <- open_database(org_dataset)
    on.exit(DBI::dbDisconnect(conn))

    ens_ids <- NULL
    if (!is.null(genes)) {
        gene_map <- convert_id(genes = genes, org_dataset = org_dataset)
        if (is.null(gene_map) || nrow(gene_map) == 0) {
            stop("Could not map any genes to Ensembl IDs.")
        }
        ens_ids <- unique(gene_map$ens)
    }

    pathway_pairs(conn, category = category, ens_ids = ens_ids)
}

#' Gene-pathway pairs from an open database
#'
#' @param conn A connection from `open_database()`.
#' @param category Character vector of pathway categories.
#' @param ens_ids Optional character vector of gene IDs (as in the
#'   `pathway` table) to restrict the result to.
#' @param distinct_pathways Logical. If `TRUE`, return only the distinct
#'   `pathwayID` and `category` columns (no genes).
#' @returns A data frame from the `pathway` table.
#' @noRd
pathway_pairs <- function(conn, category, ens_ids = NULL,
                          distinct_pathways = FALSE) {
    check_categories(conn, category)
    cols <- if (distinct_pathways) "distinct pathwayID, category" else "*"
    sql <- paste0("select ", cols, " from pathway where category in (",
                  paste(rep("?", length(category)), collapse = ", "), ")")
    if (is.null(ens_ids)) {
        pairs <- DBI::dbGetQuery(conn, sql, params = as.list(category))
    } else {
        # Some gene IDs are stored with a space before or after them (e.g.
        # the first and last gene of each KEGG pathway in release data115),
        # so look up these forms too
        ens_ids <- unique(as.character(ens_ids))
        pairs <- query_ids(conn,
                           c(ens_ids, paste0(" ", ens_ids),
                             paste0(ens_ids, " ")),
                           paste(sql, "and gene in (select id from tmp_ids)"),
                           params = as.list(category))
    }
    trim_column(pairs, "gene")
}

#' Remove spaces around the values of a character column
#'
#' Some values in the databases have a space before or after them, e.g.
#' gene IDs in the table `pathway` and pathway names in `pathwayInfo`.
#' Removing them can make rows identical, which are then kept once.
#'
#' @param x Data frame.
#' @param cols Names of the columns to clean; columns that are missing or
#'   not character are skipped.
#' @returns `x` without the spaces, and without repeated rows if any appeared.
#' @noRd
trim_column <- function(x, cols) {
    changed <- FALSE
    for (col in intersect(cols, names(x))) {
        if (!is.character(x[[col]])) next
        trimmed <- trimws(x[[col]])
        if (!identical(trimmed, x[[col]])) {
            x[[col]] <- trimmed
            changed <- TRUE
        }
    }
    if (changed) {
        x <- unique(x)
        rownames(x) <- NULL
    }
    x
}

#' Warn about pathway categories that do not exist for a species
#'
#' @param conn A connection from `open_database()`.
#' @param category Character vector of pathway categories.
#' @returns Invisible `NULL`; warns if a category is unknown.
#' @noRd
check_categories <- function(conn, category) {
    if (!"categories" %in% DBI::dbListTables(conn)) return(invisible(NULL))
    known <- DBI::dbGetQuery(conn, "select categories from categories")[[1]]
    unknown <- setdiff(category, known)
    if (length(unknown) > 0) {
        warning("Pathway category not found for this species: ",
                paste(unknown, collapse = ", "),
                ". See path_categories() for valid names.", call. = FALSE)
    }
    invisible(NULL)
}

#' Stop unless `species` is one dataset name or one species ID
#'
#' @param species Dataset name (e.g. "hsapiens_gene_ensembl") or species ID.
#' @returns `NULL`, invisibly; raises an error otherwise.
#' @noRd
check_species <- function(species) {
    if (length(species) != 1 || is.na(species) ||
        !(is.character(species) || is.numeric(species)) ||
        !nzchar(trimws(species))) {
        stop("Give one dataset name, e.g. \"hsapiens_gene_ensembl\".",
             " Use search_species() to find it.", call. = FALSE)
    }
    invisible(NULL)
}

#' Find one species in the species list
#'
#' Dataset names (column `ensembl_dataset` of `orgInfo`) generally stay the
#' same between releases and are matched ignoring letter case. A number is
#' a species ID of pathdb 0.1.0 (release data113); it is translated to its
#' dataset name with `legacy_dataset()`, because species IDs differ between
#' releases.
#'
#' @param species Dataset name (e.g. "hsapiens_gene_ensembl") or species ID
#'   of pathdb 0.1.0.
#' @returns One-row data frame from the `orgInfo` table.
#' @noRd
find_species <- function(species) {
    species <- resolve_dataset(species)
    conn <- open_database()
    on.exit(DBI::dbDisconnect(conn))
    hit <- DBI::dbGetQuery(
        conn,
        "select * from orgInfo where ensembl_dataset = ? collate nocase;",
        params = list(trimws(species)))
    if (nrow(hit) == 0) {
        stop("Species \"", species, "\" not found in release ", db_release(),
             ". Use search_species() to find its dataset name.", call. = FALSE)
    }
    hit[1, , drop = FALSE]
}

#' Dataset name of a species ID of pathdb 0.1.0
#'
#' pathdb 0.1.0 identified a species by its ID in release data113 (e.g. 96
#' for Human). IDs differ between releases (in data115, 96 is another
#' species), so the ID is looked up in the species list of data113 and its
#' dataset name is used. The data113 species list (a 20 MB download) is
#' downloaded once if needed. A deprecation warning is given once per ID
#' and session.
#'
#' @param id Number. Species ID of pathdb 0.1.0.
#' @returns Character. Dataset name, e.g. "hsapiens_gene_ensembl".
#' @noRd
legacy_dataset <- function(id) {
    id <- as.numeric(id)
    key <- as.character(id)
    known <- pathdb_state$legacy_ids
    if (is.null(known[[key]])) {
        old <- options(pathdb.db_version = legacy_release)
        on.exit(options(old))
        conn <- open_database()
        hit <- DBI::dbGetQuery(
            conn, "select ensembl_dataset from orgInfo where id = ?;",
            params = list(id))
        DBI::dbDisconnect(conn)
        if (nrow(hit) == 0) {
            stop("Species ID ", id, " not found. Species IDs of pathdb 0.1.0 ",
                 "are deprecated: use search_species() to find the dataset ",
                 "name of the species.", call. = FALSE)
        }
        known[[key]] <- hit$ensembl_dataset[1]
        pathdb_state$legacy_ids <- known
        warning("Species IDs are deprecated; use the dataset name instead. ",
                "Species ID ", id, " is org_dataset = \"", known[[key]], "\". ",
                "Species IDs differ between database releases; dataset names ",
                "generally stay the same. See ?search_species.", call. = FALSE)
    }
    known[[key]]
}

#' Dataset from the arguments `org_dataset` and the deprecated `species_id`
#'
#' @param org_dataset Dataset name, species ID of pathdb 0.1.0, or `NULL`.
#' @param species_id Species ID of pathdb 0.1.0, or `NULL`.
#' @param required If `TRUE`, stop when both are `NULL`.
#' @returns The dataset name (a species ID is translated with
#'   `legacy_dataset()`), or `NULL` if both are `NULL`.
#' @noRd
resolve_dataset <- function(org_dataset = NULL, species_id = NULL,
                            required = FALSE) {
    if (!is.null(species_id)) {
        if (!is.null(org_dataset)) {
            stop("Give org_dataset or species_id, not both.", call. = FALSE)
        }
        org_dataset <- species_id
    }
    if (is.null(org_dataset)) {
        if (required) {
            stop("Give a dataset name, e.g. \"hsapiens_gene_ensembl\".",
                 " Find it with search_species().", call. = FALSE)
        }
        return(NULL)
    }
    check_species(org_dataset)
    if (!is.na(suppressWarnings(as.numeric(org_dataset)))) {
        org_dataset <- legacy_dataset(org_dataset)
    }
    org_dataset
}

#' Columns of the species list shown to users
#'
#' @param org Data frame. Rows of the `orgInfo` table.
#' @returns Data frame with columns `org_dataset` (from `ensembl_dataset`),
#'   `name`, `taxon_id`, `academicName` and `group`.
#' @noRd
species_columns <- function(org) {
    out <- org[, c("ensembl_dataset", "name", "taxon_id", "academicName",
                   "group"), drop = FALSE]
    names(out)[1] <- "org_dataset"
    rownames(out) <- NULL
    out
}

#' Does a text start with `query`, or contain it at the start of a word?
#'
#' Ignores letter case; `query` is plain text, not a regular expression.
#' @param query Character. Text to find.
#' @param x Character vector to search.
#' @returns Logical vector, `FALSE` for `NA`.
#' @noRd
starts_word <- function(query, x) {
    query <- gsub("([][{}()+*^$|\\\\?.])", "\\\\\\1", trimws(query))
    !is.na(x) & grepl(paste0("(^|[^[:alnum:]])", query), x,
                      ignore.case = TRUE, perl = TRUE)
}
