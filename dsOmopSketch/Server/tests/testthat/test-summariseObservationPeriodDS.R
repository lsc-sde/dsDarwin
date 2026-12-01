test_that("summariseObservationPeriodDS matches OmopSketch for HERON's arguments", {
  withr::local_options(nfilter.tab = 5)
  cdm <- gibleedCdm()
  native <- suppressMessages(OmopSketch::summariseObservationPeriod(
    cdm,
    byOrdinal = TRUE, sex = FALSE, quality = FALSE, missingData = FALSE,
    dateRange = as.Date(c("2000-01-01", NA))
  ))
  out <- suppressMessages(summariseObservationPeriodDS(
    cdm,
    byOrdinal = TRUE, sex = FALSE, quality = FALSE, missingData = FALSE,
    dateRange = "2000-01-01,NA"
  ))
  expectSameResult(out, nativeSuppressed(native, 5))
})

test_that("summariseObservationPeriodDS refuses a malformed dateRange", {
  withr::local_options(nfilter.tab = 5)
  expect_error(summariseObservationPeriodDS(gibleedCdm(), dateRange = "2000-01-01"), "dateRange")
  expect_error(summariseObservationPeriodDS(gibleedCdm(), dateRange = c("2000-01-01", NA)), "one string")
})

test_that("summariseObservationPeriodDS passes ageGroup and estimates", {
  withr::local_options(nfilter.tab = 5)
  cdm <- gibleedCdm()
  ageGroup <- list(young = c(0, 49), old = c(50, Inf))
  native <- suppressMessages(OmopSketch::summariseObservationPeriod(
    cdm,
    estimates = c("median", "min", "max"),
    quality = FALSE,
    missingData = FALSE,
    ageGroup = ageGroup
  ))
  out <- suppressMessages(summariseObservationPeriodDS(
    cdm,
    estimates = "median,min,max",
    quality = FALSE,
    missingData = FALSE,
    ageGroup = ageGroup
  ))
  expectSameResult(out, nativeSuppressed(native, 5))
  expect_true("young" %in% out$strata_level)
  expect_false("mean" %in% out$estimate_name)
})
