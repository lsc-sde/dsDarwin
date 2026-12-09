test_that("ds.buildObservationPeriod takes every argument of OmopConstructor", {
  darwin <- names(formals(OmopConstructor::buildObservationPeriod))
  client <- names(formals(ds.buildObservationPeriod))
  expect_equal(setdiff(darwin, client), character())
})
