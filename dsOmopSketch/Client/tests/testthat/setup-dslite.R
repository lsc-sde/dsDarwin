# DSLite server with Opal's rules: c and list are assign methods only (dsBase),
# nfilter.tab comes from the server. cdmFromConDS returns GiBleed.
dslite.server <- DSLite::newDSLiteServer(
  config = DSLite::defaultDSConfiguration(include = "dsOmopSketch")
)
dslite.server$assignMethod(
  "cdmFromConDS",
  function() suppressMessages(omock::mockCdmFromDataset("GiBleed", source = "duckdb"))
)
dslite.server$assignMethod("c", "dsBase::vectorDS")
dslite.server$assignMethod("list", "base::list")
dslite.server$option("nfilter.tab", 5)
dslite.server$option("default.datashield.privacyControlLevel", "'banana'")
assign("dslite.server", dslite.server, envir = globalenv())

builder <- DSI::newDSLoginBuilder()
builder$append(server = "study1", url = "dslite.server", driver = "DSLiteDriver")
conns <- DSI::datashield.login(builder$build())
DSI::datashield.assign.expr(conns, "cdm", quote(cdmFromConDS()))
withr::defer(DSI::datashield.logout(conns), teardown_env())

nativeCdm <- function() {
  suppressMessages(omock::mockCdmFromDataset("GiBleed", source = "duckdb"))
}

# OmopSketch row order, density_* and the last digits of means change from run
# to run, even natively: compare sorted keys, numbers with tolerance.
comparable <- function(result) {
  result <- result[!startsWith(result$estimate_name, "density"), ]
  keys <- setdiff(names(result), "estimate_value")
  result <- result[do.call(order, unname(as.list(result[keys]))), ]
  value <- suppressWarnings(as.numeric(result$estimate_value))
  list(keys = as.data.frame(result[keys]), value = value, text = result$estimate_value[is.na(value)])
}

expectMatchesNative <- function(out, native) {
  expect_named(out, "study1")
  expect_s3_class(out$study1, "summarised_result")
  native <- omopgenerics::suppress(native, minCellCount = 5)
  expect_equal(comparable(out$study1), comparable(native), ignore_attr = TRUE)
}
