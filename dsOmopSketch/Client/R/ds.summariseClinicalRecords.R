#' Summarise clinical tables on each server
#'
#' Describes the records in each study's clinical tables at once: how many
#' records and people, records per person, the concepts used, missing data and
#' quality checks. Runs [OmopSketch::summariseClinicalRecords()] on each server
#' and returns only the summary; empty tables are skipped.
#' @inheritParams ds.summariseObservationPeriod
#' @param omopTableName Character, names of the OMOP tables **in the server
#'   cdm** to summarise, e.g. `c("condition_occurrence", "drug_exposure")`.
#' @param recordsPerPerson Character, the estimates of records per person,
#'   e.g. `c("median", "q25", "q75")`.
#' @param conceptSummary `TRUE` or `FALSE`. If `TRUE`, summarise the domains,
#'   type concepts, standard concepts and source vocabularies used.
#' @param ageGroup One set of age bands to stratify by, e.g.
#'   `list(child = c(0, 17), adult = c(18, Inf))`; `NULL` for none.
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
#' records <- ds.summariseClinicalRecords(
#'   "cdm",
#'   omopTableName = c("condition_occurrence", "drug_exposure"),
#'   recordsPerPerson = c("median", "q25", "q75"),
#'   datasources = connections
#' )
#' omopgenerics::bind(records)
#'
#' DSI::datashield.logout(connections)
#' }
#' @export
ds.summariseClinicalRecords <- function(cdm = "cdm",
                                        omopTableName,
                                        recordsPerPerson = c("mean", "sd", "median", "q25", "q75", "min", "max"),
                                        conceptSummary = TRUE,
                                        missingData = TRUE,
                                        quality = TRUE,
                                        sex = FALSE,
                                        ageGroup = NULL,
                                        dateRange = NULL,
                                        datasources = NULL) {
  wrapper <- dsDarwinHelpersClient::makeAggregateWrapper("summariseClinicalRecordsDS")
  wrapper(
    datasources = datasources,
    cdm = dsDarwinHelpersClient::AsSymbol(cdm),
    omopTableName = dsDarwinHelpersClient::assignValue(omopTableName, "omopTableName", datasources),
    recordsPerPerson = dsDarwinHelpersClient::assignValue(recordsPerPerson, "recordsPerPerson", datasources),
    conceptSummary = conceptSummary,
    missingData = missingData,
    quality = quality,
    sex = sex,
    ageGroup = dsDarwinHelpersClient::assignAgeGroup(ageGroup, datasources),
    dateRange = dsDarwinHelpersClient::assignValue(dateRange, "dateRange", datasources)
  )
}
