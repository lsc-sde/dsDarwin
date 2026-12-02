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

test_that("encodeVector joins values into one string Opal accepts in an aggregate", {
  expect_identical(encodeVector(c("a", "b")), "a,b")
  expect_identical(encodeVector(as.Date(c("2012-01-01", NA))), "2012-01-01,NA")
  expect_null(encodeVector(NULL))
})

test_that("encodeVector refuses values that contain a comma", {
  expect_error(encodeVector(c("a,b", "c")), "comma")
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
