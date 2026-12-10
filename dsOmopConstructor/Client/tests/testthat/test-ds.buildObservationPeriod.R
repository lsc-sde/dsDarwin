test_that("HERON's call builds cdm_op and leaves cdm alone", {
  before <- observationPeriods(serverObject("cdm"))
  expect_null(ds.buildObservationPeriod(
    "cdm",
    newobj = "cdm_op",
    collapseDays = Inf,
    persistenceDays = 0,
    datasources = conns
  ))
  expect_equal(
    observationPeriods(serverObject("cdm_op")),
    nativeObservationPeriods(collapseDays = Inf, persistenceDays = 0)
  )
  expect_equal(observationPeriods(serverObject("cdm")), before)
})

test_that("a second call replaces cdm_op", {
  ds.buildObservationPeriod(
    "cdm",
    newobj = "cdm_op",
    collapseDays = Inf,
    persistenceDays = Inf,
    datasources = conns
  )
  ds.buildObservationPeriod(
    "cdm",
    newobj = "cdm_op",
    collapseDays = 365,
    persistenceDays = 0,
    datasources = conns
  )
  expect_equal(
    observationPeriods(serverObject("cdm_op")),
    nativeObservationPeriods(collapseDays = 365, persistenceDays = 0)
  )
})

test_that("vector arguments get through", {
  ds.buildObservationPeriod(
    "cdm",
    newobj = "cdm_op",
    dateRange = as.Date(c("2000-01-01", NA)),
    censorAge = 60,
    recordsFrom = c("condition_occurrence", "drug_exposure"),
    periodTypeConceptId = 44814724,
    datasources = conns
  )
  expect_equal(
    observationPeriods(serverObject("cdm_op")),
    nativeObservationPeriods(
      dateRange = as.Date(c("2000-01-01", NA)),
      censorAge = 60,
      recordsFrom = c("condition_occurrence", "drug_exposure"),
      periodTypeConceptId = 44814724
    )
  )
})

test_that("persistenceDays above collapseDays is a DataSHIELD error", {
  expect_error(
    ds.buildObservationPeriod(
      "cdm",
      newobj = "cdm_bad",
      collapseDays = 1,
      persistenceDays = 5,
      datasources = conns
    ),
    "DataSHIELD errors"
  )
  expect_match(unlist(DSI::datashield.errors()), "persistenceDays")
  expect_error(serverObject("cdm_bad"), "not found")
})

test_that("recordsFrom outside OmopConstructor's tables is a DataSHIELD error", {
  expect_error(
    ds.buildObservationPeriod(
      "cdm",
      newobj = "cdm_bad",
      recordsFrom = "person",
      datasources = conns
    ),
    "DataSHIELD errors"
  )
  expect_match(unlist(DSI::datashield.errors()), "recordsFrom")
  expect_error(serverObject("cdm_bad"), "not found")
})

test_that("HERON's call is not blocked on a non-permissive server", {
  strict <- strictConns()
  expect_null(ds.buildObservationPeriod(
    "cdm",
    newobj = "cdm_op",
    collapseDays = 365,
    persistenceDays = 0,
    datasources = strict
  ))
})

test_that("a vector argument is blocked on a non-permissive server", {
  strict <- strictConns()
  expect_error(
    ds.buildObservationPeriod(
      "cdm",
      newobj = "cdm_op",
      recordsFrom = c("condition_occurrence", "drug_exposure"),
      datasources = strict
    ),
    "DataSHIELD errors"
  )
  expect_match(unlist(DSI::datashield.errors()), "BLOCKED")
})

test_that("one rebuilt observation_period per session: a later build replaces it", {
  ds.buildObservationPeriod(
    "cdm",
    newobj = "cdm_a",
    collapseDays = 365,
    persistenceDays = 0,
    datasources = conns
  )
  ds.buildObservationPeriod("cdm", newobj = "cdm_b", datasources = conns)
  expect_equal(
    observationPeriods(serverObject("cdm_a")),
    nativeObservationPeriods()
  )
})
