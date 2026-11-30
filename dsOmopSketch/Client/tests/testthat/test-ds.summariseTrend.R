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
