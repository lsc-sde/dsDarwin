#' Summarise the characteristics of a cohort
#'
#' Server aggregate method for `ds.summariseCharacteristics()`. Runs
#' [CohortCharacteristics::summariseCharacteristics()] on `cdm[[cohort]]` and
#' returns it through [dsDarwinHelpers::applyDisclosureControl()].
#'
#' @param cdm The session's `cdm_reference`.
#' @param cohort Name of the cohort table in `cdm`.
#' @param cohortId `NULL` or cohort definition ids;
#'   ids not in the cohort stop with a message that holds no values.
#' @param counts,demographics Single `TRUE`/`FALSE`, as in CohortCharacteristics.
#' @param estimates `NULL` or a named list of estimate names, as in
#'   CohortCharacteristics. The client assigns it on the server first
#'   ([dsBaseClient::ds.make()]), so it arrives as a list.
#' @return A `summarised_result`, counts below `nfilter.tab` suppressed.
#' @export
summariseCharacteristicsDS <- function(cdm,
                                       cohort,
                                       cohortId = NULL,
                                       counts = TRUE,
                                       demographics = TRUE,
                                       estimates = NULL) {
  dsDarwinHelpers::checkCohortTable(cdm, cohort, cohortId)
  result <- CohortCharacteristics::summariseCharacteristics(
    cdm[[cohort]],
    cohortId = cohortId,
    counts = counts,
    demographics = demographics,
    estimates = if (is.null(estimates)) list() else estimates
  )
  dsDarwinHelpers::applyDisclosureControl(result)
}
