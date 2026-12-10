test_that("ds.summariseObservationPeriod sends a Date range through an aggregate call", {
  out <- ds.summariseObservationPeriod(
    "cdm",
    quality = FALSE,
    missingData = FALSE,
    dateRange = as.Date(c("2000-01-01", NA)),
    datasources = conns
  )
  native <- suppressMessages(OmopSketch::summariseObservationPeriod(
    nativeCdm(),
    quality = FALSE,
    missingData = FALSE,
    dateRange = as.Date(c("2000-01-01", NA))
  ))
  expectMatchesNative(out, native)
})

test_that("ds.summariseObservationPeriod sends ageGroup and estimates", {
  ageGroup <- list(young = c(0L, 1L), c(2, 49), c(50, Inf))
  estimates <- c("median", "min", "max")
  out <- ds.summariseObservationPeriod(
    "cdm",
    estimates = estimates,
    quality = FALSE,
    missingData = FALSE,
    ageGroup = ageGroup,
    datasources = conns
  )
  native <- suppressMessages(OmopSketch::summariseObservationPeriod(
    nativeCdm(),
    estimates = estimates,
    quality = FALSE,
    missingData = FALSE,
    ageGroup = ageGroup
  ))
  expectMatchesNative(out, native)
  expect_true("young" %in% out$study1$strata_level)
})

test_that("ds.summariseObservationPeriod hides an ageGroup that is not one", {
  call <- quote(summariseObservationPeriodDS(cdm = cdm, ageGroup = cdm))
  expect_error(DSI::datashield.aggregate(conns, call), "DataSHIELD errors")
  expect_match(DSI::datashield.errors()$study1, "valid age group")
})
