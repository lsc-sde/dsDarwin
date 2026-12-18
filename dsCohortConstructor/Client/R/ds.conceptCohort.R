#' Create a concept-based cohort on each server
#'
#' Builds a cohort of everyone with a record of one OMOP concept, at every
#' study at once. Runs [CohortConstructor::conceptCohort()] on each server and
#' adds the cohort to the server `cdm`; patient records stay there and nothing
#' comes back.
#' @param cdm Character, name of the cdm object **on the servers**, made by
#'   `ds.cdmFromCon`.
#' @param conceptSet Named list with one concept id, e.g.
#'   `list(gi_bleed = 192671)`; the name becomes the `cohort_name`.
#' @param name Character, name for the new cohort table **in the server cdm**,
#'   in snake_case.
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
#' ds.conceptCohort("cdm", list(gi_bleed = 192671), "gibleed",
#'                  datasources = connections)
#'
#' DSI::datashield.logout(connections)
#' }
#' @export
ds.conceptCohort <- function(cdm = "cdm", conceptSet, name, datasources = NULL) {
  wrapper <- dsDarwinHelpersClient::makeAssignWrapper("conceptCohortDS")
  wrapper(
    datasources = datasources,
    newobj = cdm,
    cdm = dsDarwinHelpersClient::AsSymbol(cdm),
    conceptName = names(conceptSet),
    conceptId = conceptSet[[1]], #For now only one
    name = name
  )
}
