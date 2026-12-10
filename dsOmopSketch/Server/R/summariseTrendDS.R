#' Summarise trends over time
#'
#' Server aggregate method for `ds.summariseTrend()`. Runs
#' [OmopSketch::summariseTrend()] and returns it through
#' [dsDarwinHelpers::applyDisclosureControl()].
#'
#' @param cdm The session's `cdm_reference`.
#' @param event,episode `NULL` or table names, a character vector.
#' @param output Outputs, e.g. `c("record", "person")`.
#' @param interval One of OmopSketch's intervals, e.g. `"years"`.
#' @param ageGroup `NULL` or an age group list, as in OmopSketch. The client
#'   assigns it on the server first ([dsBaseClient::ds.make()]), so it
#'   arrives as a list; [dsDarwinHelpers::checkAgeGroup()] checks it.
#' @param sex,inObservation Single `TRUE`/`FALSE`, as in OmopSketch.
#' @param dateRange `NULL` or two `"YYYY-MM-DD"` strings, `NA` for an
#'   open end.
#' @return A `summarised_result`, counts below `nfilter.tab` suppressed.
#' @export
summariseTrendDS <- function(cdm,
                             event = NULL,
                             episode = NULL,
                             output = "record",
                             interval = "overall",
                             ageGroup = NULL,
                             sex = FALSE,
                             inObservation = FALSE,
                             dateRange = NULL) {
  dsDarwinHelpers::checkAgeGroup(ageGroup)
  dateRange <- dsDarwinHelpers::parseDateRange(dateRange)
  result <- OmopSketch::summariseTrend(
    cdm,
    event = event,
    episode = episode,
    output = output,
    interval = interval,
    ageGroup = ageGroup,
    sex = sex,
    inObservation = inObservation,
    dateRange = dateRange
  )
  dsDarwinHelpers::applyDisclosureControl(result)
}
