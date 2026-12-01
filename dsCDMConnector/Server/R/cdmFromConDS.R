#' Build the session's OMOP CDM reference
#'
#' Server side of `ds.cdmFromCon()`. Opens the OMOP CDM the server's admin
#' set and returns it as a `cdm_reference` that stays in the server session.
#'
#' @details Assign method. The analyst passes nothing: the DuckDB file comes
#'   from the DataSHIELD option `dsDarwin.cdm.path`, set by the Opal admin in
#'   the profile (`opalr::dsadmin.set_option()`).
#'
#'   The file is attached `READ_ONLY` as catalog `cdm` in a new in-memory
#'   DuckDB, so many sessions read it at once and none can change it. Cohort
#'   tables go to the in-memory `main` schema and are gone at logout. Both
#'   schemas are fixed here, never taken from arguments, so no call can aim
#'   at other tables.
#'
#'   The planned replacement is an Opal resource per CDM
#'   (ADR-0003, `spec/adr/0003-cdm-through-opal-resource.md`), once Opal
#'   supports it.
#'
#' @return A `cdm_reference` (see [CDMConnector::cdmFromCon()]).
#' @export
cdmFromConDS <- function() {
  path <- getOption("dsDarwin.cdm.path")
  con <- DBI::dbConnect(duckdb::duckdb())
  # Other engines (e.g. Postgres) would connect here instead; see ADR-0003.
  DBI::dbExecute(
    con,
    paste("ATTACH", DBI::dbQuoteString(con, path), "AS cdm (READ_ONLY)")
  )
  CDMConnector::cdmFromCon(
    con,
    cdmSchema = c(catalog = "cdm", schema = "main"),
    writeSchema = c(catalog = "memory", schema = "main")
  )
}
