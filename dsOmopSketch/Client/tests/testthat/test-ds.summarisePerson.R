test_that("ds.summarisePerson returns the suppressed person summary of each server", {
  out <- ds.summarisePerson("cdm", datasources = conns)
  expectMatchesNative(out, suppressMessages(OmopSketch::summarisePerson(nativeCdm())))
})
