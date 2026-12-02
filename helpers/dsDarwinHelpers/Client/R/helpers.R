# Client half of every dsDarwin wrapper: ds.foo() -> make*Wrapper("fooDS") -> DSI -> Opal -> fooDS() on Rock.
#' Mark a value as a server-side object name
#'
#' Sent unquoted, so the server evaluates it (e.g. `cdm`, `cdm$gibleed`).
#'
#' @param x A single string: a server object name.
#' @return `x` with class `AsSymbol`.
#' @export
AsSymbol <- function(x) {
  structure(x, class = "AsSymbol")
}

#' Build a DataSHIELD call from a server function name and arguments
#'
#' @param fnName The server function name, e.g. `"conceptCohortDS"`.
#' @param ... Arguments: [AsSymbol()] values are sent as object names, `NULL`s
#'   are dropped (the server default applies), the rest are sent as values.
#' @return An R call, e.g. `conceptCohortDS(cdm = cdm, name = "gibleed")`.
#' @export
buildDSCall <- function(fnName, ...) {
  arguments <- lapply(Filter(Negate(is.null), list(...)), function(value) {
    if (inherits(value, "AsSymbol")) {
      return(str2lang(unclass(value)))
    }
    value
  })

  as.call(c(as.name(fnName), arguments))
}

#' Find the DataSHIELD connections to use
#'
#' @param datasources A list of `DSConnection`s, or `NULL` for the default ones.
#' @return The connections.
#' @export
findConnections <- function(datasources = NULL) {
  if (is.null(datasources)) {
    datasources <- DSI::datashield.connections_find()
  }
  datasources
}

#' Create an aggregate wrapper
#'
#' @param serverFn The server aggregate function name.
#' @return A function `(datasources, ...)`.
#' @export
makeAggregateWrapper <- function(serverFn) {
  function(datasources = NULL, ...) {
    DSI::datashield.aggregate(conns = findConnections(datasources), expr = buildDSCall(serverFn, ...))
  }
}

#' Create an assign wrapper
#'
#' @param serverFn The server assign function name.
#' @return A function `(datasources, newobj, ...)`.
#' @export
makeAssignWrapper <- function(serverFn) {
  function(datasources = NULL, newobj, ...) {
    DSI::datashield.assign.expr(
      conns = findConnections(datasources),
      symbol = newobj,
      expr = buildDSCall(serverFn, ...)
    )
    invisible(NULL)
  }
}

#' Send an argument value to the servers the dsBase way
#'
#' Opal runs `c()` and `list()` in assign calls only. One value is sent
#' inline in the call. Several values or a list are made on the servers as
#' `newobj` with [dsBaseClient::ds.make()] and the call gets their name.
#'
#' @details Dates go as `"YYYY-MM-DD"` strings and integers as doubles: R
#'   writes `1:3` as a range, and dsBase has no `:` method. A list is one
#'   level deep, its names syntactic (`young`, `age_0_19`). A `c()` runs on the server as
#'   `dsBase::vectorDS()`, which servers at the `avocado` or `non-permissive`
#'   privacy level block.
#'
#'   A value sent by name is an object name on the server, so a raw call can
#'   point it at another server object; server functions don't yet hide the
#'   DARWIN error messages that would echo it (#16).
#'
#' @param x `NULL`, an atomic vector or a list, e.g. `c("drug_era", "death")`
#'   or `list(date = c("min", "max"))`.
#' @param newobj Name of the object made on the servers, usually the
#'   argument's own name.
#' @param datasources A list of `DSConnection`s, or `NULL` for the default
#'   ones.
#' @return `x` itself for `NULL` or one value; otherwise `AsSymbol(newobj)` to
#'   pass to [buildDSCall()].
#' @export
assignValue <- function(x, newobj, datasources = NULL) {
  x <- asSendable(x)
  if (is.null(x) || (is.atomic(x) && length(x) == 1)) {
    return(x)
  }
  bad <- names(x)
  bad <- bad[nzchar(bad) & make.names(bad) != bad]
  if (length(bad) > 0) {
    cli::cli_abort(c(
      "List names must be syntactic R names.",
      x = "Opal cannot parse {.val {bad}}.",
      i = "Use e.g. {.code age_0_19}."
    ))
  }
  dsBaseClient::ds.make(
    deparse1(x),
    newobj = newobj,
    datasources = datasources
  )
  AsSymbol(newobj)
}

asSendable <- function(x) {
  if (is.list(x)) {
    return(lapply(x, asSendableVector))
  }
  asSendableVector(x)
}

asSendableVector <- function(x) {
  if (inherits(x, "Date")) {
    return(format(x, "%Y-%m-%d"))
  }
  if (is.integer(x)) {
    return(as.numeric(x))
  }
  x
}

#' Assign an age group on the server for an aggregate call
#'
#' [assignValue()] as `ageGroup`, always as a list. Unlabelled bands get
#' OmopSketch's labels.
#'
#' @param ageGroup `NULL`, one `c(lower, upper)` pair, or a list of them.
#' @param datasources A list of `DSConnection`s, or `NULL` for the default ones.
#' @return `AsSymbol("ageGroup")` to pass to [buildDSCall()]; `NULL` for `NULL`.
#' @export
assignAgeGroup <- function(ageGroup, datasources = NULL) {
  if (is.null(ageGroup)) {
    return(NULL)
  }
  if (is.numeric(ageGroup)) {
    ageGroup <- list(ageGroup)
  }
  assignValue(ageGroup, "ageGroup", datasources)
}
