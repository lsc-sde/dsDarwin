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
