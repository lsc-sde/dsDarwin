#' Summarise the characteristics of a cohort on each server
#'
#' Client side of [CohortCharacteristics::summariseCharacteristics()].
#'
#' @details Sends an **aggregate** request; each server suppresses counts below
#'   its `nfilter.tab`. `estimates` and several `cohortId`s are made on the
#'   servers first ([dsDarwinHelpersClient::assignValue()]) and passed by
#'   name. Server function called: \code{summariseCharacteristicsDS}
#'
#' @param cdm Name of the cdm object on the servers (made by `cdmFromConDS()`).
#' @param cohort Name of a cohort table in the server cdm, e.g. `"population"`.
#' @param cohortId `NULL` (every cohort) or cohort definition ids.
#' @param counts,demographics `TRUE` or `FALSE`, as in CohortCharacteristics.
#' @param estimates Named list of estimates per variable type, e.g.
#'   `list(numeric = c("median", "q25", "q75"))`; empty for the defaults.
#' @param datasources DataSHIELD connections; `NULL` uses the default ones.
#' @return A list with one `summarised_result` per server.
#' @examples
#' \dontrun{
#' # conns holds active study connections with cdm assigned and a
#' # "population" cohort built (ds.demographicsCohort()).
#' chars <- ds.summariseCharacteristics(
#'   "cdm", "population",
#'   estimates = list(numeric = c("median", "q25", "q75")),
#'   datasources = conns
#' )
#' omopgenerics::bind(unname(chars))
#' }
#' @export
ds.summariseCharacteristics <- function(cdm = "cdm",
                                        cohort,
                                        cohortId = NULL,
                                        counts = TRUE,
                                        demographics = TRUE,
                                        estimates = list(),
                                        datasources = NULL) {
  wrapper <- dsDarwinHelpersClient::makeAggregateWrapper("summariseCharacteristicsDS")
  wrapper(
    datasources = datasources,
    cdm = dsDarwinHelpersClient::AsSymbol(cdm),
    cohort = cohort,
    cohortId = dsDarwinHelpersClient::assignValue(cohortId, "cohortId", datasources),
    counts = counts,
    demographics = demographics,
    estimates = if (length(estimates) > 0) {
      dsDarwinHelpersClient::assignValue(estimates, "estimates", datasources)
    }
  )
}
