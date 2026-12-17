#' Build one gt table per Wikidata result table
#'
#' @param xs List of result tables (one per taxon), as returned by
#'   `tables_progress()`.
#' @param qids List whose first element is a named character vector mapping
#'   the taxon name to its Wikidata QID (e.g. `c("Swertia" = "Q163970")`).
#' @param subtitle Markdown subtitle for every table.
#'
#' @return A list of `gt_tbl` objects.
#' @export
#'
#' @examples NULL
prettyTables_progress <- function(xs, qids, subtitle = "All compounds") {
  lapply(
    xs,
    function(x) {
      format_gt(
        table = x,
        title = paste(
          "Compounds found in",
          names(qids[[1]]),
          "on",
          format(Sys.Date(), "%Y-%m-%d")
        ),
        subtitle = subtitle
      )
    }
  )
}
