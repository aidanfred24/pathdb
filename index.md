# pathdb

**pathdb** is an R package designed to facilitate access to the South
Dakota State University (SDSU) bioinformatics database used in
[iDEP](https://bioinformatics.sdstate.edu/idep/) and
[ShinyGO](https://bioinformatics.sdstate.edu/go/), and to perform
essential data preparation tasks for gene expression analysis.

It allows users to seamlessly retrieve species-specific gene and pathway
information and process RNA-Seq data for downstream analysis using
standard Bioconductor workflows.

## Installation

``` r

# From CRAN
install.packages("pathdb")

# Development version from GitHub, with the vignettes
# install.packages("remotes")
remotes::install_github("aidanfred24/pathdb", build_vignettes = TRUE)
```

## Core Features

- **Centralized Database Access**: Fetch gene and pathway data for about
  15,800 species. Each species database is downloaded the first time it
  is used and kept for later use.
- **Species Identification**: Quickly determine if your organism of
  interest is supported using various search queries (common names,
  scientific names).
- **ID Standardization**: Convert gene identifiers into standard Ensembl
  formats to ensure compatibility with differential expression or
  pathway enrichment analysis tools.
- **Data Pre-processing**: Clean raw RNA-Seq read counts (missing
  values, low counts) for differential expression analysis.
- **Enrichment Analysis**: Identify differentially expressed genes and
  prepare pathway gene sets for enrichment analysis with standard
  Bioconductor tools (DESeq2, clusterProfiler).

## Quick Overview

Instead of walking through a complete data analysis pipeline (which you
can find in our [vignettes](#vignettes-and-documentation)), here is a
brief look at how `pathdb` can be used to access genomic information for
your species of interest:

``` r

library(pathdb)

# 1. Check if your species is supported and get its dataset name
search_species("Human")
dataset <- "hsapiens_gene_ensembl"   # Dataset for Human from Ensembl

# 2. Standardize gene IDs in your expression data
clean_data <- convert_id(
  genes = rownames(hypoxia_reads),
  data = hypoxia_reads,
  dataset = dataset
)

# 3. Process data for downstream analysis
processed_data <- process_data(
  data = clean_data,
  missing_value = "geneMedian",
  min_cpm = 0.5,
  n_min_samples = 2
)

# 4. Retrieve pathways for your genes of interest
pathways <- get_pathways(
  dataset = dataset,
  genes = rownames(processed_data),
  category = "GOBP"
)
```

## Vignettes and Documentation

For detailed, step-by-step tutorials on how to fully utilize pathdb,
please refer to the package vignettes:

- **Database Access and Preparation**:
  [`vignette("data-access", package = "pathdb")`](https://aidanfred24.github.io/pathdb/articles/data-access.md)
- **Pathway Enrichment Analysis**:
  [`vignette("path-enrichment", package = "pathdb")`](https://aidanfred24.github.io/pathdb/articles/path-enrichment.md)
- **Code written for pathdb 0.1.0**: species IDs (`species_id = 96`) and
  [`path_filter()`](https://aidanfred24.github.io/pathdb/reference/pathdb-deprecated.md)
  still work but are deprecated;
  [`connect_database()`](https://aidanfred24.github.io/pathdb/reference/connect_database.md)
  now takes a dataset name; see `?pathdb-deprecated` and `NEWS.md`.

## Requirements

- R \>= 4.1.0
- **Imports**: `DBI`, `dplyr`, `R.utils`, `RSQLite`, `stats`, `utils`,
  `tools`
- **For enrichment analysis** (Bioconductor): `DESeq2`,
  `clusterProfiler`
