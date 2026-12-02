observationPeriods <- function(cdm) {
  cdm$observation_period |>
    dplyr::collect() |>
    dplyr::arrange(.data$person_id, .data$observation_period_start_date)
}

test_that("the default call matches OmopConstructor", {
  native <- OmopConstructor::buildObservationPeriod(gibleedCdm())
  expect_equal(
    observationPeriods(buildObservationPeriodDS(gibleedCdm())),
    observationPeriods(native)
  )
})

test_that("every argument reaches OmopConstructor", {
  native <- OmopConstructor::buildObservationPeriod(
    gibleedCdm(),
    collapseDays = 365,
    persistenceDays = 0,
    dateRange = as.Date(c("2000-01-01", NA)),
    censorAge = 60,
    recordsFrom = "condition_occurrence",
    periodTypeConceptId = 44814724
  )
  result <- buildObservationPeriodDS(
    gibleedCdm(),
    collapseDays = 365,
    persistenceDays = 0,
    dateRange = c("2000-01-01", NA),
    censorAge = 60,
    recordsFrom = "condition_occurrence",
    periodTypeConceptId = 44814724
  )
  expect_equal(observationPeriods(result), observationPeriods(native))
})

test_that("recordsFrom outside OmopConstructor's tables errors", {
  expect_error(
    buildObservationPeriodDS(gibleedCdm(), recordsFrom = "person"),
    "recordsFrom"
  )
})

test_that("a dateRange that is not two dates errors", {
  expect_error(
    buildObservationPeriodDS(gibleedCdm(), dateRange = "2000-01-01"),
    "dateRange"
  )
})

test_that("a CDM attached read-only keeps its observation_period", {
  cdm <- readOnlyGibleedCdm()
  before <- observationPeriods(cdm)
  result <- buildObservationPeriodDS(cdm, collapseDays = 365, persistenceDays = 0)
  expect_equal(
    observationPeriods(result),
    observationPeriods(OmopConstructor::buildObservationPeriod(
      gibleedCdm(),
      collapseDays = 365,
      persistenceDays = 0
    ))
  )
  expect_equal(observationPeriods(cdm), before)
})

test_that("selecting records is blocked when the admin forbids subsetting", {
  withr::local_options(datashield.privacyControlLevel = "non-permissive")
  expect_error(buildObservationPeriodDS(gibleedCdm(), censorAge = 60), "BLOCKED")
  expect_error(
    buildObservationPeriodDS(gibleedCdm(), dateRange = c("2000-01-01", NA)),
    "BLOCKED"
  )
  expect_error(
    buildObservationPeriodDS(gibleedCdm(), recordsFrom = "drug_exposure"),
    "BLOCKED"
  )
})

test_that("collapseDays and persistenceDays alone are not gated", {
  withr::local_options(datashield.privacyControlLevel = "non-permissive")
  result <- buildObservationPeriodDS(
    gibleedCdm(),
    collapseDays = 365,
    persistenceDays = 0
  )
  expect_s3_class(result, "cdm_reference")
})
