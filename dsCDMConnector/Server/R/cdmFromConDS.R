#' Build the session's OMOP CDM reference from an Opal resource
#'
#' Server side of `ds.cdmFromCon()`. Opens the OMOP CDM behind an Opal
#' resource and returns it as a `cdm_reference` that stays in the server
#' session.
#'
#' @details Assign method. The analyst names only the Opal resource; the
#'   database file comes from the resource URL the Opal admin set
#'   (`duckdb:///path/to/cdm.duckdb`, resourcer >= 1.6.0), and Opal's
#'   resource permissions decide who can use it (ADR-0003).
#'
#'   resourcer opens the file read-only, so many sessions read it at once
#'   and none can change it. Cohort tables go to `scratch`, a DuckDB file in
#'   the session's temporary folder attached read-write. Both schemas are
#'   fixed here, never taken from arguments, so no call can aim at other
#'   tables.
#' 
#' For now , the cdm object is created using duckdb, but alowing other databases to be used in the future.
#'
#' @param resource The `ResourceClient` that `DSI::datashield.assign.resource()`
#'   put in the session, for a DuckDB database resource.
#' @return A `cdm_reference` (see [CDMConnector::cdmFromCon()]).
#' @export
cdmFromConDS <- function(resource) {
  if (!inherits(resource, "SQLResourceClient") ||
      !inherits(resource$getConnection(), "duckdb_connection")) {
    stop("`resource` must be a DuckDB database resource.", call. = FALSE)
  }
  con <- resource$getConnection()
  scratch <- DBI::dbQuoteString(con, tempfile(fileext = ".duckdb"))
  DBI::dbExecute(con, paste("ATTACH IF NOT EXISTS", scratch, "AS scratch (READ_WRITE)"))
  CDMConnector::cdmFromCon(
    con,
    cdmSchema = "main",
    writeSchema = c(catalog = "scratch", schema = "main")
  )
}
