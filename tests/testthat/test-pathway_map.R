test_that("pathway_map returns mapping table", {
    skip_if_offline()
    skip_on_cran()

    pf <- suppressMessages(pathway_map(org_dataset = "nnaja_gene_ensembl", category = "GOBP"))
    expect_s3_class(pf, "data.frame")
    expect_in(c("gene", "pathwayID", "category"), colnames(pf))
})

test_that("pathway_map missing species error", {
    skip_if_offline()
    skip_on_cran()

    expect_error(pathway_map(org_dataset = NULL))
})

test_that("pathway_map unmapped genes error", {
    skip_if_offline()
    skip_on_cran()

    expect_error(
        suppressMessages(
            pathway_map(org_dataset = "nnaja_gene_ensembl",
                        genes = "UNMAPPED_GENE",
                        category = "GOBP")
        )
    )
})

test_that("unknown category gives a warning", {
    skip_if_offline()
    skip_on_cran()

    expect_warning(pathway_map(org_dataset = "nnaja_gene_ensembl", category = "NOT_A_CATEGORY"),
                   "not found")
})

test_that("gene IDs stored with spaces are found and cleaned", {
    # In data115 the first and last gene of each KEGG pathway are stored
    # with a space, e.g. " AT1G01090"
    conn <- DBI::dbConnect(RSQLite::SQLite(), ":memory:")
    on.exit(DBI::dbDisconnect(conn))
    DBI::dbWriteTable(conn, "pathway", data.frame(
        gene = c(" G1", "G2", "G3 ", "G1"),
        pathwayID = c(1, 1, 1, 2),
        category = "KEGG"))

    all_pairs <- pathdb:::pathway_pairs(conn, category = "KEGG")
    expect_setequal(all_pairs$gene, c("G1", "G2", "G3"))
    expect_equal(nrow(all_pairs), 4)

    some <- pathdb:::pathway_pairs(conn, category = "KEGG",
                                   ens_ids = c("G1", "G3"))
    expect_equal(sort(some$gene), c("G1", "G1", "G3"))
    expect_setequal(some$pathwayID, c(1, 2))

    info <- data.frame(id = 1:2, description = c("Path A ", "Path B"),
                       memo = c(" url", "url"))
    expect_equal(pathdb:::trim_column(info, c("description", "memo"))$description,
                 c("Path A", "Path B"))
    # rows that become identical are kept once
    expect_equal(nrow(pathdb:::trim_column(
        data.frame(gene = c("G1", " G1"), id = 1), "gene")), 1)
})
