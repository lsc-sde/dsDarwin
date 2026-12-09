#' Summarise trends over time on each server
#'
#' Client side of [OmopSketch::summariseTrend()].
#'
#' @details Sends an **aggregate** request; each server suppresses counts below
#'   its `nfilter.tab`. Vectors and `ageGroup` are made on the server first
#'   ([dsDarwinHelpersClient::assignValue()]) and passed by name.
#'   Server function called: \code{summariseTrendDS}
#'
#' @inheritParams ds.summariseObservationPeriod
#' @param event,episode `NULL` or names of OMOP tables.
#' @param output What to count, e.g. `c("record", "person-days")`.
#' @param interval `"overall"`, `"years"`, `"quarters"` or `"months"`.
#' @param ageGroup `NULL` or an age group, e.g.
#'   `list(c(0, 17), old = c(18, Inf))`.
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
                              ageGroup = NULL,
                              sex = FALSE,
                              inObservation = FALSE,
                              dateRange = NULL,
                              datasources = NULL) {
  wrapper <- dsDarwinHelpersClient::makeAggregateWrapper("summariseTrendDS")
  wrapper(
    datasources = datasources,
    cdm = dsDarwinHelpersClient::AsSymbol(cdm),
    event = dsDarwinHelpersClient::assignValue(event, "event", datasources),
    episode = dsDarwinHelpersClient::assignValue(episode, "episode", datasources),
    output = dsDarwinHelpersClient::assignValue(output, "output", datasources),
    interval = interval,
    ageGroup = dsDarwinHelpersClient::assignAgeGroup(ageGroup, datasources),
    sex = sex,
    inObservation = inObservation,
    dateRange = dsDarwinHelpersClient::assignValue(dateRange, "dateRange", datasources)
  )
}
