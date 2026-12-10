for (fn in c(
  "conceptCohort",
  "demographicsCohort",
  "renameCohort",
  "trimToDateRange"
)) {
  test_that(paste0("ds.", fn, " takes every argument of CohortConstructor::", fn), {
    darwin <- names(formals(getExportedValue("CohortConstructor", fn)))
    client <- names(formals(get(paste0("ds.", fn))))
    expect_equal(setdiff(grep("^[^.]", darwin, value = TRUE), client), character())
  })
}
