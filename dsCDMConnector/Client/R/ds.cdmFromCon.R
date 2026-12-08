#' Build the OMOP CDM reference on each server
#'
#' Client side of [CDMConnector::cdmFromCon()]: each server opens the OMOP CDM
#' behind an Opal resource and keeps the `cdm_reference` in the session. Every
#' other dsDarwin call takes this object's name as its `cdm` argument.
#'
#' @details Assigns the resource on each server as `<newobj>_resource`
#'   ([DSI::datashield.assign.resource()]), then sends an **assign** request
#'   that turns it into the `cdm`. The analyst names only the resource: its
#'   database, and who may use it, are set by each server's Opal admin.
#'   Nothing comes back.
#'   Server function called: \code{cdmFromConDS}
#'
#' @param resource Fully qualified Opal resource name, `"<project>.<resource>"`
#'   (e.g. `"dsdarwin.delphi"`); a named list gives one per server.
#' @param newobj Name for the cdm object on the servers.
#' @param datasources DataSHIELD connections; `NULL` uses the default ones.
#' @return `NULL`, invisibly
#' @examples
#' \dontrun{
#' builder <- DSI::newDSLoginBuilder()
#' builder$append(server = "study1", url = "http://localhost:8880",
#'                user = "analyst", password = "password", driver = "OpalDriver")
#' builder$append(server = "study2", url = "https://opal.example.org",
#'                user = "analyst", password = "password", driver = "OpalDriver")
#' conns <- DSI::datashield.login(builder$build())
#'
#' ds.cdmFromCon("dsdarwin.delphi", datasources = conns)
#' ds.cdmFromCon(list(study1 = "dsdarwin.delphi", study2 = "omop.cdm"),
#'               newobj = "cdm", datasources = conns)
#'
#' DSI::datashield.logout(conns)
#' }
#' @export
ds.cdmFromCon <- function(resource, newobj = "cdm", datasources = NULL) {
  conns <- dsDarwinHelpersClient::findConnections(datasources)
  resourceObj <- paste0(newobj, "_resource")
  DSI::datashield.assign.resource(conns, symbol = resourceObj, resource = resource)
  wrapper <- dsDarwinHelpersClient::makeAssignWrapper("cdmFromConDS")
  wrapper(
    datasources = conns,
    newobj = newobj,
    resource = dsDarwinHelpersClient::AsSymbol(resourceObj)
  )
}
