test_that("summariseCharacteristicsDS matches CohortCharacteristics after suppression", {
  withr::local_options(nfilter.tab = 5)
  cdm <- gibleedCdm()
  native <- nativeSuppressed(cdm$population, 5, estimates = heronEstimates)
  out <- suppressMessages(summariseCharacteristicsDS(cdm, "population", estimates = heronEstimates))
  expectSameResult(out, native)
})

test_that("summariseCharacteristicsDS hides counts below the server threshold", {
  withr::local_options(nfilter.tab = 1e6)
  out <- suppressMessages(summariseCharacteristicsDS(gibleedCdm(), "population"))
  expect_false(any(out$estimate_name == "count" & out$estimate_value != "-" & out$estimate_value != "0"))
})

test_that("summariseCharacteristicsDS decodes cohortId and passes counts and demographics", {
  withr::local_options(nfilter.tab = 5)
  cdm <- gibleedCdm()
  native <- nativeSuppressed(cdm$population, 5, cohortId = 1, demographics = FALSE)
  out <- suppressMessages(summariseCharacteristicsDS(cdm, "population", cohortId = 1, demographics = FALSE))
  expectSameResult(out, native)
  expect_false(any(out$variable_name == "Age"))
})

test_that("summariseCharacteristicsDS refuses a cohort that is a CDM table", {
  withr::local_options(nfilter.tab = 5)
  expect_error(summariseCharacteristicsDS(gibleedCdm(), "person"), "cohort")
})

test_that("summariseCharacteristicsDS decodes several cohortIds", {
  withr::local_options(nfilter.tab = 5)
  cdm <- gibleedCdm()
  native <- nativeSuppressed(cdm$bands, 5, cohortId = c(1, 2))
  out <- suppressMessages(summariseCharacteristicsDS(cdm, "bands", cohortId = c(1, 2)))
  expectSameResult(out, native)
})

test_that("summariseCharacteristicsDS hides a cohortId that is not in the cohort", {
  withr::local_options(nfilter.tab = 5)
  cdm <- gibleedCdm()
  for (bad in list(987654, c(1, 987654), "abc")) {
    err <- expect_error(summariseCharacteristicsDS(cdm, "population", cohortId = bad), "cohortId")
    expect_false(grepl("987654|abc", conditionMessage(err)))
  }
})
