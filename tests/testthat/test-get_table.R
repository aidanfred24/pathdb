test_that("without a dataset, the species list is read (as in 0.1.0)", {
    skip_if_offline()
    skip_on_cran()

    expect_message(org <- get_table(), "orgInfo")
    expect_true("ensembl_dataset" %in% names(org))
    expect_equal(nrow(get_table(NULL, "orgInfo")), nrow(org))
})

test_that("geneInfo returned", {
    skip_if_offline()
    skip_on_cran()

    tab <- suppressMessages(get_table(org_dataset = "nnaja_gene_ensembl"))

    expect_equal(class(tab), "data.frame")
    expect_in(c("ensembl_gene_id", "band", "chromosome_name", "entrezgene_id"),
              colnames(tab))
})

test_that("Non-character error", {
    skip_if_offline()
    skip_on_cran()
    expect_error(get_table("nnaja_gene_ensembl", table = 1),
                 "character")
    expect_error(get_table("nnaja_gene_ensembl",
                           table = data.frame(table = "geneInfo")),
                 "character")
})

test_that("Table not found", {
    skip_if_offline()
    skip_on_cran()
    expect_error(get_table(table = "geneInfo"))
    expect_error(get_table(org_dataset = "nnaja_gene_ensembl",
                           table = "orgInfo"),
                 "Available tables")
})

test_that("the source table exists only for some species", {
    skip_if_offline()
    skip_on_cran()

    src <- get_table(org_dataset = "ecoli_eg_gene", table = "source")
    expect_s3_class(src, "data.frame")
    expect_in(c("Category", "Source", "Version", "Citation"), names(src))
    expect_false("source" %in% list_tables("nnaja_gene_ensembl"))
})
