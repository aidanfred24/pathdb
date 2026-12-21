# Database Access and Preparation

## Introduction

pathdb gives R access to the bioinformatics database of
[iDEP](https://bioinformatics.sdstate.edu/idep/) and
[ShinyGO](https://bioinformatics.sdstate.edu/go/): gene annotations,
gene ID conversion, and pathway gene sets. Species come from Ensembl,
NCBI, STRING-db and other sources; pathways from KEGG, Gene Ontology,
Reactome and others. The database of a species is downloaded the first
time it is used.

Install and load pathdb:

``` r

install.packages("pathdb")
# or the development version:
# remotes::install_github("aidanfred24/pathdb")
```

``` r

library(pathdb)
```

This vignette shows how to find a species, explore its data, and prepare
read counts for analysis. The example data `hypoxia_reads` are RNA-seq
read counts of Human glioblastoma stem-like cells (U87MG) under hypoxia,
treated with MRS1220 or a vehicle.

``` r

head(hypoxia_reads)
#>         MRS1220_hypoxia_rep1 MRS1220_hypoxia_rep2 vehicle_hypoxia_rep1
#> A1BG                       9                   11                    4
#> A1CF                       6                    1                    4
#> A2M                        0                    0                    1
#> A2ML1                      1                    1                    0
#> A2MP1                      0                    2                    0
#> A3GALT2                    0                    0                    0
#>         vehicle_hypoxia_rep2
#> A1BG                       6
#> A1CF                       2
#> A2M                        0
#> A2ML1                      1
#> A2MP1                      0
#> A3GALT2                    1
```

The results shown were made with the default database release, data115
(15,841 species: 925 from Ensembl, 12,535 from STRING-db, 2,342 from
NCBI, and 39 custom species). For release data113, run
`options(pathdb.db_version = "data113")` before any other pathdb
function. Each function’s help page,
e.g. [`?convert_id`](https://aidanfred24.github.io/pathdb/reference/convert_id.md),
lists all its arguments.

### Example Data

- `hypoxia_reads`: raw read counts, MRS1220 vs. vehicle, two samples
  each (GEO
  [GSE100146](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE100146)).
- `arabidopsis_genes`: 20 *Arabidopsis thaliana* genes (TAIR IDs) of
  flavonoid biosynthesis.
- `hypoxia_deseq`: DESeq2 results for `hypoxia_reads`, from
  [`get_DEG()`](https://aidanfred24.github.io/pathdb/reference/get_DEG.md).
- `hypoxia_GOBP`: GO Biological Process gene sets for `hypoxia_deseq`,
  from
  [`T2G_prep()`](https://aidanfred24.github.io/pathdb/reference/T2G_prep.md).

Each data set’s help page,
e.g. [`?hypoxia_reads`](https://aidanfred24.github.io/pathdb/reference/hypoxia_reads.md),
describes it in detail.

## Finding a Species

Other pathdb functions identify a species by its dataset name.
[`search_species()`](https://aidanfred24.github.io/pathdb/reference/search_species.md)
finds it:

``` r

search_species("Human")
```

    #>               org_dataset
    #> 1   hsapiens_gene_ensembl
    #> 2        phumanus_eg_gene
    #> 3 STRING.121224.Pediculus
    #> 4   NCBI.121224.Pediculus
    #> 5          NCBI.9606.Homo
    #>                                                             name taxon_id
    #> 1                                         Human genes GRCh38.p14     9606
    #> 2 Pediculus humanus corporis Human body louse, USDA genes PhumU2   121224
    #> 3                                     Pediculus humanus corporis   121224
    #> 4                               human body louse, JCVI_LOUSE_1.0   121224
    #> 5                                              human, GRCh38.p14     9606
    #>                 academicName          group
    #> 1               homo sapiens        ENSEMBL
    #> 2          pediculus humanus EnsemblMetazoa
    #> 3 Pediculus humanus corporis    STRINGv12.0
    #> 4 Pediculus humanus corporis   NCBI.6.15.26
    #> 5               Homo sapiens   NCBI.6.15.26

The result has one row per species found (`NULL` if nothing matches):

- `org_dataset`: the name to give to the other pathdb functions
- `name`: species name and genome version
- `taxon_id`: NCBI taxonomy ID
- `academicName`: scientific name
- `group`: where the data come from (Ensembl, NCBI, STRING-db, …)

A species can come from several sources, and other species whose names
contain the search word are also found, e.g. “Human” also finds the
human body louse. Exact matches come first; `name` and `group` help pick
the right row. Here, Human from Ensembl has the **dataset name
`"hsapiens_gene_ensembl"`**.

The search is not case-sensitive and matches the start of a word,
e.g. `"Homo"` finds Homo sapiens. By default (`name_type = "all"`) it
searches the common name, scientific name, dataset name and, for a
number, the NCBI taxonomy ID. `name_type = "primary"` searches only the
common name, and `name_type = "academic"` only the scientific name.

``` r

search_species("Homo sapiens", name_type = "academic")   # scientific name
search_species(9606)                                     # taxonomy ID: Human
search_species("7955")                                   # Zebrafish
```

    #>             org_dataset                   name taxon_id academicName
    #> 1 hsapiens_gene_ensembl Human genes GRCh38.p14     9606 homo sapiens
    #> 2      STRING.9606.Homo    Homo sapiens, Human     9606 Homo sapiens
    #> 3        NCBI.9606.Homo      human, GRCh38.p14     9606 Homo sapiens
    #>          group
    #> 1      ENSEMBL
    #> 2  STRINGv12.0
    #> 3 NCBI.6.15.26
    #>             org_dataset                   name taxon_id academicName
    #> 1 hsapiens_gene_ensembl Human genes GRCh38.p14     9606 homo sapiens
    #> 2      STRING.9606.Homo    Homo sapiens, Human     9606 Homo sapiens
    #> 3        NCBI.9606.Homo      human, GRCh38.p14     9606 Homo sapiens
    #>          group
    #> 1      ENSEMBL
    #> 2  STRINGv12.0
    #> 3 NCBI.6.15.26
    #>           org_dataset                   name taxon_id academicName        group
    #> 1 drerio_gene_ensembl Zebrafish genes GRCz11     7955  danio rerio      ENSEMBL
    #> 2   STRING.7955.Danio Danio rerio, Zebrafish     7955  Danio rerio  STRINGv12.0
    #> 3     NCBI.7955.Danio    zebrafish, GRCz12tu     7955  Danio rerio NCBI.6.15.26

We save the dataset name for the rest of this vignette. Dataset names
mostly stay the same between database releases.

``` r

org_dataset <- "hsapiens_gene_ensembl"
```

## Exploring a Species Database

The first function that uses a dataset name downloads the database of
the species. This is needed only once, but can take a while for a large
species such as Human; see “Database Files” below.

### Data Tables

[`list_tables()`](https://aidanfred24.github.io/pathdb/reference/list_tables.md)
lists the tables of a species database:

``` r

list_tables(org_dataset = org_dataset)
```

    #> [1] "categories"  "geneInfo"    "idIndex"     "mapping"     "pathway"    
    #> [6] "pathwayInfo" "source"

| Table | Content |
|:---|:---|
| `geneInfo` | One row per gene; see [`get_genes()`](https://aidanfred24.github.io/pathdb/reference/get_genes.md). |
| `mapping` | Gene IDs of all types and their Ensembl IDs; see [`convert_id()`](https://aidanfred24.github.io/pathdb/reference/convert_id.md). |
| `idIndex` | Names of the ID types. |
| `pathway` | Genes of each pathway (very large); see [`get_pathways()`](https://aidanfred24.github.io/pathdb/reference/get_pathways.md). |
| `pathwayInfo` | One row per pathway. |
| `categories` | Pathway categories and their sizes. |
| `source` | Origin and version of each pathway category (some species only). |

[`get_table()`](https://aidanfred24.github.io/pathdb/reference/get_table.md)
reads a table; the default is `geneInfo`. Without a dataset name,
[`get_table()`](https://aidanfred24.github.io/pathdb/reference/get_table.md)
and
[`list_tables()`](https://aidanfred24.github.io/pathdb/reference/list_tables.md)
use the species list (table `orgInfo`).

``` r

gene_info <- get_table(org_dataset = org_dataset, table = "geneInfo")
head(gene_info[, c("ensembl_gene_id", "symbol", "chromosome_name",
                 "start_position", "gene_biotype")])
```

    #>   ensembl_gene_id symbol  chromosome_name start_position   gene_biotype
    #> 1 ENSG00000121410   A1BG               19       58345178 protein_coding
    #> 2 ENSG00000156006   NAT2                8       18391252 protein_coding
    #> 3 ENSG00000196839    ADA               20       44584896 protein_coding
    #> 4 ENSG00000170558   CDH2               18       27932879 protein_coding
    #> 5 ENSG00000117020   AKT3                1      243488233 protein_coding
    #> 6 ENSG00000275199   AKT3 HSCHR1_3_CTG32_1         500341 protein_coding

The small tables are read the same way, e.g. `idIndex` (the ID types
that can be converted) and `source` (source and version of each pathway
collection; not all species have it).

``` r

head(get_table(org_dataset = org_dataset, table = "idIndex"))

src <- get_table(org_dataset = org_dataset, table = "source")
head(src[, c("Category", "Source", "Version")])
```

    #>   id                        idType
    #> 1  1               ensembl_gene_id
    #> 2  2         ensembl_transcript_id
    #> 3  3 ensembl_transcript_id_version
    #> 4  4            ensembl_peptide_id
    #> 5  5    ensembl_peptide_id_version
    #> 6  6                          ccds
    #>                                         Category  Source       Version
    #> 1 Co-expression.Allen.Brain.Atlas.10x.scRNA.2021 Enrichr October, 2024
    #> 2           Co-expression.Allen.Brain.Atlas.down Enrichr October, 2024
    #> 3             Co-expression.Allen.Brain.Atlas.up Enrichr October, 2024
    #> 4                Co-expression.ARCHS4.Cell-lines Enrichr October, 2024
    #> 5                     Co.Expression.Azimuth.2023 Enrichr October, 2024
    #> 6                  Co.Expression.CellMarker.2024 Enrichr October, 2024

The tables `mapping` and `pathway` can have many millions of rows.
Instead of reading them whole, use
[`convert_id()`](https://aidanfred24.github.io/pathdb/reference/convert_id.md)
and
[`get_pathways()`](https://aidanfred24.github.io/pathdb/reference/get_pathways.md),
which read only the rows you need.

### Genes and Pathways

[`get_genes()`](https://aidanfred24.github.io/pathdb/reference/get_genes.md)
gives one row per gene: Ensembl ID, symbol, Entrez ID, description,
type, location, and gene structure. Genes can be given as any ID type;
the column `input_id` shows the ID that was given. Without `genes`, all
genes of the species are returned.

``` r

gene_info <- get_genes(org_dataset = org_dataset, genes = rownames(hypoxia_reads))
head(gene_info[, 1:5])
```

    #>   input_id ensembl_gene_id   band chromosome_name start_position
    #> 1     A1BG ENSG00000121410 q13.43              19       58345178
    #> 2     A1CF ENSG00000148584 q11.23              10       50799409
    #> 3      A2M ENSG00000175899 p13.31              12        9067664
    #> 4    A2ML1 ENSG00000166535 p13.31              12        8822621
    #> 5    A2MP1 ENSG00000256069 p13.31              12        9229376
    #> 6  A3GALT2 ENSG00000184389  p35.1               1       33306766

[`path_categories()`](https://aidanfred24.github.io/pathdb/reference/path_categories.md)
lists the pathway categories of a species (e.g. KEGG, GOBP, GOCC). The
category names are used for the `category` argument of
[`get_pathways()`](https://aidanfred24.github.io/pathdb/reference/get_pathways.md)
and
[`T2G_prep()`](https://aidanfred24.github.io/pathdb/reference/T2G_prep.md).

``` r

categories <- path_categories(org_dataset = org_dataset)
head(categories, n = 10)
nrow(categories)
```

    #>                                          category
    #> 1                                 Celltype.MSigDB
    #> 2                 Co-expression.ARCHS4.Cell-lines
    #> 3  Co-expression.Allen.Brain.Atlas.10x.scRNA.2021
    #> 4            Co-expression.Allen.Brain.Atlas.down
    #> 5              Co-expression.Allen.Brain.Atlas.up
    #> 6              Co-expression.GTEx.Tissues.V8.2023
    #> 7                       Co-expression.MAGNET.2023
    #> 8                 Co-expression.Rummagene.kinases
    #> 9              Co-expression.Rummagene.signatures
    #> 10  Co-expression.Rummagene.transcription.factors
    #> [1] 140

[`get_pathways()`](https://aidanfred24.github.io/pathdb/reference/get_pathways.md)
gives the pathways of the given categories that contain our genes (all
pathways without `genes`): one row per pathway, with its ID, category,
name, description, number of genes (`n`), web link (`memo`) and GO level
(`golevel`). Reading only the categories you need is much faster.

``` r

path_info <- get_pathways(org_dataset = org_dataset,
                          genes = rownames(hypoxia_reads),
                          category = "GOBP")
head(path_info[, c("category", "description", "n")])
```

    #>   category                                    description   n
    #> 1     GOBP          GO:0000012 Single strand break repair  21
    #> 2     GOBP           GO:0000017 Alpha-glucoside transport   2
    #> 3     GOBP     GO:0000018 Regulation of dna recombination 155
    #> 4     GOBP GO:0000019 Regulation of mitotic recombination   7
    #> 5     GOBP          GO:0000022 Mitotic spindle elongation  12
    #> 6     GOBP           GO:0000023 Maltose metabolic process   3

With `genes` and `keep_genes = TRUE`, there is one row per gene and
pathway, so we can see which gene is in which pathway:

``` r

path <- get_pathways(org_dataset = org_dataset,
                     genes = c("TP53", "BRCA1", "EGFR"),
                     category = "KEGG",
                     keep_genes = TRUE)
head(path[, c("gene", "description")])
```

    #>              gene                                             description
    #> 1 ENSG00000146648 Path:hsa01521 EGFR tyrosine kinase inhibitor resistance
    #> 2 ENSG00000146648                      Path:hsa01522 Endocrine resistance
    #> 3 ENSG00000141510                      Path:hsa01522 Endocrine resistance
    #> 4 ENSG00000012048                  Path:hsa01524 Platinum drug resistance
    #> 5 ENSG00000141510                  Path:hsa01524 Platinum drug resistance
    #> 6 ENSG00000146648                  Path:hsa03272 Virion-Hepatitis viruses

## Converting Gene IDs

The pathway tables use Ensembl IDs.
[`convert_id()`](https://aidanfred24.github.io/pathdb/reference/convert_id.md)
converts gene IDs of any type (symbol, Entrez, RefSeq, UniProt, …) to
Ensembl IDs, or to Entrez IDs. Only the most common ID type in `genes`
is used; IDs of other types are reported in a message and left out.

``` r

head(rownames(hypoxia_reads))
#> [1] "A1BG"    "A1CF"    "A2M"     "A2ML1"   "A2MP1"   "A3GALT2"
```

Given only gene IDs,
[`convert_id()`](https://aidanfred24.github.io/pathdb/reference/convert_id.md)
returns a table of the input IDs (`id`) and Ensembl IDs (`ens`):

``` r

conv_table <- convert_id(genes = rownames(hypoxia_reads), org_dataset = org_dataset)
head(conv_table)
```

    #>        id             ens
    #> 1    A1BG ENSG00000121410
    #> 2    A1CF ENSG00000148584
    #> 3     A2M ENSG00000175899
    #> 4   A2ML1 ENSG00000166535
    #> 5   A2MP1 ENSG00000256069
    #> 6 A3GALT2 ENSG00000184389

With `id_type = "entrez"`, it converts to Entrez IDs instead. Not all
genes have one, and several genes can share one. Entrez IDs are useful
for tools that need them,
e.g. [`clusterProfiler::enrichKEGG()`](https://rdrr.io/pkg/clusterProfiler/man/enrichKEGG.html);
the pathdb functions use Ensembl IDs.

``` r

conv_entrez <- convert_id(genes = rownames(hypoxia_reads), org_dataset = org_dataset,
                          id_type = "entrez")
head(conv_entrez)
```

    #>        id entrezgene_id
    #> 1    A1BG             1
    #> 2    A1CF         29974
    #> 3     A2M             2
    #> 4   A2ML1        144568
    #> 5 A3GALT2        127550
    #> 6  A4GALT         53947

Given the data as well,
[`convert_id()`](https://aidanfred24.github.io/pathdb/reference/convert_id.md)
returns the data with Ensembl IDs as row names (with
`id_type = "entrez"`: with an added column `entrez`).

- **Rows of the same gene** (e.g. a symbol and its old name) are
  combined, as with iDEP’s “Multiple mapped IDs” option. `multiple_map`
  sets how: `"sum"` (default, for read counts), `"mean"`, `"median"`,
  `"max"` or `"max_sd"` (the row with the highest standard deviation).
  For normalized values, e.g. from a microarray, use `"mean"` or
  `"max_sd"`.
- **Genes that cannot be converted** keep their own IDs, so their reads
  count in the normalization, as in iDEP (`keep_unmatched = TRUE`, the
  default), or are removed (`FALSE`). This applies only to Ensembl IDs.

``` r

hypoxia_conv <- convert_id(
  genes = rownames(hypoxia_reads),
  data = hypoxia_reads,
  org_dataset = org_dataset,
  multiple_map = "sum",  # or "mean", "median", "max", "max_sd"
  keep_unmatched = TRUE  # default; FALSE removes genes that cannot be converted
)
head(hypoxia_conv)
```

    #>                 MRS1220_hypoxia_rep1 MRS1220_hypoxia_rep2 vehicle_hypoxia_rep1
    #> ENSG00000121410                    9                   11                    4
    #> ENSG00000148584                    6                    1                    4
    #> ENSG00000175899                    0                    0                    1
    #> ENSG00000166535                    1                    1                    0
    #> ENSG00000256069                    0                    2                    0
    #> ENSG00000184389                    0                    0                    0
    #>                 vehicle_hypoxia_rep2
    #> ENSG00000121410                    6
    #> ENSG00000148584                    2
    #> ENSG00000175899                    0
    #> ENSG00000166535                    1
    #> ENSG00000256069                    0
    #> ENSG00000184389                    1

Genes that cannot be converted are in no pathway, so they are left out
of the enrichment analysis. To convert as many genes as possible, use a
common ID type such as gene symbols, Ensembl, Entrez or RefSeq IDs.

## Processing Data

As in iDEP, we clean the counts after converting the IDs, so that rows
of the same gene are combined before low-count genes are removed.

[`process_data()`](https://aidanfred24.github.io/pathdb/reference/process_data.md)
replaces missing values (`missing_value`: `"geneMedian"`, the default,
`"groupMedian"` or `"treatAsZero"`) and keeps only the genes with at
least `min_cpm` counts per million (CPM) in at least `n_min_samples`
samples. The counts are rounded and sorted from the most to the least
variable gene; they are not normalized. Here we keep genes with at least
0.5 CPM in at least 2 samples (iDEP’s default is 1).

``` r

nrow(hypoxia_conv)
#> [1] 35237

processed_data <- process_data(
  data = hypoxia_conv,
  missing_value = "geneMedian",
  min_cpm = 0.5,
  n_min_samples = 2
)
#> 13,108 of 35,237 genes kept (at least 0.5 counts per million in at least 2 samples); 22,129 genes removed for low counts.

nrow(processed_data)
#> [1] 13108
```

## Database Files (optional)

pathdb functions download a species database when they first need it, so
this section is optional. The files are stored in
`tools::R_user_dir("pathdb", "cache")`, or in the folder set with
`options(pathdb.cache_dir)`. Human needs about 1.2 GB to download and 9
GB on disk; most species need 5-300 MB. On a slow connection, allow more
time, e.g. `options(timeout = 6000)`.

[`connect_database()`](https://aidanfred24.github.io/pathdb/reference/connect_database.md)
opens a database (read-only SQLite) for your own SQL queries, and
downloads it in advance if needed. Close it with
[`DBI::dbDisconnect()`](https://dbi.r-dbi.org/reference/dbDisconnect.html)
when done.
[`pathdb_cache()`](https://aidanfred24.github.io/pathdb/reference/pathdb_cache.md)
lists the downloaded files, and
[`clear_cache()`](https://aidanfred24.github.io/pathdb/reference/pathdb_cache.md)
deletes them, asking first in an interactive session.

``` r

conn <- connect_database("nnaja_gene_ensembl")   # Indian cobra: small, quick
DBI::dbGetQuery(conn, "select symbol, chromosome_name from geneInfo limit 5;")
DBI::dbDisconnect(conn)                          # close when done

pathdb_cache()                                   # downloaded files and their size
clear_cache("nnaja_gene_ensembl")                # delete one database
clear_cache(all = TRUE)                          # delete all downloaded files
```

## Code Written for pathdb 0.1.0

Code written for pathdb 0.1.0 keeps running. Deprecated functions and
arguments give a warning and may be removed later:

- [`path_filter()`](https://aidanfred24.github.io/pathdb/reference/pathdb-deprecated.md):
  use `get_pathways(keep_genes = TRUE)` or
  [`T2G_prep()`](https://aidanfred24.github.io/pathdb/reference/T2G_prep.md).
- `species_id` (e.g. `species_id = 96` for Human): use `org_dataset`,
  the name from
  [`search_species()`](https://aidanfred24.github.io/pathdb/reference/search_species.md).
  Species IDs differ between releases (in data115, 96 is not Human), so
  a species ID is read as a data113 ID and translated to its dataset
  name, shown in the warning.
- `hypoxia_T2G`, the KEGG gene sets used by the enrichment vignette of
  pathdb 0.1.0, is still included; the vignette now uses `hypoxia_GOBP`.

``` r

# pathdb 0.1.0 code still works, with warnings:
pf <- path_filter(species_id = 99, category = "GOBP")   # Indian cobra

# Now: use the dataset name, from search_species("Indian cobra")
gene_sets <- T2G_prep("nnaja_gene_ensembl", category = "GOBP")
```

## Next Step

Differential expression and pathway enrichment are in
[`vignette("path-enrichment", package = "pathdb")`](https://aidanfred24.github.io/pathdb/articles/path-enrichment.md).
