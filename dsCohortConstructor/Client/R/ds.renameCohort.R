#' Rename a cohort on each server
#'
#' Changes the `cohort_name` of a cohort in the server `cdm`, at every study at
#' once. Runs [CohortConstructor::renameCohort()] on each server; the cohort
#' table keeps its name and nothing comes back.
#' @param cdm Character, name of the cdm object **on the servers**, made by
#'   `ds.cdmFromCon`.
#' @param cohort Character, name of the cohort table **in the server cdm**,
#'   e.g. `"population"` made by `ds.demographicsCohort`.
#' @param newCohortName Character, the new `cohort_name`, in snake_case.
#' @param cohortId The `cohort_definition_id` to rename; `NULL` when the table
#'   holds one cohort.
#' @param datasources DataSHIELD connections; `NULL` uses the connections open
#'   in the session.
#' @return `NULL`, invisibly. Each server keeps the renamed cohort in
#'   `cdm$<cohort>`.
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
#' ds.demographicsCohort("cdm", "population",
#'                       ageRange = list(c(0, 17), c(18, 150)),
#'                       datasources = connections)
#' ds.renameCohort("cdm", "population", "adults", cohortId = 2,
#'                 datasources = connections)
#'
#' DSI::datashield.logout(connections)
#' }
#' @export
ds.renameCohort <- function(cdm = "cdm", cohort, newCohortName, cohortId = NULL, datasources = NULL) {
  wrapper <- dsDarwinHelpersClient::makeAssignWrapper("renameCohortDS")
  wrapper(
    datasources = datasources,
    newobj = cdm,
    cdm = dsDarwinHelpersClient::AsSymbol(cdm),
    cohort = cohort,
    newCohortName = newCohortName,
    cohortId = cohortId
  )
}
