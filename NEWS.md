# pathdb (development version)

## Major Changes

 * Changed `convert_id()` function to remove duplicates based on variance of RNA-seq data for each gene
  * This is an improvement from randomly removing genes
  * Removing duplicates as necessary, as unique IDs are required for Differential Expression and Pathway analysis

## Minor Changes

 * `convert_id()` prints number of duplicate gene IDs detected and removed from the input data
 * `connect_database()` now prints the path to the downloaded database file (in the package cache) and the size of the file
 * Changed `search_species()` function to used vectorized search instead of nested `sapply()` search for searches using `name_type` equal to "all," "primary," or "academic"
   * Search is now 4x faster than previous implementation
 * Added optional `conn` parameter to several functions
   * `convert_id()`, `get_table()`, `path_filter()`
   * Allows user to pass in a database connection instead of having the function connect/disconnect locally
   * Reuses connections between functions, reducing redundant database connections


# pathdb 0.1.0

* Initial CRAN submission.
