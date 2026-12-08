# DSLite server running the real dsCDMConnector on a GiBleed DuckDB resource.
# resourcer registers its connectors when attached, as on Rock.
suppressPackageStartupMessages(library(resourcer))
cdmPath <- gibleedDuckdbFile(teardown_env())
dslite.server <- DSLite::newDSLiteServer(
  resources = list(
    gibleed = resourcer::newResource(name = "gibleed", url = paste0("duckdb://", cdmPath))
  ),
  config = DSLite::defaultDSConfiguration(include = "dsCDMConnector")
)
assign("dslite.server", dslite.server, envir = globalenv())

builder <- DSI::newDSLoginBuilder()
builder$append(server = "study1", url = "dslite.server", driver = "DSLiteDriver")
conns <- DSI::datashield.login(builder$build())
withr::defer(DSI::datashield.logout(conns), teardown_env())

# Test-only look into the DSLite session (never possible through Opal).
serverObject <- function(name) {
  dslite.server$getSessionData(dslite.server$getSessionIds()[[1]], name)
}
