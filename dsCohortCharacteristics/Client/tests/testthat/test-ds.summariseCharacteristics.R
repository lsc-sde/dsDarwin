test_that("ds.summariseCharacteristics sends HERON's estimates", {
  out <- ds.summariseCharacteristics("cdm", "population", estimates = heronEstimates, datasources = conns)
  native <- suppressMessages(
    CohortCharacteristics::summariseCharacteristics(nativeCdm()$population, estimates = heronEstimates)
  )
  expectMatchesNative(out, native)
})

test_that("ds.summariseCharacteristics sends cohortId and skips empty estimates", {
  out <- ds.summariseCharacteristics("cdm", "population", cohortId = 1, datasources = conns)
  native <- suppressMessages(
    CohortCharacteristics::summariseCharacteristics(nativeCdm()$population, cohortId = 1)
  )
  expectMatchesNative(out, native)
})

test_that("ds.summariseCharacteristics hides estimates that are not a list", {
  call <- quote(summariseCharacteristicsDS(cdm = cdm, cohort = "population", estimates = cdm))
  expect_error(DSI::datashield.aggregate(conns, call), "DataSHIELD errors")
  expect_match(DSI::datashield.errors()$study1, "estimates")
})

test_that("ds.summariseCharacteristics sends several cohortIds", {
  out <- ds.summariseCharacteristics("cdm", "bands", cohortId = c(1, 2), datasources = conns)
  native <- suppressMessages(
    CohortCharacteristics::summariseCharacteristics(nativeCdm()$bands, cohortId = c(1, 2))
  )
  expectMatchesNative(out, native)
})
