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

#' Encode a vector for an aggregate call
#'
#' Opal runs only registered methods inside a call, and `c()` is an assign
#' method, so a vector cannot reach an aggregate as `c(...)`. It goes as one
#' comma-joined string; the server decodes it with
#' `dsDarwinHelpers::decodeVector()`.
#'
#' @param x `NULL` or an atomic vector (e.g. table names, a `Date` pair).
#' @return One string, `NA` written as `"NA"`; `NULL` for `NULL`.
#' @export
encodeVector <- function(x) {
  if (is.null(x)) {
    return(NULL)
  }
  values <- as.character(x)
  if (any(grepl(",", values, fixed = TRUE))) {
    stop("Values sent to the server must not contain a comma.", call. = FALSE)
  }
  paste(values, collapse = ",")
}


#' Assign an age group on the server for an aggregate call
#'
#' Opal runs `list()` and `c()` in assign calls only, so the age group is
#' made on the server as `ageGroup` with [dsBaseClient::ds.make()] and the
#' aggregate gets its name. Bands go as doubles: R writes `c(18L, 19L)` as
#' `18:19`, and dsBase has no `:` method. Opal parses only syntactic labels
#' (`young`, `age_0_19`); unlabelled bands get OmopSketch's labels.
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
  labels <- names(ageGroup)
  bad <- labels[nzchar(labels) & make.names(labels) != labels]
  if (length(bad) > 0) {
    cli::cli_abort(c(
      "Age group labels must be syntactic R names.",
      x = "Opal cannot parse {.val {bad}}.",
      i = "Use e.g. {.code age_0_19}, or no label for OmopSketch's own."
    ))
  }
  dsBaseClient::ds.make(
    deparse1(lapply(ageGroup, as.numeric)),
    newobj = "ageGroup",
    datasources = datasources
  )
  AsSymbol("ageGroup")
}
