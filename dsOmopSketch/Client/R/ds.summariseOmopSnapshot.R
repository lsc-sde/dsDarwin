#' Summarise the CDM snapshot on each server
#'
#' Describes each study's OMOP CDM at once: its source, CDM and vocabulary
#' versions, number of people, and the dates its observation periods cover.
#' Runs [OmopSketch::summariseOmopSnapshot()] on each server and returns only
#' the summary.
#' @param cdm Character, name of the cdm object **on the servers**, made by
#'   `ds.cdmFromCon`.
#' @param datasources DataSHIELD connections; `NULL` uses the connections open
#'   in the session.
#' @return A named list with one `summarised_result` per server; counts below
#'   each server's disclosure threshold are suppressed.
#' @examples
#' \dontrun{
#' require("DSI")
#' require("DSOpal")
#' require("dsCDMConnectorClient")
#' require("dsOmopSketchClient")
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
#' snapshot <- ds.summariseOmopSnapshot("cdm", datasources = connections)
#' omopgenerics::bind(snapshot)
#'
#' DSI::datashield.logout(connections)
#' }
#' @export
ds.summariseOmopSnapshot <- function(cdm = "cdm", datasources = NULL) {
  wrapper <- dsDarwinHelpersClient::makeAggregateWrapper("summariseOmopSnapshotDS")
  wrapper(datasources = datasources, cdm = dsDarwinHelpersClient::AsSymbol(cdm))
}
