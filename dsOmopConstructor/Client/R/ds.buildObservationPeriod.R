#' Rebuild the observation period table on each server
#'
#' Rebuilds `observation_period` from each study's own records, at every study
#' at once. Runs [OmopConstructor::buildObservationPeriod()] on each server;
#' patient records stay there and nothing comes back.
#' @details Each call replaces the table that every cdm rebuilt earlier in the
#'   session reads. `dateRange`, `recordsFrom` and a `censorAge` other than 120
#'   select records, so servers at the `avocado` or `non-permissive` privacy
#'   level block them.
#' @param cdm Character, name of the cdm object **on the servers**, made by
#'   `ds.cdmFromCon`.
#' @param newobj Character, name for the rebuilt cdm **on the servers**; by
#'   default it replaces `cdm`.
#' @param collapseDays Number of days between records that joins them into one
#'   period.
#' @param persistenceDays Number of days a period runs past its last record.
#' @param dateRange Two dates, `NA` for an open end; `NULL` for the
#'   OmopConstructor default.
#' @param censorAge Age at which periods end.
#' @param recordsFrom Character, names of the clinical tables **in the server
#'   cdm** to take records from; `NULL` for the OmopConstructor default, drug
#'   exposures and visits.
#' @param periodTypeConceptId The `period_type_concept_id` of the new rows.
#' @param datasources DataSHIELD connections; `NULL` uses the connections open
#'   in the session.
#' @return `NULL`, invisibly. Each server keeps the rebuilt cdm as `newobj`.
#' @examples
#' \dontrun{
#' require("DSI")
#' require("DSOpal")
#' require("dsCDMConnectorClient")
#' require("dsOmopConstructorClient")
#'
#' builder <- DSI::newDSLoginBuilder()
#' builder$append(server = "study1", url = "http://localhost:8880",
#'                user = "analyst", password = "password",
#'                driver = "OpalDriver")
#' builder$append(server = "study2", url = "https://opal2.example.org",
#'                user = "analyst", password = "password",
#'                driver = "OpalDriver")
#' builder$append(server = "study3", url = "https://opal3.example.org",
#'                user = "analyst", password = "password",
#'                driver = "OpalDriver")
#' connections <- DSI::datashield.login(builder$build())
#'
#' ds.cdmFromCon("dsdarwin.delphi", datasources = connections)
#' ds.buildObservationPeriod("cdm", newobj = "cdm_op",
#'                           collapseDays = 365, persistenceDays = 0,
#'                           datasources = connections)
#'
#' DSI::datashield.logout(connections)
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
