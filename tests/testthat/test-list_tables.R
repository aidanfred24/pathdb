test_that("list_tables() returns character vector", {
    skip_if_offline()
    skip_on_cran()
    expect_true("orgInfo" %in% list_tables())   # species list, as in 0.1.0
    expect_equal(class(list_tables(org_dataset = "nnaja_gene_ensembl")), "character")
})
