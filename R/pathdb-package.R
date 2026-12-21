#' @description
#' pathdb gives R access to the bioinformatics database of the iDEP and
#' ShinyGO web applications: gene annotations, gene ID conversion, and
#' pathway gene sets. The database of a species is downloaded the first
#' time it is used.
#'
#' The species come from Ensembl, the National Center for Biotechnology
#' Information (NCBI), the STRING database of protein-protein interactions
#' (STRING-db) and other sources. The pathways come from the Kyoto
#' Encyclopedia of Genes and Genomes (KEGG), Gene Ontology, Reactome and
#' many other databases.
#'
#' @section Steps:
#' 1. **Find the species**: [search_species()] gives its dataset name, e.g.
#'    `"hsapiens_gene_ensembl"` for Human. The other functions use this
#'    name.
#' 2. **Download the database** (optional): every function below downloads
#'    the database of the species the first time it needs it;
#'    [connect_database()] opens it read-only for your own SQL queries, or
#'    downloads it in advance.
#' 3. **Manage downloaded files**: [pathdb_cache()] lists them and
#'    [clear_cache()] deletes them.
#' 4. **Tables**: [list_tables()] lists the tables of a species and
#'    [get_table()] reads one, e.g. the table `source` with the origin and
#'    version of the pathway data.
#' 5. **Genes**: [get_genes()] gives the symbol, type, location and
#'    description of genes.
#' 6. **Pathways**: [path_categories()] lists the pathway categories (KEGG,
#'    GO, Reactome...) and [get_pathways()] gives the pathways and their
#'    genes.
#' 7. **Make gene sets**: [T2G_prep()] makes gene sets for
#'    clusterProfiler, for the enrichment analysis.
#' 8. **Convert gene IDs**: [convert_id()] converts gene IDs, e.g. the row
#'    names of read counts such as `hypoxia_reads`, to Ensembl IDs.
#' 9. **Clean the read counts**: [process_data()] prepares the converted
#'    RNA-seq read counts (as in iDEP: convert the IDs first, then clean).
#' 10. **Find differentially expressed genes**: [get_DEG()] compares two
#'    groups of samples with DESeq2; its example is the whole analysis of
#'    `hypoxia_reads`.
#'
#' @section Example data:
#' * [hypoxia_reads]: raw RNA-seq read counts of Human cells (4 samples).
#'   The example of [get_DEG()] uses it for a complete enrichment analysis.
#' * [arabidopsis_genes]: a list of 20 *Arabidopsis thaliana* genes, used
#'   in `vignette("path-enrichment", package = "pathdb")`.
#' * [hypoxia_deseq], [hypoxia_GOBP] and [hypoxia_T2G]: the differentially
#'   expressed genes of `hypoxia_reads` ([get_DEG()]) and their GO
#'   Biological Process and KEGG gene sets ([T2G_prep()]). With them the
#'   enrichment analysis runs without downloading a database.
#'
#' Your own data should have the same layout.
#'
#' @section Database release:
#' pathdb uses release data115 by default. It has 15,841 species: 925 from
#' Ensembl, 2,342 from NCBI, 12,535 from STRING-db and 39 from other
#' sources. For the older release data113,
#' run `options(pathdb.db_version = "data113")` at the start of the R
#' session. Dataset names generally stay the same between releases, but a
#' few species are added or removed; check with [search_species()] after
#' changing the release. Details: "Database release" in
#' [connect_database()].
#'
#' @section Code written for pathdb 0.1.0:
#' Species IDs (the argument `species_id`) and the function `path_filter()`
#' still work but are deprecated; see [pathdb-deprecated].
#' `connect_database()` is kept and now takes a dataset name.
#'
#' @section Learn more:
#' * `vignette("data-access", package = "pathdb")`: species, genes, IDs and
#'   pathways.
#' * `vignette("path-enrichment", package = "pathdb")`: enrichment
#'   analysis.
#'
#' @references
#' Ge SX, Son EW, Yao R (2018). iDEP: an integrated web application for
#' differential expression and pathway analysis of RNA-Seq data. BMC
#' Bioinformatics 19:534. \doi{10.1186/s12859-018-2486-6}
#'
#' Ge SX, Jung D, Yao R (2020). ShinyGO: a graphical gene-set enrichment
#' tool for animals and plants. Bioinformatics 36(8):2628-2629.
#' \doi{10.1093/bioinformatics/btz931}
"_PACKAGE"

NULL
