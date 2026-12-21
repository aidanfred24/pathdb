test_that("Incorrect name type", {
    skip_if_offline()
    skip_on_cran()

    expect_error(search_species("Human", name_type = "alll"))
    expect_error(search_species("Human", name_type = 1))
    expect_error(
        search_species("Human",
                       name_type = data.frame(name_type = c("all", "id")))
    )
})

test_that("Correct result format", {
    skip_if_offline()
    skip_on_cran()

    expect_equal(class(search_species("Human", name_type = "all")),
                 "data.frame")
    expect_equal(class(search_species("Cobra", name_type = "all")),
                 "data.frame")
    expect_equal(class(suppressWarnings(search_species(99, name_type = "id"))),
                 "data.frame")
    expect_equal(class(search_species("Cobra", name_type = "primary")),
                 "data.frame")
    expect_equal(class(search_species("homo", name_type = "academic")),
                 "data.frame")
})

test_that("No species found", {
    skip_if_offline()
    skip_on_cran()

    expect_null(
        suppressMessages(search_species("Alien Species", name_type = "all"))
    )
})

test_that("search_species gives the species ID of 0.1.0 only with data113", {
    skip_if_offline()
    skip_on_cran()

    old <- options(pathdb.db_version = "data113")
    on.exit(options(old))
    hit <- suppressMessages(search_species("Human"))
    expect_equal(hit$id[hit$org_dataset == "hsapiens_gene_ensembl"][1], 96)

    options(pathdb.db_version = "data115")
    hit <- suppressMessages(search_species("Human"))
    expect_false("id" %in% names(hit))
    expect_equal(names(hit),
                 c("org_dataset", "name", "taxon_id", "academicName", "group"))
})

test_that("search_species handles special characters", {
    skip_if_offline()
    skip_on_cran()

    expect_null(suppressMessages(search_species("(xyz", name_type = "all")))
})

test_that("search_species name_type id uses species IDs of pathdb 0.1.0", {
    skip_if_offline()
    skip_on_cran()

    pathdb_state$legacy_ids <- NULL
    id_search <- function(id) {
        suppressMessages(suppressWarnings(search_species(id, name_type = "id")))
    }
    # IDs of release data113, also when data115 is used
    expect_warning(suppressMessages(search_species(96, name_type = "id")),
                   "org_dataset = \"hsapiens_gene_ensembl\"")
    expect_equal(id_search(96)$org_dataset, "hsapiens_gene_ensembl")
    expect_equal(id_search(-9606)$org_dataset, "STRING.9606.Homo")
    expect_equal(id_search(-511145)$org_dataset, "STRING.511145.Escherichia")
    expect_null(id_search(123456789))
    expect_null(suppressMessages(search_species(-1)))
})

test_that("search_species finds STRING-db species by scientific name", {
    skip_if_offline()
    skip_on_cran()

    # STRING-db scientific name (column name) of E. coli K12
    r <- search_species("Escherichia coli str. K-12", name_type = "academic")
    expect_true("STRING.511145.Escherichia" %in% r$org_dataset)
    r <- search_species("Homo sapiens", name_type = "academic")
    expect_true(all(c("hsapiens_gene_ensembl", "STRING.9606.Homo") %in%
                    r$org_dataset))
})

test_that("search_species finds species by name in any case and by taxon_id", {
    skip_if_offline()
    skip_on_cran()

    first <- function(q) suppressMessages(search_species(q))$org_dataset[1]
    cases <- list(
        hsapiens_gene_ensembl  = list("human", "Human", "HUMAN", "homo",
                                      "Homo", "homo sapiens", 9606, "9606"),
        mmusculus_gene_ensembl = list("mouse", "Mouse", "mus musculus", 10090),
        drerio_gene_ensembl    = list("zebrafish", "danio", "Danio rerio",
                                      7955),
        athaliana_eg_gene      = list("arabidopsis", "Arabidopsis thaliana",
                                      3702),
        nnaja_gene_ensembl     = list("indian cobra", "Naja", 35670))
    for (ds in names(cases)) {
        for (q in cases[[ds]]) expect_equal(first(q), ds, label = format(q))
    }

    # all datasets of a taxonomy ID, and only those
    r <- suppressMessages(search_species(9606))
    expect_true(all(r$taxon_id == 9606))
    expect_true(all(c("hsapiens_gene_ensembl", "STRING.9606.Homo") %in%
                    r$org_dataset))

    # text inside a word is not matched ("homo" in "Trichomonas")
    r <- suppressMessages(search_species("homo"))
    expect_false(any(grepl("Trichomonas", r$academicName)))

    # dataset names are searched too
    expect_true("hsapiens_gene_ensembl" %in%
                suppressMessages(search_species("hsapiens"))$org_dataset)

    # the next step is suggested
    expect_message(search_species("Human"), "Pick a row")
})
