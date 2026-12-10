test_that("summariseOmopSnapshotDS matches OmopSketch after suppression", {
  withr::local_options(nfilter.tab = 5)
  cdm <- gibleedCdm()
  native <- nativeSuppressed(OmopSketch::summariseOmopSnapshot(cdm), 5)
  expectSameResult(summariseOmopSnapshotDS(cdm), native)
})

test_that("summariseOmopSnapshotDS stops without a threshold", {
  withr::local_options(nfilter.tab = NULL, default.nfilter.tab = NULL)
  expect_error(summariseOmopSnapshotDS(gibleedCdm()), "threshold")
})
