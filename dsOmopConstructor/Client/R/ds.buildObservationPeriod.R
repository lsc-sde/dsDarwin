#' Rebuild the observation period table on each server
#'
#' Client side of [OmopConstructor::buildObservationPeriod()]: each server
#' rebuilds `observation_period` from its own records and stores the cdm.
#'
#' @details Sends an **assign** request; the cdm is stored under `newobj`.
#'   One rebuilt `observation_period` per session: each call replaces the
#'   table every earlier rebuilt cdm reads. `collapseDays` and
#'   `persistenceDays` run at every privacy control level; `dateRange`,
#'   `recordsFrom` and a `censorAge` other than 120 select records and are
#'   blocked at `avocado` and `non-permissive`.
#'   Server function called: \code{buildObservationPeriodDS}
#'
#' @param cdm Name of the cdm object on the servers (made by `cdmFromConDS()`).
#' @param newobj Name of the cdm stored on the servers; `cdm` replaces it.
#' @param collapseDays Days between records that join them into one period.
#' @param persistenceDays Days a period runs past its last record.
#' @param dateRange `NULL` (OmopConstructor's default) or two dates, `NA` for
#'   an open end.
#' @param censorAge Age at which periods end.
#' @param recordsFrom `NULL` (OmopConstructor's default, drug exposures and
#'   visits) or the clinical tables records are taken from.
#' @param periodTypeConceptId `period_type_concept_id` of the new rows.
#' @param datasources DataSHIELD connections; `NULL` uses the default ones.
#' @return `NULL`, invisibly. Nothing comes back from the servers.
#' @examples
#' \dontrun{
#' builder <- DSI::newDSLoginBuilder()
#' builder$append(
#'   server = "study1", url = "https://opal1.example.org",
#'   user = "analyst", password = "...", driver = "OpalDriver"
#' )
#' builder$append(
#'   server = "study2", url = "https://opal2.example.org",
#'   user = "analyst", password = "...", driver = "OpalDriver"
#' )
#' conns <- DSI::datashield.login(builder$build())
#' DSI::datashield.assign.expr(conns, "cdm", quote(cdmFromConDS()))
#' ds.buildObservationPeriod(
#'   "cdm",
#'   newobj = "cdm_op",
#'   collapseDays = 365,
#'   persistenceDays = 0,
#'   datasources = conns
#' )
#' DSI::datashield.logout(conns)
#' }
#' @export
ds.buildObservationPeriod <- function(cdm = "cdm",
                                      newobj = cdm,
                                      collapseDays = Inf,
                                      persistenceDays = Inf,
                                      dateRange = NULL,
                                      censorAge = 120,
                                      recordsFrom = NULL,
                                      periodTypeConceptId = 32817,
                                      datasources = NULL) {
  if (!is.null(dateRange)) {
    dateRange <- as.character(dateRange)
    if (all(is.na(dateRange))) {
      dateRange <- as.logical(dateRange)
    }
  }

  wrapper <- dsDarwinHelpersClient::makeAssignWrapper(
    "buildObservationPeriodDS"
  )
  wrapper(
    datasources = datasources,
    newobj = newobj,
    cdm = dsDarwinHelpersClient::AsSymbol(cdm),
    collapseDays = collapseDays,
    persistenceDays = persistenceDays,
    dateRange = dateRange,
    censorAge = censorAge,
    recordsFrom = recordsFrom,
    periodTypeConceptId = periodTypeConceptId
  )
}
