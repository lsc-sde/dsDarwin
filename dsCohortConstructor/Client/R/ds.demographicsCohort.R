#' Create a demographics-based cohort on each server
#'
#' Builds a cohort of everyone in observation who meets an age, sex and prior
#' observation criterion, at every study at once. Runs
#' [CohortConstructor::demographicsCohort()] on each server and adds the cohort
#' to the server `cdm`; patient records stay there and nothing comes back.
#' @param cdm Character, name of the cdm object **on the servers**, made by
#'   `ds.cdmFromCon`.
#' @param name Character, name for the new cohort table **in the server cdm**,
#'   in snake_case.
#' @param ageRange Numeric `c(lower, upper)` age range, or a list of them for
#'   one cohort per range; `NULL` for any age.
#' @param sex `"Both"`, `"Male"` or `"Female"`; `NULL` for both.
#' @param minPriorObservation Whole number of days of observation needed
#'   before entry; `NULL` for none.
#' @param datasources DataSHIELD connections; `NULL` uses the connections open
#'   in the session.
#' @return `NULL`, invisibly. Each server keeps the cohort as `cdm$<name>`.
#' @examples
#' \dontrun{
#' require("DSI")
#' require("DSOpal")
#' require("dsCDMConnectorClient")
#' require("dsCohortConstructorClient")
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
#' # one cohort per age range, women only, a year of prior observation
#' ds.demographicsCohort(
#'   "cdm", "by_age",
#'   ageRange = list(c(0, 17), c(18, 150)),
#'   sex = "Female",
#'   minPriorObservation = 365,
#'   datasources = connections
#' )
#'
#' DSI::datashield.logout(connections)
#' }
#' @export
ds.demographicsCohort <- function(cdm = "cdm", name, ageRange = NULL, sex = NULL,
                                  minPriorObservation = NULL, datasources = NULL) {
  if (is.numeric(ageRange)) {
    ageRange <- list(ageRange)
  }
  wrapper <- dsDarwinHelpersClient::makeAssignWrapper("demographicsCohortDS")
  wrapper(
    datasources = datasources,
    newobj = cdm,
    cdm = dsDarwinHelpersClient::AsSymbol(cdm),
    name = name,
    ageRange = if (!is.null(ageRange)) lapply(ageRange, as.numeric),
    sex = sex,
    minPriorObservation = minPriorObservation
  )
}
