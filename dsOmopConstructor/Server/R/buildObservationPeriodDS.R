#' Rebuild the observation period table
#'
#' Server assign method for `ds.buildObservationPeriod()`. Runs
#' [OmopConstructor::buildObservationPeriod()] on the session's cdm.
#'
#' @details OmopConstructor validates every argument; `recordsFrom` is limited
#'   to its clinical tables. `dateRange`, `recordsFrom` and a `censorAge` other
#'   than 120 select records, so they need a privacy control level that allows
#'   subsetting (`checkSubsetAllowed()`, as `subsetDS`); `collapseDays` and
#'   `persistenceDays` alone don't. The rebuilt table is written as
#'   `observation_period` in the cdm's write schema: with `cdmFromConDS` the
#'   source table is unchanged, but every cdm rebuilt in the session reads the
#'   latest build. Native errors can echo a scalar argument value.
#'
#' @param cdm The session's `cdm_reference`.
#' @param collapseDays Days between records that join them into one period.
#' @param persistenceDays Days a period runs past its last record.
#' @param dateRange `NULL` (OmopConstructor's default) or two `"YYYY-MM-DD"`
#'   strings, `NA` for an open end.
#' @param censorAge Age at which periods end.
#' @param recordsFrom `NULL` (OmopConstructor's default) or the clinical tables
#'   records are taken from.
#' @param periodTypeConceptId `period_type_concept_id` of the new rows.
#' @return The `cdm_reference` with the rebuilt `observation_period`.
#' @export
buildObservationPeriodDS <- function(cdm,
                                     collapseDays = Inf,
                                     persistenceDays = Inf,
                                     dateRange = NULL,
                                     censorAge = 120,
                                     recordsFrom = NULL,
                                     periodTypeConceptId = 32817) {
  if (!is.null(dateRange) || !is.null(recordsFrom)
    || isTRUE(censorAge != 120)) {
    dsDarwinHelpers::checkSubsetAllowed()
  }

  arguments <- list(
    cdm = cdm,
    collapseDays = collapseDays,
    persistenceDays = persistenceDays,
    dateRange = dsDarwinHelpers::parseDateRange(dateRange),
    censorAge = censorAge,
    recordsFrom = recordsFrom,
    periodTypeConceptId = periodTypeConceptId
  )
  do.call(
    OmopConstructor::buildObservationPeriod,
    Filter(Negate(is.null), arguments)
  )
}
