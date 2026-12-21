test_that("process_data returns processed matrix", {
    data(hypoxia_reads)
    sub_reads <- hypoxia_reads[1:100, ]
    
    proc <- process_data(data = sub_reads,
                         missing_value = "geneMedian",
                         min_cpm = 0.5,
                         n_min_samples = 1)
                         
    expect_true(is.matrix(proc))
    expect_true(nrow(proc) <= 100)
})

test_that("process_data groupMedian imputation", {
    data(hypoxia_reads)
    sub_reads <- hypoxia_reads[1:100, ]
    sub_reads[1, 1] <- NA
    
    proc <- process_data(data = sub_reads,
                         missing_value = "groupMedian",
                         min_cpm = 0.5,
                         n_min_samples = 1)
                         
    expect_true(is.matrix(proc))
    expect_false(any(is.na(proc)))
})

test_that("process_data invalid data stop error", {
    bad_df <- data.frame(
        gene1 = c("A", "B"),
        gene2 = c("C", "D"),
        val = c(1, 2)
    )
    expect_error(process_data(data = bad_df))
})

test_that("process_data checks missing_value", {
    expect_error(process_data(hypoxia_reads[1:100, ],
                              missing_value = "geneMedain"),
                 "should be one of")
})

test_that("process_data warns when no gene is left", {
    expect_warning(proc <- process_data(hypoxia_reads[1:100, ],
                                        min_cpm = 1e7),
                   "No gene")
    expect_equal(nrow(proc), 0)
    expect_equal(colnames(proc), colnames(hypoxia_reads))
})

test_that("detect_groups removes the replicate number", {
    expect_equal(detect_groups(colnames(hypoxia_reads)),
                 rep(c("MRS1220_hypoxia", "vehicle_hypoxia"), each = 2))
    expect_equal(detect_groups(c("ctrl1", "ctrl_Rep2", "trt_REP1")),
                 c("ctrl", "ctrl", "trt"))
})

test_that("process_data CPM filter equals edgeR", {
    skip_if_not_installed("edgeR")

    reads <- hypoxia_reads[1:500, ]
    ours <- process_data(reads, min_cpm = 0.5, n_min_samples = 2)
    cpm_edger <- edgeR::cpm(edgeR::DGEList(counts = round(as.matrix(reads))))
    kept <- rownames(reads)[rowSums(cpm_edger >= 0.5) >= 2]
    expect_setequal(rownames(ours), kept)
})

test_that("process_data tells how many genes are kept and removed", {
    reads <- hypoxia_reads[1:500, ]
    kept <- nrow(suppressMessages(process_data(reads, min_cpm = 0.5,
                                               n_min_samples = 2)))
    expect_message(process_data(reads, min_cpm = 0.5, n_min_samples = 2),
                   paste0("^", kept, " of 500 genes kept .* ", 500 - kept,
                          " genes removed for low counts"))
    expect_equal(format_count(13038), "13,038")
})
