test_that("T2G_prep returns data frame", {
    skip_if_offline()
    skip_on_cran()

    t2g <- suppressMessages(T2G_prep(org_dataset = "nnaja_gene_ensembl", category = "GOBP"))
    expect_s3_class(t2g, "data.frame")
    expect_in(c("description", "gene"), colnames(t2g))
})

test_that("T2G_prep filters by genes", {
    skip_if_offline()
    skip_on_cran()

    path_map <- suppressMessages(pathway_map(org_dataset = "nnaja_gene_ensembl",
                                             category = "GOBP"))
    test_genes <- path_map$gene[1:2]

    t2g_filtered <- suppressMessages(
        T2G_prep(org_dataset = "nnaja_gene_ensembl", category = "GOBP", genes = test_genes)
    )
    expect_s3_class(t2g_filtered, "data.frame")
    expect_in(c("description", "gene"), colnames(t2g_filtered))
    expect_true(all(t2g_filtered$gene %in% test_genes))
})

test_that("T2G_prep term = 'id' gives unique pathway IDs", {
    skip_if_offline()
    skip_on_cran()

    t2g <- suppressMessages(T2G_prep(org_dataset = "nnaja_gene_ensembl", category = "GOCC",
                                     term = "id"))
    expect_equal(names(t2g), c("pathwayID", "gene", "description"))
    expect_equal(nrow(unique(t2g[, c(1, 3)])),
                 length(unique(t2g$pathwayID)))
})
