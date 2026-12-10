test_that("summarisePersonDS matches OmopSketch after suppression", {
  withr::local_options(nfilter.tab = 5)
  cdm <- gibleedCdm()
  native <- nativeSuppressed(suppressMessages(OmopSketch::summarisePerson(cdm)), 5)
  expectSameResult(suppressMessages(summarisePersonDS(cdm)), native)
})

test_that("summarisePersonDS hides counts below the server threshold", {
  withr::local_options(nfilter.tab = 1e6)
  out <- suppressMessages(summarisePersonDS(gibleedCdm()))
  expect_false(any(out$estimate_name == "count" & out$estimate_value != "-" & out$estimate_value != "0"))
})
