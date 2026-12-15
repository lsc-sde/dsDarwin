#' Summarise cohort characteristics on each server
#'
#' Describes who is in a cohort, at every study at once: how many people and
#' records it holds, and their age, sex, observation time and time in the
#' cohort. Runs [CohortCharacteristics::summariseCharacteristics()] on each
#' server and returns only the summary, never patient rows.
#'
#' @param cdm Character, name of the cdm object **on the servers**, made by
#'   `ds.cdmFromCon`.
#' @param cohort A cohort table. Here: character, the name of a cohort table
#'   **in the server cdm**, e.g. `"population"` made by
#'   `ds.demographicsCohort`
#' @param cohortId A cohort definition id to restrict by. If `NULL`, all
#'   cohorts will be included. Several ids are first created on the servers
#'   (dsBase's `ds.make`) and passed by name; ids missing from the cohort stop
#'   with an error that holds no values.
#' @param counts `TRUE` or `FALSE`. If `TRUE`, record and person counts will be
#'   produced (`Number records`, `Number subjects`)
#' @param demographics `TRUE` or `FALSE`. If `TRUE`, patient demographics
#'   (cohort start date, cohort end date, age, sex, prior observation, and
#'   future observation) will be summarised, plus days in cohort and days to
#'   next record.
#' @param estimates Named list to change the default estimates, by variable or
#'   type, e.g. `list(numeric = c("median", "q25", "q75"))`; empty for the
#'   defaults. Names must be valid R names.
#' @param datasources DataSHIELD connections; `NULL` uses the default resourcer connection. It could be database or synthetic files duckdb.
#' @return A named list with one `summarised_result` per server: one row per
#'   cohort, variable and estimate, counts below each server's `nfilter.tab`
#'   suppressed. Combine with [omopgenerics::bind()] and show with
#'   [CohortCharacteristics::tableCharacteristics()].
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
