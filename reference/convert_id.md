# Convert Gene IDs to Ensembl or Entrez IDs

Converts gene IDs (symbols, Entrez, RefSeq, UniProt and others) to
Ensembl gene IDs, which the pathway tables use, or to Entrez gene IDs.
To convert the row names of a table, also give the table in `data`.

## Usage

``` r
convert_id(
  genes,
  data = NULL,
  org_dataset = NULL,
  id_type = "ens",
  multiple_map = c("sum", "mean", "median", "max", "max_sd"),
  keep_unmatched = TRUE,
  species_id = NULL
)
```

## Arguments

- genes:

  Character vector of gene IDs, e.g. `rownames(counts)`. Spaces at the
  start and end and quotes are removed, text after a space, tab or comma
  is ignored, and IDs shorter than two characters are left out.

- data:

  Optional matrix or data frame with `genes` as row names or in a
  column. If given, it is returned with the converted IDs.

- org_dataset:

  Character. Dataset name of the species from
  [`search_species()`](https://aidanfred24.github.io/pathdb/reference/search_species.md),
  e.g. `"hsapiens_gene_ensembl"` (Human).

- id_type:

  Character. `"ens"` (default) for Ensembl gene IDs or `"entrez"` for
  Entrez gene IDs. Not all genes have an Entrez ID, and several genes
  can share one.

- multiple_map:

  Character. How to combine the rows of `data` that match the same gene:
  `"sum"` (default, e.g. transcript counts to gene counts), `"mean"`,
  `"median"`, `"max"` (of each sample), or `"max_sd"` (keep only the row
  with the highest standard deviation; nothing is added, so counts are
  never counted twice). Missing values are ignored. Only used with
  `data`.

- keep_unmatched:

  Logical. Only used with `data` and `id_type = "ens"`. `TRUE` (default)
  keeps the rows whose ID cannot be converted, with their own ID (upper
  case) as row name. Their reads still count in the normalization, as in
  iDEP; they are in no pathway, so the enrichment ignores them. `FALSE`
  removes them, so all row names are Ensembl IDs.

- species_id:

  Deprecated. Species ID of pathdb 0.1.0, e.g. `96` for Human; use
  `org_dataset` instead (see "Species IDs" in
  [pathdb-deprecated](https://aidanfred24.github.io/pathdb/reference/pathdb-deprecated.md)).

## Value

A data frame, or `NULL` with a message if `org_dataset` is missing,
`id_type` is invalid or no ID is found.

- Without `data`: one row per converted gene, in the order of `genes`,
  with the columns `id` (input ID, upper case) and `ens` or
  `entrezgene_id`.

- With `data`: `data` with Ensembl IDs as row names (`id_type = "ens"`)
  or with an added column `entrez` (`id_type = "entrez"`). Rows that
  cannot be converted keep their own ID (`keep_unmatched = TRUE`,
  default) or are removed (`keep_unmatched = FALSE`, and always with
  `id_type = "entrez"`).

## Details

- All ID types in the `mapping` table of the species can be converted;
  `get_table(org_dataset, "idIndex")` lists them. Letter case is
  ignored.

- Only the most common ID type in `genes` is used. IDs of other types
  are reported in a message and left out.

- If an ID matches several genes, one is kept. Without `data`, several
  IDs can match the same gene and all are listed. With `data`, the rows
  that match the same gene are combined into one with `multiple_map`, as
  in iDEP.

- A number can be an ID of several types (e.g. an Entrez ID and a
  GeneCards ID); prefer IDs that are not plain numbers.

## See also

The example of
[`get_DEG()`](https://aidanfred24.github.io/pathdb/reference/get_DEG.md)
uses this function in the whole analysis of a data frame. As in iDEP,
convert the IDs of read counts first, then clean them with
[`process_data()`](https://aidanfred24.github.io/pathdb/reference/process_data.md).

Other genes and IDs:
[`get_genes()`](https://aidanfred24.github.io/pathdb/reference/get_genes.md)

Other enrichment:
[`T2G_prep()`](https://aidanfred24.github.io/pathdb/reference/T2G_prep.md),
[`get_DEG()`](https://aidanfred24.github.io/pathdb/reference/get_DEG.md),
[`process_data()`](https://aidanfred24.github.io/pathdb/reference/process_data.md)

## Examples

``` r
if (FALSE) { # interactive() && curl::has_internet()
# Uses the Human database (about 1.2 GB download the first time)

# Dataset name of Human, from search_species("Human")
org_dataset <- "hsapiens_gene_ensembl"

# Gene symbols to Ensembl gene IDs
convert_id(genes = c("TP53", "BRCA1", "EGFR"), org_dataset = org_dataset)

# ... or to Entrez gene IDs
convert_id(genes = c("TP53", "BRCA1", "EGFR"), org_dataset = org_dataset,
           id_type = "entrez")

# Convert the row names (gene symbols) of the example data
counts <- convert_id(genes = rownames(hypoxia_reads),
                     data = hypoxia_reads,
                     org_dataset = org_dataset)
head(counts)

# Genes that cannot be converted keep their own IDs;
# keep_unmatched = FALSE removes them, so all row names are Ensembl IDs
counts <- convert_id(genes = rownames(hypoxia_reads),
                     data = hypoxia_reads,
                     org_dataset = org_dataset,
                     keep_unmatched = FALSE)
}
```
