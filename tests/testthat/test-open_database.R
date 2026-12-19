test_that("open_database returns SQLiteConnection", {
    skip_if_offline()
    skip_on_cran()

    conn <- suppressMessages(open_database())
    expect_s4_class(conn, "SQLiteConnection")
    DBI::dbDisconnect(conn)

    conn_sp <- suppressMessages(open_database("nnaja_gene_ensembl"))
    expect_s4_class(conn_sp, "SQLiteConnection")
    DBI::dbDisconnect(conn_sp)
})

test_that("open_database invalid species error", {
    skip_if_offline()
    skip_on_cran()

    expect_error(suppressWarnings(open_database(999999)), "not found")
})

test_that("connect_database opens a database read-only, by dataset name", {
    skip_if_offline()
    skip_on_cran()

    # the species list, without a deprecation warning
    expect_warning(expect_message(conn <- connect_database(),
                                  "Database ready"), NA)
    expect_s4_class(conn, "SQLiteConnection")
    expect_true("orgInfo" %in% DBI::dbListTables(conn))
    DBI::dbDisconnect(conn)

    # a species, by dataset name (letter case does not matter)
    expect_warning(conn <- suppressMessages(
        connect_database("NNAJA_gene_ensembl")), NA)
    expect_true("geneInfo" %in% DBI::dbListTables(conn))
    # read-only: the downloaded database cannot be changed
    expect_error(DBI::dbExecute(conn, "create table x (a integer);"),
                 "readonly")
    DBI::dbDisconnect(conn)

    expect_error(connect_database("not_a_dataset"), "not found")
})

test_that("connect_database still takes species IDs of pathdb 0.1.0", {
    skip_if_offline()
    skip_on_cran()

    pathdb_state$legacy_ids <- NULL
    expect_warning(conn <- suppressMessages(connect_database(species_id = 99)),
                   "nnaja_gene_ensembl")
    expect_true("geneInfo" %in% DBI::dbListTables(conn))
    DBI::dbDisconnect(conn)
})

test_that("open_database takes one dataset name", {
    skip_if_offline()
    skip_on_cran()   # the first check downloads the species list

    expect_error(open_database(org_dataset = c(1, 2)), "one dataset name")
})
