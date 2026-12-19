# Code written for pathdb 0.1.0 (species IDs of release data113,
# path_filter()) still works, with warnings.
# In data113, 96 is Human and 99 the Indian cobra; in data115 they are
# other species.

test_that("species IDs are translated to dataset names of data113", {
    skip_if_offline()
    skip_on_cran()

    pathdb_state$legacy_ids <- NULL
    expect_warning(ds <- resolve_dataset(species_id = 99),
                   "org_dataset = \"nnaja_gene_ensembl\"")
    expect_equal(ds, "nnaja_gene_ensembl")
    # warned once per ID and session
    expect_silent(resolve_dataset(99))
    expect_equal(resolve_dataset("nnaja_gene_ensembl"), "nnaja_gene_ensembl")
    expect_null(resolve_dataset(NULL))
    expect_error(resolve_dataset("nnaja_gene_ensembl", species_id = 99),
                 "not both")
    expect_error(suppressWarnings(resolve_dataset(123456789)), "not found")
})

test_that("species_id works in the functions of pathdb 0.1.0", {
    skip_if_offline()
    skip_on_cran()

    cobra <- "nnaja_gene_ensembl"
    quiet <- function(x) suppressMessages(suppressWarnings(x))
    expect_equal(quiet(list_tables(species_id = 99)), list_tables(cobra))
    expect_equal(quiet(path_categories(species_id = 99)),
                 path_categories(cobra))
    expect_equal(nrow(quiet(get_table(species_id = 99, table = "idIndex"))),
                 nrow(get_table(cobra, "idIndex")))
    genes <- quiet(get_genes(cobra))$ensembl_gene_id[1:5]
    expect_equal(quiet(get_genes(species_id = 99, genes = genes)),
                 quiet(get_genes(cobra, genes = genes)))
    expect_equal(quiet(convert_id(genes, species_id = 99)),
                 quiet(convert_id(genes, org_dataset = cobra)))
    # a number as positional org_dataset, as in convert_id(genes, NULL, 99)
    expect_equal(quiet(convert_id(genes, NULL, 99)),
                 quiet(convert_id(genes, org_dataset = cobra)))
    expect_equal(quiet(get_pathways(species_id = 99, category = "GOBP")),
                 quiet(get_pathways(cobra, category = "GOBP")))
    expect_equal(quiet(T2G_prep(species_id = 99, category = "GOBP")),
                 quiet(T2G_prep(cobra, category = "GOBP")))
})

test_that("deprecated path_filter still works, with a warning", {
    skip_if_offline()
    skip_on_cran()

    expect_warning(pf <- suppressMessages(
        path_filter(species_id = 99, category = "GOBP")), "deprecated")
    expect_equal(pf, pathway_map("nnaja_gene_ensembl", category = "GOBP"))
    expect_error(suppressWarnings(path_filter()), "Give a dataset name")
})
