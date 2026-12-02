test_that("buildDSCall sends symbols as symbols, values as values", {
  call <- buildDSCall("fooDS", cdm = AsSymbol("cdm"), name = "x", n = 3)
  expect_identical(call, quote(fooDS(cdm = cdm, name = "x", n = 3)))
})

test_that("AsSymbol accepts object$element", {
  expect_identical(buildDSCall("f", cohort = AsSymbol("cdm$gibleed")), quote(f(cohort = cdm$gibleed)))
})

test_that("a string with quotes and code stays one plain value", {
  call <- buildDSCall("f", x = "a'); ls(); ('")
  expect_identical(call[["x"]], "a'); ls(); ('")
  expect_length(call, 2)
})

test_that("findConnections refuses things that are not DSConnections", {
  expect_error(findConnections(list(1)), "DSConnection")
})

test_that("buildDSCall drops NULL arguments so server defaults apply", {
  expect_identical(buildDSCall("f", a = 1, b = NULL), quote(f(a = 1)))
})

test_that("assignAgeGroup makes ageGroup on the server and returns its name", {
  sent <- NULL
  local_mocked_bindings(
    ds.make = function(toAssign, newobj, datasources) {
      sent <<- list(toAssign = toAssign, newobj = newobj)
    },
    .package = "dsBaseClient"
  )
  out <- assignAgeGroup(list(young = c(0L, 1L), c(2, Inf)), datasources = list())
  expect_identical(out, AsSymbol("ageGroup"))
  expect_identical(sent$newobj, "ageGroup")
  expect_identical(sent$toAssign, "list(young = c(0, 1), c(2, Inf))")
})

test_that("assignAgeGroup wraps one pair and sends nothing for NULL", {
  sent <- NULL
  local_mocked_bindings(
    ds.make = function(toAssign, newobj, datasources) sent <<- toAssign,
    .package = "dsBaseClient"
  )
  assignAgeGroup(c(18, 64), datasources = list())
  expect_identical(sent, "list(c(18, 64))")
  sent <- NULL
  expect_null(assignAgeGroup(NULL, datasources = list()))
  expect_null(sent)
})

test_that("assignAgeGroup refuses labels Opal cannot parse", {
  local_mocked_bindings(ds.make = function(...) stop("called"), .package = "dsBaseClient")
  expect_error(
    assignAgeGroup(list("0 to 19" = c(0, 19), old = c(20, Inf)), datasources = list()),
    "0 to 19"
  )
})

mockMake <- function(env) {
  local_mocked_bindings(
    ds.make = function(toAssign, newobj, datasources) {
      env$sent <- list(toAssign = toAssign, newobj = newobj)
    },
    .package = "dsBaseClient",
    .env = parent.frame()
  )
}

test_that("assignValue sends one value inline, no ds.make", {
  env <- new.env()
  mockMake(env)
  expect_identical(assignValue("years", "interval", datasources = list()), "years")
  expect_identical(assignValue(TRUE, "sex", datasources = list()), TRUE)
  expect_identical(assignValue(2L, "cohortId", datasources = list()), 2)
  expect_identical(assignValue(as.Date("2012-01-01"), "d", datasources = list()), "2012-01-01")
  expect_null(assignValue(NULL, "x", datasources = list()))
  expect_null(env$sent)
})

test_that("assignValue makes several values on the server and returns their name", {
  env <- new.env()
  mockMake(env)
  out <- assignValue(c("drug_era", "death"), "omopTableName", datasources = list())
  expect_identical(out, AsSymbol("omopTableName"))
  expect_identical(env$sent, list(toAssign = 'c("drug_era", "death")', newobj = "omopTableName"))
})

test_that("assignValue sends dates as ISO strings and integers as doubles", {
  env <- new.env()
  mockMake(env)
  assignValue(as.Date(c("2012-01-01", NA)), "dateRange", datasources = list())
  expect_identical(env$sent$toAssign, 'c("2012-01-01", NA)')
  assignValue(1:3, "cohortId", datasources = list())
  expect_identical(env$sent$toAssign, "c(1, 2, 3)")
  assignValue(list(young = c(0L, 1L)), "ageGroup", datasources = list())
  expect_identical(env$sent$toAssign, "list(young = c(0, 1))")
})

test_that("assignValue makes a list on the server and returns its name", {
  env <- new.env()
  mockMake(env)
  out <- assignValue(list(date = c("min", "max"), binary = "count"), "estimates", datasources = list())
  expect_identical(out, AsSymbol("estimates"))
  expect_identical(env$sent$toAssign, 'list(date = c("min", "max"), binary = "count")')
})

test_that("assignValue refuses list names Opal cannot parse", {
  local_mocked_bindings(ds.make = function(...) stop("called"), .package = "dsBaseClient")
  expect_error(assignValue(list("0 to 19" = 1), "x", datasources = list()), "0 to 19")
})
