#' Summarise the observation period table
#'
#' Server aggregate method for `ds.summariseObservationPeriod()`. Runs
#' [OmopSketch::summariseObservationPeriod()] with its default `estimates` and
#' no `ageGroup`, and returns it through
#' [dsDarwinHelpers::applyDisclosureControl()].
#'
#' @param cdm The session's `cdm_reference`.
#' @param byOrdinal,sex,quality,missingData Single `TRUE`/`FALSE`, as in
#'   OmopSketch.
#' @param dateRange `NULL` or one string `"YYYY-MM-DD,YYYY-MM-DD"`, `NA` for an
#'   open end.
#' @return A `summarised_result`, counts below `nfilter.tab` suppressed.
#' @export
summariseObservationPeriodDS <- function(cdm,
                                         byOrdinal = TRUE,
                                         sex = FALSE,
                                         quality = TRUE,
                                         missingData = TRUE,
                                         dateRange = NULL) {
  dateRange <- dsDarwinHelpers::parseDateRange(dsDarwinHelpers::decodeVector(dateRange))
  result <- OmopSketch::summariseObservationPeriod(
    cdm,
    byOrdinal = byOrdinal,
    sex = sex,
    quality = quality,
    missingData = missingData,
    dateRange = dateRange
  )
  dsDarwinHelpers::applyDisclosureControl(result)
}
