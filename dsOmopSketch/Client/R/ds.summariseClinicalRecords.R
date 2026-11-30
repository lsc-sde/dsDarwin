#' Summarise clinical tables on each server
#'
#' Client side of [OmopSketch::summariseClinicalRecords()], without `ageGroup`.
#' Empty tables are skipped on the server.
#'
#' @details Sends an **aggregate** request. `omopTableName`,
#'   `recordsPerPerson` and `dateRange` cross Opal as one comma-joined string
#'   each: Opal does not run `c()` inside an aggregate. Each server suppresses
#'   counts below its `nfilter.tab` before returning.
#'   Server function called: \code{summariseClinicalRecordsDS}
#'
#' @inheritParams ds.summariseObservationPeriod
#' @param omopTableName Names of the OMOP tables to summarise.
#' @param recordsPerPerson Estimates of records per person.
#' @param conceptSummary,missingData,quality,sex `TRUE` or `FALSE`, as in
#'   OmopSketch.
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
                                        dateRange = NULL,
                                        datasources = NULL) {
  wrapper <- dsDarwinHelpersClient::makeAggregateWrapper("summariseClinicalRecordsDS")
  wrapper(
    datasources = datasources,
    cdm = dsDarwinHelpersClient::AsSymbol(cdm),
    omopTableName = dsDarwinHelpersClient::encodeVector(omopTableName),
    recordsPerPerson = dsDarwinHelpersClient::encodeVector(recordsPerPerson),
    conceptSummary = conceptSummary,
    missingData = missingData,
    quality = quality,
    sex = sex,
    dateRange = dsDarwinHelpersClient::encodeVector(dateRange)
  )
}
