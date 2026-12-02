test_that("summariseTrendDS matches OmopSketch for HERON's yearly records", {
  withr::local_options(nfilter.tab = 5)
  cdm <- gibleedCdm()
  native <- suppressMessages(OmopSketch::summariseTrend(
    cdm,
    event = c("drug_exposure", "condition_occurrence"),
    output = "record",
    interval = "years",
    inObservation = TRUE
  ))
  out <- suppressMessages(summariseTrendDS(
    cdm,
    event = c("drug_exposure", "condition_occurrence"),
    output = "record",
    interval = "years",
    inObservation = TRUE
  ))
  expectSameResult(out, nativeSuppressed(native, 5))
})

test_that("summariseTrendDS takes an episode and several outputs", {
  withr::local_options(nfilter.tab = 5)
  out <- suppressMessages(summariseTrendDS(
    gibleedCdm(),
    episode = "observation_period",
    output = c("record", "person", "person-days", "age"),
    interval = "years",
    dateRange = c(NA, NA)
  ))
  expect_s3_class(out, "summarised_result")
  expect_true(all(c("Number of records", "Number of subjects") %in% out$variable_name))
})

test_that("summariseTrendDS hides small yearly counts", {
  withr::local_options(nfilter.tab = 100)
  out <- suppressMessages(summariseTrendDS(gibleedCdm(), event = "drug_exposure", interval = "years"))
  expect_gt(suppressedCounts(out), 0)
})

test_that("summariseTrendDS passes an age group with labels and Inf", {
  withr::local_options(nfilter.tab = 5)
  cdm <- gibleedCdm()
  ageGroup <- list(young = c(0, 49), old = c(50, Inf))
  native <- suppressMessages(OmopSketch::summariseTrend(
    cdm,
    episode = "observation_period",
    interval = "years",
    ageGroup = ageGroup
  ))
  out <- suppressMessages(summariseTrendDS(
    cdm,
    episode = "observation_period",
    interval = "years",
    ageGroup = ageGroup
  ))
  expectSameResult(out, nativeSuppressed(native, 5))
  expect_true(all(c("young", "old") %in% out$strata_level))
})
