test_that("nfilterTab reads nfilter.tab first", {
  withr::local_options(nfilter.tab = 5, default.nfilter.tab = 3)
  expect_equal(nfilterTab(), 5)
})

test_that("nfilterTab falls back to default.nfilter.tab", {
  withr::local_options(nfilter.tab = NULL, default.nfilter.tab = 3)
  expect_equal(nfilterTab(), 3)
})

test_that("nfilterTab fails closed when no threshold is set", {
  withr::local_options(nfilter.tab = NULL, default.nfilter.tab = NULL)
  expect_error(nfilterTab(), "threshold")
})

test_that("applyDisclosureControl hides counts between 0 and the threshold", {
  withr::local_options(nfilter.tab = 5)
  counts <- data.frame(number_records = c(0L, 2L, 10L), number_subjects = c(0L, 2L, 7L))
  out <- applyDisclosureControl(counts)
  expect_identical(out$number_records, c(0L, NA, 10L))
  expect_identical(out$number_subjects, c(0L, NA, 7L))
})

test_that("applyDisclosureControl hides any count-like numeric column, keeps the rest", {
  withr::local_options(nfilter.tab = 5)
  counts <- data.frame(cohort_definition_id = 1:2, n_subjects = c(2, 9), Record_Count = c(3L, 0L), label = "a")
  out <- applyDisclosureControl(counts)
  expect_identical(out$cohort_definition_id, 1:2)
  expect_identical(out$n_subjects, c(NA, 9))
  expect_identical(out$Record_Count, c(NA, 0L))
})

test_that("applyDisclosureControl suppresses a summarised_result with nfilter.tab, linked estimates too", {
  withr::local_options(nfilter.tab = 5)
  result <- omopgenerics::newSummarisedResult(
    data.frame(
      result_id = 1L, cdm_name = "mock", group_name = "cohort_name", group_level = c("a", "a", "b", "b"),
      strata_name = "overall", strata_level = "overall",
      variable_name = c("number subjects", "age", "number subjects", "age"), variable_level = NA_character_,
      estimate_name = c("count", "mean", "count", "mean"), estimate_type = c("integer", "numeric", "integer", "numeric"),
      estimate_value = c("3", "40", "50", "41"), additional_name = "overall", additional_level = "overall"
    ),
    settings = data.frame(result_id = 1L, result_type = "test", package_name = "test", package_version = "1")
  )
  out <- applyDisclosureControl(result)
  expect_identical(out$estimate_value, c("-", "-", "50", "41"))
  expect_equal(omopgenerics::settings(out)$min_cell_count, "5")
})

test_that("applyDisclosureControl refuses anything that is not a table", {
  withr::local_options(nfilter.tab = 5)
  expect_error(applyDisclosureControl(c(n = 2)), "summarised_result")
})

test_that("nfilterTab fails closed on a malformed threshold", {
  for (bad in list(NA, "", "abc", c(3, 10), 0)) {
    withr::local_options(nfilter.tab = bad)
    expect_error(nfilterTab(), "threshold")
  }
})

test_that("nfilterTab accepts a threshold set as a string, as Opal options are", {
  withr::local_options(nfilter.tab = "5")
  expect_equal(nfilterTab(), 5)
})

test_that("checkCohortTarget accepts a new or cohort name, refuses a non-cdm or a CDM table", {
  cdm <- structure(
    list(person = data.frame(), old = structure(data.frame(), class = c("cohort_table", "data.frame"))),
    class = "cdm_reference"
  )
  expect_silent(checkCohortTarget(cdm, "new"))
  expect_silent(checkCohortTarget(cdm, "old"))
  expect_error(checkCohortTarget(cdm, "person"), "CDM table")
  expect_error(checkCohortTarget(unclass(cdm), "new"), "cdm_reference")
})

test_that("parseDateRange turns two ISO strings or NA into Dates", {
  expect_identical(parseDateRange(c("2012-01-01", NA)), as.Date(c("2012-01-01", NA)))
  expect_identical(parseDateRange(c(NA, NA)), as.Date(c(NA, NA)))
  expect_null(parseDateRange(NULL))
})

test_that("parseDateRange refuses malformed ranges", {
  expect_error(parseDateRange(c("01/01/2019", NA)), "YYYY-MM-DD")
  expect_error(parseDateRange("2019-01-01"), "dateRange")
  expect_error(parseDateRange(c("2012-01-01", "2015-13-01")), "YYYY-MM-DD")
})

test_that("checkSubsetAllowed passes at the levels dsBase allows subsetting", {
  for (level in c("banana", "carrot", "permissive")) {
    withr::local_options(datashield.privacyControlLevel = level)
    expect_invisible(checkSubsetAllowed())
  }
})

test_that("checkSubsetAllowed falls back to default.datashield.privacyControlLevel", {
  withr::local_options(datashield.privacyControlLevel = NULL, default.datashield.privacyControlLevel = "banana")
  expect_invisible(checkSubsetAllowed())
})

test_that("checkSubsetAllowed blocks stricter or unset levels", {
  for (level in c("non-permissive", "avocado")) {
    withr::local_options(datashield.privacyControlLevel = level)
    expect_error(checkSubsetAllowed(), "BLOCKED")
  }
  withr::local_options(datashield.privacyControlLevel = NULL, default.datashield.privacyControlLevel = NULL)
  expect_error(checkSubsetAllowed(), "BLOCKED")
})

test_that("checkAgeGroup accepts NULL and lists of numeric pairs, with names", {
  expect_null(checkAgeGroup(NULL))
  expect_null(checkAgeGroup(list(c(0, 17), old = c(18, Inf))))
  expect_null(checkAgeGroup(list(age = list(kids = c(0, 17)), broad = list(c(0, Inf)))))
})

test_that("checkAgeGroup refuses other objects without printing them", {
  for (bad in list(c(41.7, 42.3, 43.9), list(c(42.3, 41.7)), list("41.7"), data.frame(x = c(41.7, 42.3)))) {
    err <- tryCatch(checkAgeGroup(bad), error = conditionMessage)
    expect_match(err, "valid age group")
    expect_false(grepl("41|42|43", err))
  }
})

test_that("checkAgeGroup refuses several groups when only one is allowed", {
  several <- list(age = list(c(0, 17)), broad = list(c(0, 64)))
  expect_error(checkAgeGroup(several, multipleAgeGroup = FALSE), "valid age group")
})

test_that("checkCohortTable accepts a cohort, refuses a CDM table, a missing name or a non-cdm", {
  cdm <- structure(
    list(person = data.frame(), population = structure(data.frame(), class = c("cohort_table", "data.frame"))),
    class = "cdm_reference"
  )
  expect_silent(checkCohortTable(cdm, "population"))
  expect_error(checkCohortTable(cdm, "person"), "cohort")
  expect_error(checkCohortTable(cdm, "nope"), "cohort")
  expect_error(checkCohortTable(cdm, c("a", "b")), "cohort")
  expect_error(checkCohortTable(unclass(cdm), "population"), "cdm_reference")
})

test_that("checkCohortTable checks cohortId against the cohort's settings, without echoing it", {
  cohort <- structure(
    data.frame(),
    class = c("cohort_table", "data.frame"),
    cohort_set = data.frame(cohort_definition_id = c(1L, 2L), cohort_name = c("a", "b"))
  )
  cdm <- structure(list(bands = cohort), class = "cdm_reference")
  expect_silent(checkCohortTable(cdm, "bands", cohortId = c(1, 2)))
  for (bad in list(987654, c(1, 987654), "abc")) {
    err <- expect_error(checkCohortTable(cdm, "bands", cohortId = bad), "cohortId")
    expect_false(grepl("987654|abc", conditionMessage(err)))
  }
})
