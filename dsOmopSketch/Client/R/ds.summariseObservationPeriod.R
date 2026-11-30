#' Summarise the observation period table on each server
#'
#' Client side of [OmopSketch::summariseObservationPeriod()], with its default
#' `estimates` and without `ageGroup`.
#'
#' @details Sends an **aggregate** request. `dateRange` crosses Opal as one
#'   string (`"2012-01-01,NA"`): Opal does not run `c()` inside an aggregate.
#'   Each server suppresses counts below its `nfilter.tab` before returning.
#'   Server function called: \code{summariseObservationPeriodDS}
#'
#' @inheritParams ds.summariseOmopSnapshot
#' @param missingData,quality,byOrdinal,sex `TRUE` or `FALSE`, as in OmopSketch.
#' @param dateRange `NULL`, or two dates (`Date` or `"YYYY-MM-DD"`), `NA` for an
#'   open end.
#' @return A list with one `summarised_result` per server.
#' @examples
#' \dontrun{
#' # conns holds active study connections with cdm already assigned.
#' ds.summariseObservationPeriod(
#'   "cdm",
#'   dateRange = as.Date(c("2012-01-01", NA)),
#'   datasources = conns
#' )
#' }
#' @export
ds.summariseObservationPeriod <- function(cdm = "cdm",
                                          missingData = TRUE,
                                          quality = TRUE,
                                          byOrdinal = TRUE,
                                          sex = FALSE,
                                          dateRange = NULL,
                                          datasources = NULL) {
  wrapper <- dsDarwinHelpersClient::makeAggregateWrapper("summariseObservationPeriodDS")
  wrapper(
    datasources = datasources,
    cdm = dsDarwinHelpersClient::AsSymbol(cdm),
    byOrdinal = byOrdinal,
    sex = sex,
    quality = quality,
    missingData = missingData,
    dateRange = dsDarwinHelpersClient::encodeVector(dateRange)
  )
}
