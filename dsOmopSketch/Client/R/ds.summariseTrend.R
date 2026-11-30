#' Summarise trends over time on each server
#'
#' Client side of [OmopSketch::summariseTrend()], without `ageGroup`.
#'
#' @details Sends an **aggregate** request. `event`, `episode`, `output` and
#'   `dateRange` cross Opal as one comma-joined string each: Opal does not run
#'   `c()` inside an aggregate. Each server suppresses counts below its
#'   `nfilter.tab` before returning.
#'   Server function called: \code{summariseTrendDS}
#'
#' @inheritParams ds.summariseObservationPeriod
#' @param event,episode `NULL` or names of OMOP tables.
#' @param output What to count, e.g. `c("record", "person-days")`.
#' @param interval `"overall"`, `"years"`, `"quarters"` or `"months"`.
#' @param sex,inObservation `TRUE` or `FALSE`, as in OmopSketch.
#' @return A list with one `summarised_result` per server.
#' @examples
#' \dontrun{
#' # conns holds active study connections with cdm already assigned.
#' ds.summariseTrend(
#'   "cdm",
#'   event = c("drug_exposure", "measurement"),
#'   interval = "years",
#'   datasources = conns
#' )
#' }
#' @export
ds.summariseTrend <- function(cdm = "cdm",
                              event = NULL,
                              episode = NULL,
                              output = "record",
                              interval = "overall",
                              sex = FALSE,
                              inObservation = FALSE,
                              dateRange = NULL,
                              datasources = NULL) {
  wrapper <- dsDarwinHelpersClient::makeAggregateWrapper("summariseTrendDS")
  wrapper(
    datasources = datasources,
    cdm = dsDarwinHelpersClient::AsSymbol(cdm),
    event = dsDarwinHelpersClient::encodeVector(event),
    episode = dsDarwinHelpersClient::encodeVector(episode),
    output = dsDarwinHelpersClient::encodeVector(output),
    interval = interval,
    sex = sex,
    inObservation = inObservation,
    dateRange = dsDarwinHelpersClient::encodeVector(dateRange)
  )
}
