test_that("path_categories returns data frame", {
    skip_if_offline()
    skip_on_cran()
    
    cats <- suppressMessages(
        path_categories(org_dataset = "nnaja_gene_ensembl"))
    expect_s3_class(cats, "data.frame")
    expect_in("category", colnames(cats))
})

test_that("path_categories missing species error", {
    skip_if_offline()
    skip_on_cran()
    
    expect_error(path_categories(org_dataset = NULL))
})

test_that("path_categories matches categories in the pathway table", {
    skip_if_offline()
    skip_on_cran()

    cats <- path_categories(org_dataset = "ecoli_eg_gene")
    conn <- open_database("ecoli_eg_gene")
    scanned <- DBI::dbGetQuery(conn, "select distinct category from pathway")
    DBI::dbDisconnect(conn)
    expect_setequal(cats$category, scanned$category)
})
