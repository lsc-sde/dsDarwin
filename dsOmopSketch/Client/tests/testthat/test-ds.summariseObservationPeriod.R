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
