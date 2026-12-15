#' Summarise cohort characteristics on each server
#'
#' Runs [CohortCharacteristics::summariseCharacteristics()] on a cohort held in
#' each server's cdm and returns the disclosure-checked results.
#'
#' @details Sends an **aggregate** request. Several `cohortId`s and a non-empty
#'   `estimates` list are first created on the servers with dsBase's `ds.make`
#'   and passed by name, as Opal cannot parse them inline. Each server
#'   suppresses counts below its `nfilter.tab` before returning.
#'   Server function called: \code{summariseCharacteristicsDS}
#'
#' @param cdm Character, name of the cdm object **on the servers** (made by
#'   `ds.cdmFromCon`).
#' @param cohort Character, name of a cohort table **in the server cdm**, e.g.
#'   `"population"`.
#' @param cohortId `NULL` for every cohort, or integer cohort definition ids.
#' @param counts,demographics Logical, whether to add record and subject counts
#'   and demographics, as in CohortCharacteristics.
#' @param estimates Named list of estimates per variable type, e.g.
#'   `list(numeric = c("median", "q25", "q75"))`; empty for the defaults.
#' @param datasources DataSHIELD connections; `NULL` uses the default ones.
#' @return A named list with one `summarised_result` per server, counts below
#'   each server's `nfilter.tab` suppressed. Combine with
#'   [omopgenerics::bind()].
#' @examples
#' \dontrun{
#' require("DSI")
#' require("DSOpal")
#' require("dsCDMConnectorClient")
#' require("dsCohortConstructorClient")
#' require("dsCohortCharacteristicsClient")
#'
#' builder <- DSI::newDSLoginBuilder()
#' builder$append(server = "study1", url = "http://localhost:8880",
#'                user = "analyst", password = "password", driver = "OpalDriver")
#' builder$append(server = "study2", url = "https://opal2.example.org",
#'                user = "analyst", password = "password", driver = "OpalDriver")
#' builder$append(server = "study3", url = "https://opal3.example.org",
#'                user = "analyst", password = "password", driver = "OpalDriver")
#' connections <- DSI::datashield.login(builder$build())
#'
#' ds.cdmFromCon("dsdarwin.delphi", datasources = connections)
#' ds.demographicsCohort("cdm", "population", ageRange = c(18, 150),
#'                       datasources = connections)
#'
#' chars <- ds.summariseCharacteristics(
#'   "cdm", "population",
#'   estimates = list(numeric = c("median", "q25", "q75")),
#'   datasources = connections
#' )
#' omopgenerics::bind(chars)
#'
#' DSI::datashield.logout(connections)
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
