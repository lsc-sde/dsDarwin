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

# The GiBleed file as the resource client Rock assigns from an Opal
# duckdb:/// resource: resourcer's SQLResourceClient, read-only connection.
gibleedResource <- function(path = gibleedDuckdbFile(env), env = parent.frame()) {
  con <- DBI::dbConnect(duckdb::duckdb(), dbdir = path, read_only = TRUE)
  withr::defer(DBI::dbDisconnect(con, shutdown = TRUE), env)
  fakeResource(con)
}

fakeResource <- function(con) {
  structure(list(getConnection = function() con), class = c("SQLResourceClient", "ResourceClient"))
}
