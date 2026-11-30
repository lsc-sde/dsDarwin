#' Summarise trends over time
#'
#' Server aggregate method for `ds.summariseTrend()`. Runs
#' [OmopSketch::summariseTrend()] with no `ageGroup`, and returns it through
#' [dsDarwinHelpers::applyDisclosureControl()].
#'
#' @param cdm The session's `cdm_reference`.
#' @param event,episode `NULL` or table names as one comma-joined string.
#' @param output Outputs as one comma-joined string, e.g. `"record,person"`.
#' @param interval One of OmopSketch's intervals, e.g. `"years"`.
#' @param sex,inObservation Single `TRUE`/`FALSE`, as in OmopSketch.
#' @param dateRange `NULL` or one string `"YYYY-MM-DD,YYYY-MM-DD"`, `NA` for an
#'   open end.
#' @return A `summarised_result`, counts below `nfilter.tab` suppressed.
#' @export
summariseTrendDS <- function(cdm,
                             event = NULL,
                             episode = NULL,
                             output = "record",
                             interval = "overall",
                             sex = FALSE,
                             inObservation = FALSE,
                             dateRange = NULL) {
  dateRange <- dsDarwinHelpers::parseDateRange(dsDarwinHelpers::decodeVector(dateRange))
  result <- OmopSketch::summariseTrend(
    cdm,
    event = dsDarwinHelpers::decodeVector(event),
    episode = dsDarwinHelpers::decodeVector(episode),
    output = dsDarwinHelpers::decodeVector(output),
    interval = interval,
    sex = sex,
    inObservation = inObservation,
    dateRange = dateRange
  )
  dsDarwinHelpers::applyDisclosureControl(result)
}
