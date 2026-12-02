#' Summarise clinical tables on each server
#'
#' Client side of [OmopSketch::summariseClinicalRecords()].
#' Empty tables are skipped on the server.
#'
#' @details Sends an **aggregate** request; each server suppresses counts below
#'   its `nfilter.tab`. Vectors and `ageGroup` are made on the server first
#'   ([dsDarwinHelpersClient::assignValue()]) and passed by name.
#'   Server function called: \code{summariseClinicalRecordsDS}
#'
#' @inheritParams ds.summariseObservationPeriod
#' @param omopTableName Names of the OMOP tables to summarise.
#' @param recordsPerPerson Estimates of records per person.
#' @param conceptSummary,missingData,quality,sex `TRUE` or `FALSE`, as in
#'   OmopSketch.
#' @param ageGroup `NULL` or one age group, e.g.
#'   `list(c(0, 17), old = c(18, Inf))`.
#' @return A list with one `summarised_result` per server.
#' @examples
#' \dontrun{
#' # conns holds active study connections with cdm already assigned.
#' ds.summariseClinicalRecords(
#'   "cdm",
#'   omopTableName = c("condition_occurrence", "drug_exposure"),
#'   recordsPerPerson = c("median", "q25", "q75"),
#'   datasources = conns
#' )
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
