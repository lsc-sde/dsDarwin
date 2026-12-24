#' Create the OMOP CDM reference on each server
#'
#' Opens the OMOP CDM database at every study at once and keeps it in each
#' server session as the `cdm`, the object every other dsDarwin function works
#' on. Runs [CDMConnector::cdmFromCon()] on each server; patient records stay
#' there and nothing comes back.
#' @param resource Character, name of the Opal resource **on the servers** that
#'   points to the CDM database, as `"<project>.<resource>"`, e.g.
#'   `"dsdarwin.delphi"`. A named list gives one name per server.
#' @param newobj Character, name for the cdm object **on the servers**; pass it
#'   as `cdm` to the other functions.
#' @param datasources DataSHIELD connections; `NULL` uses the connections open
#'   in the session.
#' @return `NULL`, invisibly. Each server keeps the cdm as `newobj` and the
#'   resource as `<newobj>_resource`.
#' @examples
#' \dontrun{
#' require("DSI")
#' require("DSOpal")
#' require("dsCDMConnectorClient")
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
#'
#' # a different resource name on each server
#' ds.cdmFromCon(
#'   list(study1 = "dsdarwin.delphi", study2 = "omop.cdm", study3 = "omop.cdm"),
#'   newobj = "cdm", datasources = connections
#' )
#'
#' DSI::datashield.logout(connections)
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
