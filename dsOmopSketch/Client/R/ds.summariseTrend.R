#' Summarise trends over time on each server
#'
#' Counts records, people, person-days, age or sex over time in each study's
#' OMOP tables at once, using only data inside observation periods. Runs
#' [OmopSketch::summariseTrend()] on each server and returns only the summary.
#' @inheritParams ds.summariseObservationPeriod
#' @param event Character, names of OMOP tables **in the server cdm** counted
#'   by start date, e.g. `"drug_exposure"`; `NULL` for none.
#' @param episode Character, names of OMOP tables **in the server cdm** counted
#'   over start to end date, e.g. `"observation_period"`; `NULL` for none.
#' @param output Character, what to count: `"record"`, `"person"`,
#'   `"person-days"`, `"age"` or `"sex"`.
#' @param interval `"overall"`, `"years"`, `"quarters"` or `"months"`.
#' @param inObservation `TRUE` or `FALSE`. If `TRUE`, stratify by whether each
#'   record falls inside an observation period.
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
#' trend <- ds.summariseTrend(
#'   "cdm",
#'   event = c("drug_exposure", "measurement"),
#'   output = c("record", "person"),
#'   interval = "years",
#'   datasources = connections
#' )
#' omopgenerics::bind(trend)
#'
#' DSI::datashield.logout(connections)
#' }
#' @export
ds.summariseTrend <- function(cdm = "cdm",
                              event = NULL,
                              episode = NULL,
                              output = "record",
                              interval = "overall",
                              ageGroup = NULL,
                              sex = FALSE,
                              inObservation = FALSE,
                              dateRange = NULL,
                              datasources = NULL) {
  wrapper <- dsDarwinHelpersClient::makeAggregateWrapper("summariseTrendDS")
  wrapper(
    datasources = datasources,
    cdm = dsDarwinHelpersClient::AsSymbol(cdm),
    event = dsDarwinHelpersClient::assignValue(event, "event", datasources),
    episode = dsDarwinHelpersClient::assignValue(episode, "episode", datasources),
    output = dsDarwinHelpersClient::assignValue(output, "output", datasources),
    interval = interval,
    ageGroup = dsDarwinHelpersClient::assignAgeGroup(ageGroup, datasources),
    sex = sex,
    inObservation = inObservation,
    dateRange = dsDarwinHelpersClient::assignValue(dateRange, "dateRange", datasources)
  )
}
