# Changelog

## pathdb 0.2.0

### Breaking changes and deprecations

- A species is now identified by its dataset name from
  [`search_species()`](https://aidanfred24.github.io/pathdb/reference/search_species.md),
  e.g. `org_dataset = "hsapiens_gene_ensembl"` for Human, instead of a
  species ID. Dataset names generally stay the same between database
  releases; species IDs do not.
- The argument `species_id` (e.g. `species_id = 96`) and numbers given
  as `org_dataset` still work but are deprecated. They are read as
  species IDs of pathdb 0.1.0 (release data113) and translated to the
  dataset name, with a warning that gives the name to use.
- [`path_filter()`](https://aidanfred24.github.io/pathdb/reference/pathdb-deprecated.md)
  is deprecated (see `?pathdb-deprecated`). Use
  `get_pathways(keep_genes = TRUE)` or
  [`T2G_prep()`](https://aidanfred24.github.io/pathdb/reference/T2G_prep.md)
  instead.
- [`search_species()`](https://aidanfred24.github.io/pathdb/reference/search_species.md)
  returns five columns: `org_dataset`, `name`, `taxon_id`,
  `academicName` and `group`. A number is searched as an NCBI taxonomy
  ID; `name_type = "id"` (species ID of pathdb 0.1.0) is deprecated. The
  column `id` (species ID) is returned only with release data113, so
  code written for 0.1.0 that reads `search_species(...)$id` runs after
  `options(pathdb.db_version = "data113")`; otherwise use
  `$org_dataset`.

### Database

- The default database release is data115 (15,841 species). The older
  release data113 is used with `options(pathdb.db_version = "data113")`.
  Each release has its own download folder.
- [`connect_database()`](https://aidanfred24.github.io/pathdb/reference/connect_database.md)
  takes the dataset name
  ([`connect_database()`](https://aidanfred24.github.io/pathdb/reference/connect_database.md)
  alone still opens the species list). It always opens the database
  read-only, so it cannot be changed by mistake, checks that the file is
  not empty or damaged, and gives the path and size of the file.
- New
  [`pathdb_cache()`](https://aidanfred24.github.io/pathdb/reference/pathdb_cache.md)
  lists the downloaded files and
  [`clear_cache()`](https://aidanfred24.github.io/pathdb/reference/pathdb_cache.md)
  deletes them.
- Downloads are saved under a temporary name until they are complete, so
  an interrupted download leaves no damaged file. The download time
  limit is at least 3000 seconds, or the user’s higher
  `options(timeout)`.
- The folder can be set with `options(pathdb.cache_dir)`.
- Local iDEP users share their iDEP databases with pathdb: when
  `IDEP_DATABASE` is set and iDEP has installed the release there,
  pathdb reads `IDEP_DATABASE/<release>/demo/orgInfo.db` and
  `IDEP_DATABASE/<release>/db`, and saves a missing species there, as
  iDEP does. pathdb 0.1.0 looked for the files directly in
  `IDEP_DATABASE`, so it never found iDEP’s files and saved its own
  downloads at the top of that folder.
- Long lists of gene IDs are queried through a temporary table instead
  of a long SQL statement.

### New features

- New
  [`get_DEG()`](https://aidanfred24.github.io/pathdb/reference/get_DEG.md)
  finds differentially expressed genes with DESeq2.
- [`convert_id()`](https://aidanfred24.github.io/pathdb/reference/convert_id.md)
  combines the rows of `data` that match the same gene with the new
  argument `multiple_map`, as in iDEP: `"sum"` (default), `"mean"`,
  `"median"`, `"max"` or `"max_sd"` (keep only the row with the highest
  variance, as in the development version after 0.1.0). It reports IDs
  of other ID types that were left out, keeps the input order, and
  accepts a matrix.
- [`convert_id()`](https://aidanfred24.github.io/pathdb/reference/convert_id.md)
  with `data` keeps the rows whose ID cannot be converted, with their
  own ID, as iDEP does (new argument `keep_unmatched = TRUE`), so that
  their reads count in the library sizes and normalization and the
  results match iDEP. `keep_unmatched = FALSE` removes them, as in
  pathdb 0.1.0.
- [`get_genes()`](https://aidanfred24.github.io/pathdb/reference/get_genes.md)
  adds the input ID as the column `input_id`.
- [`get_pathways()`](https://aidanfred24.github.io/pathdb/reference/get_pathways.md)
  has the new argument `keep_genes`, and uses `category` also when no
  genes are given.
- [`T2G_prep()`](https://aidanfred24.github.io/pathdb/reference/T2G_prep.md)
  has the new argument `term = "id"` for unique pathway IDs.
- [`path_categories()`](https://aidanfred24.github.io/pathdb/reference/path_categories.md)
  reads the small `categories` table when it exists.
- [`get_table()`](https://aidanfred24.github.io/pathdb/reference/get_table.md)
  checks the table name and describes all tables.
- New example data `arabidopsis_genes` and `hypoxia_GOBP`.
- The example data `hypoxia_deseq` and `hypoxia_T2G` are made again with
  release data115 and the workflow of the vignette
  ([`convert_id()`](https://aidanfred24.github.io/pathdb/reference/convert_id.md),
  [`process_data()`](https://aidanfred24.github.io/pathdb/reference/process_data.md),
  [`get_DEG()`](https://aidanfred24.github.io/pathdb/reference/get_DEG.md),
  [`T2G_prep()`](https://aidanfred24.github.io/pathdb/reference/T2G_prep.md)).
  Their names and columns are the same; `hypoxia_deseq` now has 13,108
  genes (13,818 before) and the same differentially expressed genes as
  iDEP (89 up, 58 down).

### Other changes

- [`process_data()`](https://aidanfred24.github.io/pathdb/reference/process_data.md)
  computes counts per million itself; edgeR is no longer needed. A
  message tells how many genes are kept and how many are removed for low
  counts.
- The vignettes cover the whole analysis, from read counts to enrichment
  (convert the IDs first, then clean the counts, as in iDEP), and the
  enrichment of a gene list. The ORA and GSEA run from `hypoxia_deseq`
  and `hypoxia_GOBP`, so they need no download.
- Spaces around gene IDs and pathway names in the databases are removed.
  In release data115 the first and last gene of each KEGG pathway are
  stored with a space (e.g. `" AT1G01090"`), so they were not found by
  [`get_pathways()`](https://aidanfred24.github.io/pathdb/reference/get_pathways.md)
  and
  [`T2G_prep()`](https://aidanfred24.github.io/pathdb/reference/T2G_prep.md)
  with `genes`, and counted as extra genes in the gene sets.
- Tests that download databases are skipped on CRAN.

## pathdb 0.1.0

CRAN release: 2026-06-03

- Initial CRAN submission.
