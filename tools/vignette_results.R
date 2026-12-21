# Make the stored results shown in the vignettes (R/sysdata.rda) and the
# example data hypoxia_deseq, hypoxia_T2G and hypoxia_GOBP (data/).
#
# The vignettes do not download databases or run DESeq2 when they are built:
# the chunks that do are not evaluated, and their results, made here with
# the same code, are shown instead. The ORA and GSEA of path-enrichment.Rmd
# run when the vignette is built (if clusterProfiler is installed), from
# hypoxia_deseq and hypoxia_GOBP. Run this script again after changing the
# code of those chunks or of pathdb, or after a new database release:
#   Rscript tools/vignette_results.R
# Needs the databases of Human and Arabidopsis (downloaded if needed) and
# the Bioconductor packages DESeq2 and clusterProfiler.
# This folder is listed in .Rbuildignore, so it is not part of the package.
if (!file.exists("DESCRIPTION")) stop("Run this script from the package folder")
devtools::load_all(".", quiet = TRUE)
human <- "hsapiens_gene_ensembl"
arab  <- "athaliana_eg_gene"
quiet <- function(x) suppressMessages(x)
strip <- function(x) { rownames(x) <- NULL; x }

## data-access.Rmd ------------------------------------------------------------
srch_all      <- quiet(search_species(query = "Human", name_type = "all"))
srch_academic <- quiet(search_species(query = "Homo sapiens",
                                      name_type = "academic"))
srch_taxon    <- list(human     = quiet(search_species(query = 9606)),
                      zebrafish = quiet(search_species(query = "7955")))

human_tables <- list_tables(org_dataset = human)
human_genes  <- head(quiet(get_table(org_dataset = human, table = "geneInfo")))
id_index     <- head(get_table(org_dataset = human, table = "idIndex"))
src          <- head(get_table(org_dataset = human,
                               table = "source")[, c("Category", "Source",
                                                     "Version")])
hypoxia_genes <- head(quiet(get_genes(org_dataset = human,
                                      genes = rownames(hypoxia_reads))))
categories    <- path_categories(org_dataset = human)
hypoxia_paths <- head(quiet(get_pathways(org_dataset = human,
                                         genes = rownames(hypoxia_reads),
                                         category = c("GOBP"))))
path <- quiet(get_pathways(org_dataset = human,
                           genes = c("TP53", "BRCA1", "EGFR"),
                           category = "KEGG", keep_genes = TRUE))
keep_genes <- head(path[, c("gene", "description")])

conversion_vector <- head(quiet(convert_id(genes = rownames(hypoxia_reads),
                                           org_dataset = human)))
conv_entrez <- head(quiet(convert_id(genes = rownames(hypoxia_reads),
                                     org_dataset = human, id_type = "entrez")))
# whole table: the vignettes clean it with process_data() when they are built
conversion_data <- quiet(convert_id(genes = rownames(hypoxia_reads),
                                    data = hypoxia_reads, org_dataset = human,
                                    multiple_map = "sum",
                                    keep_unmatched = TRUE))

## path-enrichment.Rmd --------------------------------------------------------
counts <- process_data(data = conversion_data, missing_value = "geneMedian",
                       min_cpm = 0.5, n_min_samples = 2)
# example data: the vignette runs ORA and GSEA on them when it is built
hypoxia_deseq <- get_DEG(counts,
                         groups = c("MRS1220", "MRS1220", "vehicle", "vehicle"),
                         ref = "vehicle",
                         independent_filtering = TRUE)
hypoxia_GOBP <- quiet(T2G_prep(org_dataset = human, category = "GOBP",
                               genes = rownames(hypoxia_deseq)))
hypoxia_T2G  <- quiet(T2G_prep(org_dataset = human, category = "KEGG",
                               genes = rownames(hypoxia_deseq)))
rownames(hypoxia_GOBP) <- NULL
rownames(hypoxia_T2G)  <- NULL
for (x in c("hypoxia_deseq", "hypoxia_GOBP", "hypoxia_T2G"))
    save(list = x, file = file.path("data", paste0(x, ".rda")),
         compress = "xz")

ora_cols <- c("Description", "GeneRatio", "BgRatio", "FoldEnrichment",
              "p.adjust")
kegg_sets <- quiet(T2G_prep(org_dataset = arab, category = "KEGG"))
arab_sets <- head(kegg_sets)
arab_ora <- as.data.frame(clusterProfiler::enricher(
    gene = arabidopsis_genes, TERM2GENE = kegg_sets, pvalueCutoff = 0.1,
    minGSSize = 5, maxGSSize = 2000))
arab_ora_p01 <- strip(arab_ora[order(arab_ora$p.adjust), ora_cols])

## save -----------------------------------------------------------------------
objects <- c("srch_all", "srch_academic", "srch_taxon",
             "human_tables", "human_genes", "id_index", "src",
             "hypoxia_genes", "categories", "hypoxia_paths", "keep_genes",
             "conversion_vector", "conv_entrez", "conversion_data",
             "arab_sets", "arab_ora_p01")
save(list = objects, file = "R/sysdata.rda", compress = "xz")
message("Saved ", length(objects), " objects to R/sysdata.rda (",
        round(file.size("R/sysdata.rda") / 1024), " KB)")
