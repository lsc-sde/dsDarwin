# A fresh GiBleed CDM (omock, DuckDB) per call: unit tests never share state.
gibleedCdm <- function() {
  suppressMessages(omock::mockCdmFromDataset("GiBleed", source = "duckdb"))
}

# GiBleed the way cdmFromConDS opens a CDM in Rock: the file attached
# read-only as `cdm`, written tables in the in-memory database.
readOnlyGibleedCdm <- function(env = parent.frame()) {
  path <- withr::local_tempfile(fileext = ".duckdb", .local_envir = env)
  source <- CDMConnector::cdmCon(gibleedCdm())
  DBI::dbExecute(source, paste("ATTACH", DBI::dbQuoteString(source, path), "AS f"))
  tables <- DBI::dbGetQuery(
    source,
    "SELECT table_name FROM information_schema.tables
     WHERE table_catalog = current_database() AND table_schema = 'main'"
  )$table_name
  for (table in tables) {
    DBI::dbExecute(source, sprintf(
      "CREATE TABLE f.main.%s AS SELECT * FROM main.%s", table, table
    ))
  }
  DBI::dbExecute(source, "DETACH f")

  con <- DBI::dbConnect(duckdb::duckdb())
  withr::defer(DBI::dbDisconnect(con, shutdown = TRUE), envir = env)
  DBI::dbExecute(con, paste(
    "ATTACH", DBI::dbQuoteString(con, path), "AS cdm (READ_ONLY)"
  ))
  CDMConnector::cdmFromCon(
    con,
    cdmSchema = c(catalog = "cdm", schema = "main"),
    writeSchema = c(catalog = "memory", schema = "main")
  )
}
