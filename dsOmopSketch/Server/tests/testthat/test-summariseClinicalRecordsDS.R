test_that("summariseClinicalRecordsDS matches OmopSketch for decoded table names", {
  withr::local_options(nfilter.tab = 5)
  cdm <- gibleedCdm()
  native <- suppressWarnings(suppressMessages(OmopSketch::summariseClinicalRecords(
    cdm,
    omopTableName = c("condition_occurrence", "death"),
    recordsPerPerson = c("median", "min", "max"),
    dateRange = as.Date(c(NA, NA))
  )))
  out <- suppressWarnings(suppressMessages(summariseClinicalRecordsDS(
    cdm,
    omopTableName = c("condition_occurrence", "death"),
    recordsPerPerson = c("median", "min", "max"),
    dateRange = c(NA, NA)
  )))
  expectSameResult(out, nativeSuppressed(native, 5))
  expect_setequal(unique(out$group_level), "condition_occurrence")
})

test_that("summariseClinicalRecordsDS hides small concept counts", {
  withr::local_options(nfilter.tab = 50)
  out <- suppressMessages(summariseClinicalRecordsDS(
    gibleedCdm(),
    omopTableName = "condition_occurrence",
    conceptSummary = TRUE
  ))
  expect_gt(suppressedCounts(out), 0)
})

test_that("summariseClinicalRecordsDS passes one age group", {
  withr::local_options(nfilter.tab = 5)
  cdm <- gibleedCdm()
  ageGroup <- list(c(0, 49), old = c(50, Inf))
  native <- suppressWarnings(suppressMessages(
    OmopSketch::summariseClinicalRecords(
      cdm,
      omopTableName = "condition_occurrence",
      conceptSummary = FALSE,
      ageGroup = ageGroup
    )
  ))
  out <- suppressWarnings(suppressMessages(summariseClinicalRecordsDS(
    cdm,
    omopTableName = "condition_occurrence",
    conceptSummary = FALSE,
    ageGroup = ageGroup
  )))
  expectSameResult(out, nativeSuppressed(native, 5))
  expect_true("old" %in% out$strata_level)
})
