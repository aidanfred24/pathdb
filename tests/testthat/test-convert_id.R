test_that("convert_id converts vector", {
    skip_if_offline()
    skip_on_cran()

    data(hypoxia_reads)
    genes <- rownames(hypoxia_reads)[1:10]

    conv <- suppressMessages(convert_id(genes = genes, org_dataset = "nnaja_gene_ensembl"))
    expect_s3_class(conv, "data.frame")
    expect_in(c("id", "ens"), colnames(conv))
})

test_that("convert_id converts with data", {
    skip_if_offline()
    skip_on_cran()

    data(hypoxia_reads)
    genes <- rownames(hypoxia_reads)[1:10]
    sub_data <- hypoxia_reads[1:10, ]

    conv_data <- suppressMessages(
        convert_id(genes = genes, data = sub_data, org_dataset = "nnaja_gene_ensembl")
    )
    expect_s3_class(conv_data, "data.frame")
    expect_equal(class(rownames(conv_data)), "character")
})

test_that("keep_unmatched keeps rows that cannot be converted", {
    skip_if_offline()
    skip_on_cran()

    counts <- hypoxia_reads[1:200, ]
    rownames(counts)[1:2] <- c("NOT_A_GENE_1", "not_a_gene_2")
    quiet <- function(x) suppressMessages(x)
    dropped <- quiet(convert_id(rownames(counts), data = counts,
                                org_dataset = "nnaja_gene_ensembl",
                                keep_unmatched = FALSE))
    kept <- quiet(convert_id(rownames(counts), data = counts,
                             org_dataset = "nnaja_gene_ensembl"))  # default
    expect_true(all(grepl("^ENSNNAG", rownames(dropped))))
    expect_in(c("NOT_A_GENE_1", "NOT_A_GENE_2"), rownames(kept))
    expect_true(all(rownames(dropped) %in% rownames(kept)))
    expect_equal(kept["NOT_A_GENE_1", ], counts[1, ], ignore_attr = TRUE)
    # all reads are kept: nothing is lost or counted twice
    expect_equal(colSums(kept), colSums(counts), ignore_attr = TRUE)
    expect_message(convert_id(rownames(counts), data = counts,
                              org_dataset = "nnaja_gene_ensembl"),
                   "kept with their own ID")
    expect_error(convert_id(rownames(counts), data = counts,
                            org_dataset = "nnaja_gene_ensembl",
                            keep_unmatched = NA), "TRUE or FALSE")
})

test_that("convert_id converts a matrix", {
    skip_if_offline()
    skip_on_cran()

    counts <- process_data(hypoxia_reads[1:200, ], min_cpm = 0)
    conv <- suppressMessages(
        convert_id(genes = rownames(counts), data = counts,
                   org_dataset = "nnaja_gene_ensembl", keep_unmatched = FALSE))
    expect_s3_class(conv, "data.frame")
    expect_true(all(grepl("^ENSNNAG", rownames(conv))))
    expect_equal(colnames(conv), colnames(counts))
})

test_that("convert_id keeps IDs with spaces before them", {
    skip_if_offline()
    skip_on_cran()

    genes <- rownames(hypoxia_reads)[1:10]
    plain <- suppressMessages(
        convert_id(genes = genes, org_dataset = "nnaja_gene_ensembl"))
    spaced <- suppressMessages(
        convert_id(genes = paste0(rep_len(c(" ", "  ", "\t", " \t "),
                                          length(genes)), genes),
                   org_dataset = "nnaja_gene_ensembl"))
    expect_equal(spaced, plain)
})

test_that("convert_id errors and invalid inputs", {
    skip_if_offline()
    skip_on_cran()

    data(hypoxia_reads)
    genes <- rownames(hypoxia_reads)[1:10]

    expect_null(suppressMessages(convert_id(genes = genes, org_dataset = NULL)))
    expect_null(
        suppressMessages(
            convert_id(genes = genes, org_dataset = "nnaja_gene_ensembl", id_type = "invalid")
        )
    )
})

test_that("convert_id checks that genes match the rows of data", {
    skip_if_offline()
    skip_on_cran()

    dat <- data.frame(a = 1:3, row.names = c("thrA", "lacZ", "araC"))
    expect_error(convert_id(c("thrA", "lacZ"), data = dat,
                            org_dataset = "STRING.511145.Escherichia"),
                 "one ID per row")
    expect_error(convert_id(c("lacZ", "thrA", "araC"), data = dat,
                            org_dataset = "STRING.511145.Escherichia"),
                 "row names or a column")
})

test_that("convert_id accepts a matrix with repeated row names", {
    skip_if_offline()
    skip_on_cran()

    # e.g. one row per transcript: the rows of one gene are combined
    genes <- rownames(hypoxia_reads)[1:5]
    m <- as.matrix(hypoxia_reads[c(1:5, 1), ])
    rownames(m) <- c(genes, genes[1])
    conv <- suppressMessages(convert_id(rownames(m), data = m,
                                        org_dataset = "hsapiens_gene_ensembl"))
    expect_equal(nrow(conv), 5)
    first <- suppressMessages(convert_id(genes[1],
                                         org_dataset = "hsapiens_gene_ensembl"))
    expect_equal(unlist(conv[first$ens, ], use.names = FALSE),
                 2 * unlist(hypoxia_reads[1, ], use.names = FALSE))
})

test_that("convert_id keeps the sample names of data", {
    skip_if_offline()
    skip_on_cran()

    counts <- hypoxia_reads[1:5, 1:2]
    colnames(counts) <- c("1h_rep1", "ctrl 2")
    conv <- suppressMessages(convert_id(rownames(counts), data = counts,
                                        org_dataset = "hsapiens_gene_ensembl"))
    expect_equal(colnames(conv), c("1h_rep1", "ctrl 2"))
    conv_m <- suppressMessages(convert_id(
        rownames(counts), data = as.matrix(counts),
        org_dataset = "hsapiens_gene_ensembl"))
    expect_equal(colnames(conv_m), c("1h_rep1", "ctrl 2"))
})

test_that("convert_id keeps input order and reports other ID types", {
    skip_if_offline()
    skip_on_cran()

    ids <- c("thrA", "lacZ", "b0002", "araC")
    expect_message(conv <- convert_id(ids, org_dataset = "STRING.511145.Escherichia"),
                   "different ID type")
    expect_equal(conv$id, c("THRA", "LACZ", "ARAC"))
})

test_that("convert_id entrez works for STRING species", {
    skip_if_offline()
    skip_on_cran()

    conv <- suppressMessages(
        convert_id(c("thrA", "lacZ"), org_dataset = "STRING.511145.Escherichia",
                   id_type = "entrez"))
    expect_equal(names(conv), c("id", "entrezgene_id"))
    expect_equal(nrow(conv), 2)
})

test_that("convert_id with data keeps one row per Ensembl ID", {
    skip_if_offline()
    skip_on_cran()

    # "thrA" and "thrA " are different row names but the same gene
    ens <- suppressMessages(convert_id("thrA", org_dataset = "STRING.511145.Escherichia"))$ens
    dat <- data.frame(a = c(1, 1, 3), b = c(2, 9, 6),
                      row.names = c("thrA", "thrA ", "lacZ"))
    thrA <- function(res) unlist(res[ens, c("a", "b")], use.names = FALSE)

    # default (as in iDEP): the two "thrA" rows are summed
    expect_message(
        res <- convert_id(rownames(dat), data = dat,
                          org_dataset = "STRING.511145.Escherichia"),
        "combined into one row per gene"
    )
    expect_false(anyDuplicated(rownames(res)) > 0)
    expect_equal(nrow(res), 2)
    expect_equal(thrA(res), c(2, 11))
    lacZ <- setdiff(rownames(res), ens)
    expect_equal(unlist(res[lacZ, c("a", "b")], use.names = FALSE), c(3, 6))

    # the other ways to combine
    conv <- function(m) suppressMessages(
        convert_id(rownames(dat), data = dat,
                   org_dataset = "STRING.511145.Escherichia", multiple_map = m))
    expect_equal(thrA(conv("mean")), c(1, 5.5))
    expect_equal(thrA(conv("median")), c(1, 5.5))
    expect_equal(thrA(conv("max")), c(1, 9))
    expect_equal(thrA(conv("max_sd")), c(1, 9))  # second row varies most
    expect_error(conv("first"), "should be one of")
})

test_that("combine_rows ignores missing values and keeps the first row", {
    df <- data.frame(id = c("g1", "g2", "g1", "g1"), ens = c("E1", "E2", "E1", "E1"),
                     a = c(NA, 5, NA, NA), b = c(1, 2, NA, 4))
    res <- suppressMessages(pathdb:::combine_rows(df, key = "ens",
                                                  multiple_map = "sum"))
    expect_equal(res$ens, c("E1", "E2"))
    expect_equal(res$a, c(NA, 5))
    expect_equal(res$b, c(5, 2))
    expect_identical(pathdb:::combine_rows(df[2, ], "ens", "sum"), df[2, ])
})
