personCount <- function(cdm) {
  dplyr::pull(dplyr::tally(cdm$person))
}

test_that("cdmFromConDS returns a cdm_reference with the CDM tables", {
  withr::local_options(dsDarwin.cdm.path = gibleedDuckdbFile())

  cdm <- cdmFromConDS()

  expect_s3_class(cdm, "cdm_reference")
  expect_gt(personCount(cdm), 0)
})

test_that("cdmFromConDS attaches the CDM read-only and writes to main", {
  withr::local_options(dsDarwin.cdm.path = gibleedDuckdbFile())

  con <- attr(omopgenerics::cdmSource(cdmFromConDS()), "dbcon")

  expect_error(
    DBI::dbExecute(con, "CREATE TABLE cdm.main.x AS SELECT 1 AS a"),
    "read-only"
  )
  expect_no_error(DBI::dbExecute(con, "CREATE TABLE main.x AS SELECT 1 AS a"))
})

test_that("cdmFromConDS write schema holds no CDM tables", {
  withr::local_options(dsDarwin.cdm.path = gibleedDuckdbFile())

  expect_length(omopgenerics::listSourceTables(cdmFromConDS()), 0)
})

test_that("two sessions open the same CDM file at once", {
  withr::local_options(dsDarwin.cdm.path = gibleedDuckdbFile())

  first <- cdmFromConDS()
  second <- cdmFromConDS()

  expect_identical(personCount(first), personCount(second))
})
