# Get Gene Information

Gives information on the genes of a species: all genes, or the genes in
a list of IDs of any type.

## Usage

``` r
get_genes(org_dataset = NULL, genes = NULL, species_id = NULL)
```

## Arguments

- org_dataset:

  Character. Dataset name of the species from
  [`search_species()`](https://aidanfred24.github.io/pathdb/reference/search_species.md),
  e.g. `"hsapiens_gene_ensembl"` (Human).

- genes:

  Character vector of gene IDs of any type supported by
  [`convert_id()`](https://aidanfred24.github.io/pathdb/reference/convert_id.md).
  If `NULL` (default), all genes are returned.

- species_id:

  Deprecated. Species ID of pathdb 0.1.0, e.g. `96` for Human; use
  `org_dataset` instead (see "Species IDs" in
  [pathdb-deprecated](https://aidanfred24.github.io/pathdb/reference/pathdb-deprecated.md)).

## Value

A data frame from the `geneInfo` table, one row per gene. With `genes`,
only the genes found are returned, in input order, and the input ID is
added as the first column, `input_id`. Some columns are empty for some
species:

- ensembl_gene_id:

  Ensembl gene ID, or the gene ID of the source database.

- symbol, entrezgene_id:

  Gene symbol and Entrez gene ID.

- description:

  Gene name.

- gene_biotype:

  Gene type, e.g. protein_coding or lncRNA.

- chromosome_name, band, start_position:

  Location.

- genomeSpan, transcript_count, transcript_length, cds_length, FiveUTR,
  ThreeUTR, nExons:

  Gene structure.

- percentage_gc_content:

  GC content in percent.

## See also

Other genes and IDs:
[`convert_id()`](https://aidanfred24.github.io/pathdb/reference/convert_id.md)

## Examples

``` r
if (FALSE) { # interactive() && curl::has_internet()
# Dataset name of Human, from search_species("Human")
org_dataset <- "hsapiens_gene_ensembl"

# The example data hypoxia_reads has gene symbols as row names
head(rownames(hypoxia_reads))

# Information on these genes. Any ID type works, because the IDs are
# matched to Ensembl IDs first (see convert_id()). Column input_id shows
# the ID you gave.
genes <- get_genes(org_dataset = org_dataset,
                   genes = rownames(hypoxia_reads))
head(genes)

# Information on all genes of Human
all_genes <- get_genes(org_dataset = org_dataset)
head(all_genes)
}
```
