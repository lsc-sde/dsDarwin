#' Summarise the observation period table
#'
#' Server aggregate method for `ds.summariseObservationPeriod()`. Runs
#' [OmopSketch::summariseObservationPeriod()] and returns it through
#' [dsDarwinHelpers::applyDisclosureControl()].
#'
#' @param cdm The session's `cdm_reference`.
#' @param byOrdinal,sex,quality,missingData Single `TRUE`/`FALSE`, as in
#'   OmopSketch.
#' @param estimates Estimates as one comma-joined string.
#' @param ageGroup `NULL` or an age group list, as in OmopSketch. The client
#'   assigns it on the server first ([dsBaseClient::ds.make()]), so it
#'   arrives as a list; [dsDarwinHelpers::checkAgeGroup()] checks it.
#' @param dateRange `NULL` or one string `"YYYY-MM-DD,YYYY-MM-DD"`, `NA` for an
#'   open end.
#' @return A `summarised_result`, counts below `nfilter.tab` suppressed.
#' @export
summariseObservationPeriodDS <- function(cdm,
                                         estimates = "mean,sd,min,q05,q25,median,q75,q95,max,density",
                                         byOrdinal = TRUE,
                                         sex = FALSE,
                                         ageGroup = NULL,
                                         quality = TRUE,
                                         missingData = TRUE,
                                         dateRange = NULL) {
  dsDarwinHelpers::checkAgeGroup(ageGroup)
  dateRange <- dsDarwinHelpers::parseDateRange(dsDarwinHelpers::decodeVector(dateRange))
  result <- OmopSketch::summariseObservationPeriod(
    cdm,
    estimates = dsDarwinHelpers::decodeVector(estimates),
    byOrdinal = byOrdinal,
    sex = sex,
    ageGroup = ageGroup,
    quality = quality,
    missingData = missingData,
    dateRange = dateRange
  )
  dsDarwinHelpers::applyDisclosureControl(result)
}
