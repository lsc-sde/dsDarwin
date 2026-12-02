# GiBleed copied into a DuckDB file, as the admin's CDM file on Rock.
gibleedDuckdbFile <- function(env = parent.frame()) {
  path <- tempfile(fileext = ".duckdb")
  cdm <- suppressMessages(omock::mockCdmFromDataset("GiBleed", source = "duckdb"))
  con <- attr(omopgenerics::cdmSource(cdm), "dbcon")
  source <- DBI::dbGetQuery(con, "SELECT current_database() AS db")$db
  DBI::dbExecute(con, paste("ATTACH", DBI::dbQuoteString(con, path), "AS out"))
  DBI::dbExecute(con, paste("COPY FROM DATABASE", DBI::dbQuoteIdentifier(con, source), "TO out"))
  DBI::dbExecute(con, "DETACH out")
  withr::defer(unlink(path), env)
  path
}
