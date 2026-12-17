start <- Sys.time()

# Pinned commit of https://github.com/Adafede/cascade (was main on
# 2026-12-17). Update deliberately after reviewing upstream changes.
cascade_sha <- "908608a91a310feea7bddcd6de1f6ba3791a5747"
cascade_url <- function(file) {
  paste0(
    "https://raw.githubusercontent.com/Adafede/cascade/",
    cascade_sha,
    "/R/",
    file
  )
}
source(file = cascade_url("cascade-package.R"))
source(file = cascade_url("load.R"))
source(file = cascade_url("table_utils.R"))
source(file = cascade_url("query_wikidata.R"))
source(file = cascade_url("wikidata_tables.R"))
source(file = "R/prettyTables_progress.R")

params <- yaml::read_yaml(file = "params.yaml")
taxa <- unlist(params$organisms$wikidata)
if (length(taxa) != 1L || is.null(names(taxa)) || !nzchar(names(taxa))) {
  stop(
    "params.yaml must list exactly one named taxon under organisms$wikidata.",
    call. = FALSE
  )
}
qids <- list(taxa)

lotus_pattern <- "frozen_metadata.csv.gz"
message("Resolving the latest LOTUS record on Zenodo")
lotus_url <- resolve_zenodo_download_url(
  record_id = "5794106",
  doi = "10.5281/zenodo.5794106",
  pattern = lotus_pattern,
  timeout_s = 300L
)
lotus_doi <- paste0(
  "10.5281/zenodo.",
  sub("^.*/records/([0-9]+)/.*$", "\\1", lotus_url)
)
if (!grepl("^10[.]5281/zenodo[.][0-9]+$", lotus_doi)) {
  stop("Could not resolve the LOTUS record from ", lotus_url, call. = FALSE)
}
# One local file per record, so a stale download is never reused.
lotus_path <- file.path(
  "data",
  "source",
  "libraries",
  paste0("lotus_", sub("^.*zenodo\\.", "", lotus_doi), ".csv.gz")
)
message("Getting LOTUS record ", lotus_doi)
get_zenodo_file(
  doi = lotus_doi,
  pattern = lotus_pattern,
  path = lotus_path
)

message("Loading LOTUS classified structures")
structures_classified <- fread_gz(
  file = lotus_path,
  select = c(
    "structure_inchikey",
    "structure_smiles_2D",
    "structure_exact_mass",
    "structure_xlogp",
    "structure_taxonomy_npclassifier_01pathway",
    "structure_taxonomy_npclassifier_02superclass",
    "structure_taxonomy_npclassifier_03class"
  )
)
data.table::setnames(
  structures_classified,
  old = c(
    "structure_inchikey",
    "structure_smiles_2D",
    "structure_taxonomy_npclassifier_01pathway",
    "structure_taxonomy_npclassifier_02superclass",
    "structure_taxonomy_npclassifier_03class"
  ),
  new = c(
    "structure_id",
    "structure_smiles_no_stereo",
    "chemical_pathway",
    "chemical_superclass",
    "chemical_class"
  )
)
structures_classified <- unique(structures_classified)

message("Building queries")
queries <- queries_progress(xs = qids)

message("Querying Wikidata")
results <- wiki_progress(xs = queries)

message("Cleaning tables and adding columns")
tables <- lapply(
  tables_progress(
    results,
    structures_classified = structures_classified
  ),
  unique,
  by = c("structure", "taxa", "references")
)

message("Re-ordering")
col_order <- c(
  "chemical_pathway",
  "chemical_superclass",
  "chemical_class",
  "structureLabel",
  "structure",
  "structureImage",
  "structure_smiles_no_stereo",
  "structure_exact_mass",
  "structure_xlogp"
)
tables <- lapply(
  tables,
  function(x) {
    first_cols <- intersect(col_order, names(x))
    data.table::setcolorder(x, c(first_cols, setdiff(names(x), first_cols)))
    data.table::set(x, j = "structureImage", value = molinfo(x$structureImage))
    x
  }
)

message("Generating pretty tables")
prettyTables <- lapply(
  prettyTables_progress(
    tables,
    qids = qids,
    subtitle = paste0(
      "All compounds. Chemical classes from LOTUS ",
      "[",
      lotus_doi,
      "](https://doi.org/",
      lotus_doi,
      ")"
    )
  ),
  gt::opt_interactive,
  use_filters = TRUE
)

message("Exporting html tables")
check_export_dir("output")
gt::gtsave(data = prettyTables[[1]], filename = "output/index.html")

end <- Sys.time()

message("Script finished in ", format(end - start))
