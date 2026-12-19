test_that("get_genes returns geneInfo table", {
    skip_if_offline()
    skip_on_cran()

    genes <- suppressMessages(get_genes(org_dataset = "nnaja_gene_ensembl"))
    expect_s3_class(genes, "data.frame")
    expect_in(c("ensembl_gene_id", "start_position",
                "percentage_gc_content", "gene_biotype",
                "description"), colnames(genes))
})

test_that("get_genes filtered by genes", {
    skip_if_offline()
    skip_on_cran()

    full_table <- suppressMessages(get_table(org_dataset = "nnaja_gene_ensembl",
                                             table = "geneInfo"))
    test_genes <- full_table$ensembl_gene_id[1:3]

    filtered_genes <- suppressMessages(
        get_genes(org_dataset = "nnaja_gene_ensembl", genes = test_genes)
    )
    expect_s3_class(filtered_genes, "data.frame")
    expect_in("ensembl_gene_id", colnames(filtered_genes))
    expect_true(nrow(filtered_genes) > 0)
})

test_that("get_genes works for STRING species (letter case)", {
    skip_if_offline()
    skip_on_cran()

    g <- suppressMessages(get_genes(org_dataset = "STRING.511145.Escherichia",
                                    genes = c("thrA", "lacZ")))
    expect_equal(nrow(g), 2)
    expect_false(anyNA(g$ensembl_gene_id))
    expect_equal(g$input_id, c("THRA", "LACZ"))
    expect_equal(g$symbol, c("thrA", "lacZ"))
})

test_that("get_genes returns empty data frame when nothing converts", {
    skip_if_offline()
    skip_on_cran()

    g <- suppressMessages(get_genes(org_dataset = "nnaja_gene_ensembl", genes = "NOT_A_GENE"))
    expect_s3_class(g, "data.frame")
    expect_equal(nrow(g), 0)
})
