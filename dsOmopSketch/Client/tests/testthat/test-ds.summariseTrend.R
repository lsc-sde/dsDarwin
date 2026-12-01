test_that("ds.summariseTrend returns HERON's yearly observation period trend", {
  outputs <- c("record", "person", "person-days", "age")
  out <- ds.summariseTrend(
    "cdm",
    episode = "observation_period",
    output = outputs,
    interval = "years",
    dateRange = as.Date(c(NA, NA)),
    datasources = conns
  )
  native <- suppressMessages(OmopSketch::summariseTrend(
    nativeCdm(),
    episode = "observation_period",
    output = outputs,
    interval = "years"
  ))
  expectMatchesNative(out, native)
})

test_that("ds.summariseTrend sends an age group with labels and Inf", {
  ageGroup <- list(young = c(0, 49), old = c(50, Inf))
  out <- ds.summariseTrend(
    "cdm",
    episode = "observation_period",
    interval = "years",
    ageGroup = ageGroup,
    datasources = conns
  )
  native <- suppressMessages(OmopSketch::summariseTrend(
    nativeCdm(),
    episode = "observation_period",
    interval = "years",
    ageGroup = ageGroup
  ))
  expectMatchesNative(out, native)
  expect_true(all(c("young", "old") %in% out$study1$strata_level))
})
