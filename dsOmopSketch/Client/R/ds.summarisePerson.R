#' Summarise the person table on each server
#'
#' Describes the people in each study's OMOP CDM at once: how many there are,
#' how many have no observation period, and their sex, race, ethnicity, date
#' of birth, location, provider and care site. Runs
#' [OmopSketch::summarisePerson()] on each server and returns only the summary.
#' @inheritParams ds.summariseOmopSnapshot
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
#' person <- ds.summarisePerson("cdm", datasources = connections)
#' omopgenerics::bind(person)
#'
#' DSI::datashield.logout(connections)
#' }
#' @export
ds.summarisePerson <- function(cdm = "cdm", datasources = NULL) {
  wrapper <- dsDarwinHelpersClient::makeAggregateWrapper("summarisePersonDS")
  wrapper(datasources = datasources, cdm = dsDarwinHelpersClient::AsSymbol(cdm))
}
