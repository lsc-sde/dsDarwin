# DSLite server with Opal's rules: dsBase's methods (c and list are assign
# methods only), nfilter.tab comes from the server. cdmFromConDS returns
# GiBleed with a general-population cohort.
nativeCdm <- function() {
  suppressMessages({
    cdm <- omock::mockCdmFromDataset("GiBleed", source = "duckdb")
    cdm$population <- CohortConstructor::demographicsCohort(cdm, "population")
    cdm$bands <- CohortConstructor::demographicsCohort(cdm, "bands", ageRange = list(c(0, 50), c(51, 150)))
  })
  cdm
}

dslite.server <- DSLite::newDSLiteServer(
  config = DSLite::defaultDSConfiguration(include = c("dsBase", "dsCohortCharacteristics"))
)
dslite.server$assignMethod("cdmFromConDS", nativeCdm)
dslite.server$option("nfilter.tab", 5)
dslite.server$option("default.datashield.privacyControlLevel", "'banana'")
assign("dslite.server", dslite.server, envir = globalenv())

builder <- DSI::newDSLoginBuilder()
builder$append(server = "study1", url = "dslite.server", driver = "DSLiteDriver")
conns <- DSI::datashield.login(builder$build())
DSI::datashield.assign.expr(conns, "cdm", quote(cdmFromConDS()))
withr::defer(DSI::datashield.logout(conns), teardown_env())

heronEstimates <- list(
  date = c("min", "q25", "median", "q75", "max"),
  numeric = c("min", "q25", "median", "q75", "max", "mean", "sd", "density"),
  categorical = c("count", "percentage"),
  binary = c("count", "percentage")
)

# Row order, density_* and the last digits of means change from run to run:
# compare sorted keys, numbers with tolerance.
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
