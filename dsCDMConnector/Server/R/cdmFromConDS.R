#' Build the session's OMOP CDM reference from an Opal resource
#'
#' Server side of `ds.cdmFromCon()`. Opens the OMOP CDM behind an Opal
#' database resource and returns it as a `cdm_reference` that stays in the
#' server session.
#'
#' @details Assign method. The analyst names only the Opal resource; the
#'   database and its credentials come from the resource the Opal admin set,
#'   and Opal's resource permissions decide who can use it (ADR-0003).
#'
#' @param resource The `SQLResourceClient` that
#'   `DSI::datashield.assign.resource()` put in the session, for a database
#'   resource.
#' @return A `cdm_reference` (see [CDMConnector::cdmFromCon()]).
#' @export
cdmFromConDS <- function(resource) {
  if (!inherits(resource, "SQLResourceClient")) {
    cli::cli_abort("{.arg resource} must be a database resource.")
  }
  con <- resource$getConnection()
  writeSchema <- sessionWriteSchema(con)
  CDMConnector::cdmFromCon(
    con,
    cdmSchema = DBI::dbGetQuery(con, "SELECT current_schema() AS s")$s,
    writeSchema = writeSchema
  )
}


sessionWriteSchema <- function(con) {
  dbms <- CDMConnector::dbms(con)
  switch(dbms,
    duckdb = duckdbScratchSchema(con),
    # Other databases go here: a schema only this session can write to.
    cli::cli_abort("Database {.val {dbms}} is not supported yet.")
  )
}

#' @description For now, the cdm object is created using duckdb, but alowing other databases to be used in the future.
duckdbScratchSchema <- function(con) {
  scratch <- DBI::dbQuoteString(con, tempfile(fileext = ".duckdb"))
  DBI::dbExecute(
    con,
    paste("ATTACH IF NOT EXISTS", scratch, "AS scratch (READ_WRITE)")
  )
  c(catalog = "scratch", schema = "main")
}
