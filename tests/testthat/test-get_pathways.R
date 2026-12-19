test_that("get_pathways returns data frame", {
    skip_if_offline()
    skip_on_cran()

    pws <- suppressMessages(get_pathways(org_dataset = "nnaja_gene_ensembl", category = "GOBP"))
    expect_s3_class(pws, "data.frame")
    expect_in(c("id", "name", "description", "n",
                "memo", "golevel"), colnames(pws))
})

test_that("get_pathways filtered by genes", {
    skip_if_offline()
    skip_on_cran()

    path_map <- suppressMessages(pathway_map(org_dataset = "nnaja_gene_ensembl",
                                             category = "GOBP"))
    test_genes <- path_map$gene[1:2]

    pws_filtered <- suppressMessages(
        get_pathways(org_dataset = "nnaja_gene_ensembl", genes = test_genes, category = "GOBP")
    )
    expect_s3_class(pws_filtered, "data.frame")
    expect_in(c("pathwayID", "category", "name", "description", "n",
                "memo", "golevel"), colnames(pws_filtered))
})

test_that("get_pathways errors", {
    skip_if_offline()
    skip_on_cran()

    expect_error(
        get_pathways(org_dataset = "nnaja_gene_ensembl",
                     genes = "NON_EXISTENT_GENE_ID",
                     category = "GOBP")
    )
})

test_that("get_pathways without genes respects category", {
    skip_if_offline()
    skip_on_cran()

    gocc <- suppressMessages(get_pathways(org_dataset = "nnaja_gene_ensembl", category = "GOCC"))
    expect_true(all(gocc$category == "GOCC"))
    n_gocc <- DBI::dbGetQuery(
        conn <- open_database("nnaja_gene_ensembl"),
        "select count(distinct pathwayID) n from pathway where category = 'GOCC'"
    )$n
    DBI::dbDisconnect(conn)
    expect_equal(nrow(gocc), n_gocc)
    expect_type(gocc$n, "double")
})

test_that("get_pathways keep_genes shows the genes", {
    skip_if_offline()
    skip_on_cran()

    pw <- suppressMessages(
        get_pathways(org_dataset = "STRING.511145.Escherichia", genes = c("thrA", "lacZ"),
                     category = "GOBP", keep_genes = TRUE))
    expect_in("gene", names(pw))
    expect_setequal(unique(pw$gene), c("B0002", "B0344"))
})
