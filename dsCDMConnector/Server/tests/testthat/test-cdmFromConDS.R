personCount <- function(cdm) {
  dplyr::pull(dplyr::tally(cdm$person))
}

test_that("cdmFromConDS returns a cdm_reference with the CDM tables", {
  cdm <- cdmFromConDS(gibleedResource())

  expect_s3_class(cdm, "cdm_reference")
  expect_gt(personCount(cdm), 0)
})

test_that("cdmFromConDS keeps the CDM read-only and writes to scratch", {
  con <- attr(omopgenerics::cdmSource(cdmFromConDS(gibleedResource())), "dbcon")

  expect_error(
    DBI::dbExecute(con, "CREATE TABLE main.x AS SELECT 1 AS a"),
    "read-only"
  )
  expect_no_error(DBI::dbExecute(con, "CREATE TABLE scratch.main.x AS SELECT 1 AS a"))
})

test_that("cdmFromConDS write schema holds no CDM tables", {
  expect_length(omopgenerics::listSourceTables(cdmFromConDS(gibleedResource())), 0)
})

test_that("cdmFromConDS builds a cohort", {
  cdm <- cdmFromConDS(gibleedResource())

  cdm$gibleed <- CohortConstructor::conceptCohort(cdm, list(gibleed = 192671L), name = "gibleed")

  expect_gt(dplyr::pull(dplyr::tally(cdm$gibleed)), 0)
})

test_that("cdmFromConDS runs twice on one resource", {
  resource <- gibleedResource()

  first <- cdmFromConDS(resource)
  second <- cdmFromConDS(resource)

  expect_identical(personCount(first), personCount(second))
})

test_that("two sessions open the same CDM file at once", {
  path <- gibleedDuckdbFile()

  first <- cdmFromConDS(gibleedResource(path))
  second <- cdmFromConDS(gibleedResource(path))

  expect_identical(personCount(first), personCount(second))
})

test_that("cdmFromConDS refuses anything but a database resource", {
  expect_error(cdmFromConDS(data.frame(a = 1)), "must be a database resource")
})

test_that("cdmFromConDS refuses a database it has no write schema for", {
  con <- DBI::dbConnect(duckdb::duckdb())
  withr::defer(DBI::dbDisconnect(con, shutdown = TRUE))
  attr(con, "dbms") <- "postgresql"

  expect_error(cdmFromConDS(fakeResource(con)), "not supported yet")
})
