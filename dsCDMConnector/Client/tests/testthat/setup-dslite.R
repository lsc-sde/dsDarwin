# DSLite server running the real dsCDMConnector on a GiBleed DuckDB file.
cdmPath <- gibleedDuckdbFile(teardown_env())
dslite.server <- DSLite::newDSLiteServer(
  config = DSLite::defaultDSConfiguration(include = "dsCDMConnector")
)
dslite.server$option("dsDarwin.cdm.path", deparse(cdmPath))
assign("dslite.server", dslite.server, envir = globalenv())

builder <- DSI::newDSLoginBuilder()
builder$append(server = "study1", url = "dslite.server", driver = "DSLiteDriver")
conns <- DSI::datashield.login(builder$build())
withr::defer(DSI::datashield.logout(conns), teardown_env())

# Test-only look into the DSLite session (never possible through Opal).
serverObject <- function(name) {
  dslite.server$getSessionData(dslite.server$getSessionIds()[[1]], name)
}
