# DSLite server; cdmFromConDS returns GiBleed instead of opening the Opal CDM resource.
dslite.server <- DSLite::newDSLiteServer(
  config = DSLite::defaultDSConfiguration(include = "dsOmopConstructor")
)
dslite.server$assignMethod(
  "cdmFromConDS",
  function() suppressMessages(omock::mockCdmFromDataset("GiBleed", source = "duckdb"))
)
# c and list come from dsBase in Opal's `default` profile.
dslite.server$assignMethod("c", "dsBase::vectorDS")
dslite.server$assignMethod("list", "base::list")
# dsBase's default privacy control level, as in Opal's `default` profile.
dslite.server$option("default.datashield.privacyControlLevel", "'banana'")
assign("dslite.server", dslite.server, envir = globalenv())

builder <- DSI::newDSLoginBuilder()
builder$append(server = "study1", url = "dslite.server", driver = "DSLiteDriver")
conns <- DSI::datashield.login(builder$build())
DSI::datashield.assign.expr(conns, "cdm", quote(cdmFromConDS()))
withr::defer(DSI::datashield.logout(conns), teardown_env())

# Test-only look into the DSLite session (never possible through Opal).
serverObject <- function(name) {
  dslite.server$getSessionData(dslite.server$getSessionIds()[[1]], name)
}

# A session on a server whose admin set a stricter privacy control level.
strictConns <- function(env = parent.frame()) {
  dslite.server$option("datashield.privacyControlLevel", "'non-permissive'")
  withr::defer(dslite.server$option("datashield.privacyControlLevel", NULL), env)
  builder <- DSI::newDSLoginBuilder()
  builder$append(server = "study1", url = "dslite.server", driver = "DSLiteDriver")
  strict <- DSI::datashield.login(builder$build())
  withr::defer(DSI::datashield.logout(strict), env)
  DSI::datashield.assign.expr(strict, "cdm", quote(cdmFromConDS()))
  strict
}
