for (fn in c(
  "summarisePerson",
  "summariseTrend",
  "summariseClinicalRecords",
  "summariseObservationPeriod",
  "summariseOmopSnapshot"
)) {
  test_that(paste0("ds.", fn, " takes every argument of OmopSketch::", fn), {
    omop <- names(formals(getExportedValue("OmopSketch", fn)))
    client <- names(formals(get(paste0("ds.", fn))))
    expect_equal(setdiff(omop, client), character())
  })
}
