test_that("ds.summariseClinicalRecords sends HERON's vectors through an aggregate call", {
  tables <- c("condition_occurrence", "drug_exposure", "death")
  estimates <- c("median", "q25", "q75", "min", "max")
  out <- suppressWarnings(ds.summariseClinicalRecords(
    "cdm",
    omopTableName = tables,
    recordsPerPerson = estimates,
    dateRange = as.Date(c(NA, NA)),
    datasources = conns
  ))
  native <- suppressWarnings(suppressMessages(OmopSketch::summariseClinicalRecords(
    nativeCdm(),
    omopTableName = tables,
    recordsPerPerson = estimates,
    dateRange = as.Date(c(NA, NA))
  )))
  expectMatchesNative(out, native)
})

test_that("ds.summariseClinicalRecords refuses a table name with a comma", {
  expect_error(ds.summariseClinicalRecords("cdm", "a,b", datasources = conns), "comma")
})
