for (fn in c(
  "summarisePerson",
  "summariseTrend",
  "summariseClinicalRecords",
  "summariseObservationPeriod",
  "summariseOmopSnapshot"
)) {
  test_that(paste0(fn, "DS takes every argument of OmopSketch::", fn), {
    omop <- names(formals(getExportedValue("OmopSketch", fn)))
    server <- names(formals(get(paste0(fn, "DS"))))
    expect_equal(setdiff(omop, server), character())
  })
}
