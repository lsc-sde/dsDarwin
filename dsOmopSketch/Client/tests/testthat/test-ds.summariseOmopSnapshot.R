test_that("ds.summariseOmopSnapshot returns the suppressed snapshot of each server", {
  out <- ds.summariseOmopSnapshot("cdm", datasources = conns)
  expectMatchesNative(out, OmopSketch::summariseOmopSnapshot(nativeCdm()))
})
