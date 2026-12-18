# pathdb: Comprehensive Database for Pathway Enrichment Analysis

pathdb gives R access to the gene and pathway database behind iDEP and
ShinyGO (South Dakota State University): gene annotations, gene ID
conversion, and pathway gene sets. The database of a species is
downloaded the first time it is used.

The species come from Ensembl, the National Center for Biotechnology
Information (NCBI), the STRING database of protein-protein interactions
(STRING-db) and other sources. The pathways come from the Kyoto
Encyclopedia of Genes and Genomes (KEGG), Gene Ontology, Reactome and
many other databases.

## Steps

1.  **Find the species**:
    [`search_species()`](https://aidanfred24.github.io/pathdb/reference/search_species.md)
    gives its dataset name, e.g. `"hsapiens_gene_ensembl"` for Human.
    The other functions use this name.

2.  **Download the database** (optional): every function below downloads
    the database of the species the first time it needs it;
    [`connect_database()`](https://aidanfred24.github.io/pathdb/reference/connect_database.md)
    opens it read-only for your own SQL queries, or downloads it in
    advance.

3.  **Manage downloaded files**:
    [`pathdb_cache()`](https://aidanfred24.github.io/pathdb/reference/pathdb_cache.md)
    lists them and
    [`clear_cache()`](https://aidanfred24.github.io/pathdb/reference/pathdb_cache.md)
    deletes them.

4.  **Tables**:
    [`list_tables()`](https://aidanfred24.github.io/pathdb/reference/list_tables.md)
    lists the tables of a species and
    [`get_table()`](https://aidanfred24.github.io/pathdb/reference/get_table.md)
    reads one, e.g. the table `source` with the origin and version of
    the pathway data.

5.  **Genes**:
    [`get_genes()`](https://aidanfred24.github.io/pathdb/reference/get_genes.md)
    gives the symbol, type, location and description of genes.

6.  **Pathways**:
    [`path_categories()`](https://aidanfred24.github.io/pathdb/reference/path_categories.md)
    lists the pathway categories (KEGG, GO, Reactome...) and
    [`get_pathways()`](https://aidanfred24.github.io/pathdb/reference/get_pathways.md)
    gives the pathways and their genes.

7.  **Make gene sets**:
    [`T2G_prep()`](https://aidanfred24.github.io/pathdb/reference/T2G_prep.md)
    makes gene sets for clusterProfiler, for the enrichment analysis.

8.  **Convert gene IDs**:
    [`convert_id()`](https://aidanfred24.github.io/pathdb/reference/convert_id.md)
    converts gene IDs, e.g. the row names of read counts such as
    `hypoxia_reads`, to Ensembl IDs.

9.  **Clean the read counts**:
    [`process_data()`](https://aidanfred24.github.io/pathdb/reference/process_data.md)
    prepares the converted RNA-seq read counts (as in iDEP: convert the
    IDs first, then clean).

10. **Find differentially expressed genes**:
    [`get_DEG()`](https://aidanfred24.github.io/pathdb/reference/get_DEG.md)
    compares two groups of samples with DESeq2; its example is the whole
    analysis of `hypoxia_reads`.

## Example data

- [hypoxia_reads](https://aidanfred24.github.io/pathdb/reference/hypoxia_reads.md):
  raw RNA-seq read counts of Human cells (4 samples). The example of
  [`get_DEG()`](https://aidanfred24.github.io/pathdb/reference/get_DEG.md)
  uses it for a complete enrichment analysis.

- [arabidopsis_genes](https://aidanfred24.github.io/pathdb/reference/arabidopsis_genes.md):
  a list of 20 *Arabidopsis thaliana* genes, used in
  [`vignette("path-enrichment", package = "pathdb")`](https://aidanfred24.github.io/pathdb/articles/path-enrichment.md).

- [hypoxia_deseq](https://aidanfred24.github.io/pathdb/reference/hypoxia_deseq.md),
  [hypoxia_GOBP](https://aidanfred24.github.io/pathdb/reference/hypoxia_GOBP.md)
  and
  [hypoxia_T2G](https://aidanfred24.github.io/pathdb/reference/hypoxia_T2G.md):
  the differentially expressed genes of `hypoxia_reads`
  ([`get_DEG()`](https://aidanfred24.github.io/pathdb/reference/get_DEG.md))
  and their GO Biological Process and KEGG gene sets
  ([`T2G_prep()`](https://aidanfred24.github.io/pathdb/reference/T2G_prep.md)).
  With them the enrichment analysis runs without downloading a database.

Your own data should have the same layout.

## Database release

pathdb uses release data115 by default. It has 15,841 species: 925 from
Ensembl, 2,342 from NCBI, 12,535 from STRING-db and 39 from other
sources. For the older release data113, run
`options(pathdb.db_version = "data113")` at the start of the R session.
Dataset names generally stay the same between releases, but a few
species are added or removed; check with
[`search_species()`](https://aidanfred24.github.io/pathdb/reference/search_species.md)
after changing the release. Details: "Database release" in
[`connect_database()`](https://aidanfred24.github.io/pathdb/reference/connect_database.md).

## Code written for pathdb 0.1.0

Species IDs (the argument `species_id`) and the function
[`path_filter()`](https://aidanfred24.github.io/pathdb/reference/pathdb-deprecated.md)
still work but are deprecated; see
[pathdb-deprecated](https://aidanfred24.github.io/pathdb/reference/pathdb-deprecated.md).
[`connect_database()`](https://aidanfred24.github.io/pathdb/reference/connect_database.md)
is kept and now takes a dataset name.

## Learn more

- [`vignette("data-access", package = "pathdb")`](https://aidanfred24.github.io/pathdb/articles/data-access.md):
  species, genes, IDs and pathways.

- [`vignette("path-enrichment", package = "pathdb")`](https://aidanfred24.github.io/pathdb/articles/path-enrichment.md):
  enrichment analysis.

## References

Ge SX, Son EW, Yao R (2018). iDEP: an integrated web application for
differential expression and pathway analysis of RNA-Seq data. BMC
Bioinformatics 19:534.
[doi:10.1186/s12859-018-2486-6](https://doi.org/10.1186/s12859-018-2486-6)

Ge SX, Jung D, Yao R (2020). ShinyGO: a graphical gene-set enrichment
tool for animals and plants. Bioinformatics 36(8):2628-2629.
[doi:10.1093/bioinformatics/btz931](https://doi.org/10.1093/bioinformatics/btz931)

## See also

Useful links:

- <https://github.com/aidanfred24/pathdb>

- <https://aidanfred24.github.io/pathdb/>

- Report bugs at <https://github.com/aidanfred24/pathdb/issues>

## Author

**Maintainer**: Aidan Frederick <Aidan.Frederick@sdstate.edu>

Authors:

- Aidan Frederick <Aidan.Frederick@sdstate.edu>

- Jianli Qi <Jianli.Qi@sdstate.edu>

Other contributors:

- Xijin Ge <Xijin.Ge@sdstate.edu> \[funder\]
