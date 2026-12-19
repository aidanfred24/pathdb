## Submission

This is an update of pathdb, version 0.2.0 (0.1.0 is on CRAN). The
changes are listed in NEWS.md.

The maintainer changes from Aidan Frederick to Jianli Qi. Aidan Frederick
agrees and remains an author, with the new email address
aidan.frederick@jacks.sdstate.edu, because the staff address
Aidan.Frederick@sdstate.edu will be closed.

## Test environments

* Local: Windows 11, R 4.5.2
* win-builder: R-devel (to be run before submission)

## R CMD check results

0 errors | 0 warnings | 0 notes

(Local `R CMD check --as-cran`, 2026-12-09: no problems in the package;
only messages that qpdf and pandoc are not installed on the local
computer. Replace this line with the win-builder result.)

## Changes to the API

* A species is now identified by its dataset name instead of a species ID.
  The argument `species_id` and the function `path_filter()` of 0.1.0
  still work, with a deprecation warning, so that existing code keeps
  running (see `?pathdb-deprecated`). `connect_database()` is kept and now
  takes a dataset name.
* There are no reverse dependencies.

## Acronyms in the Description

The Description field uses no acronyms; the data sources (NCBI, STRING-db,
KEGG) are written out in `?pathdb`.

## Examples that need the internet

Most functions read a species database from the server of the iDEP and
ShinyGO bioinformatics database. Each database is downloaded the first time it is used:
Human is a 1.2 GB download and 9 GB on disk. The examples of these
functions, including search_species() (which downloads the species list),
therefore run only in interactive sessions
(`@examplesIf interactive() && curl::has_internet()`).

The examples of process_data(), pathdb_cache() and of the
example data need no download and run on CRAN. The tests that download
data use skip_on_cran() and skip_if_offline(). The vignettes download
nothing when they are built: the steps that need a database show stored
results. The pathway enrichment (clusterProfiler, a suggested Bioconductor
package) runs on the example data hypoxia_deseq and hypoxia_GOBP (about
45 seconds), and only if clusterProfiler is installed.

The example of clear_cache() is in \dontrun{} because it deletes the
user's downloaded database files.
