#' Summarise clinical tables
#'
#' Server aggregate method for `ds.summariseClinicalRecords()`. Runs
#' [OmopSketch::summariseClinicalRecords()] with no `ageGroup`, and returns it
#' through [dsDarwinHelpers::applyDisclosureControl()]. Empty tables are
#' skipped by OmopSketch.
#'
#' @param cdm The session's `cdm_reference`.
#' @param omopTableName Table names as one comma-joined string.
#' @param recordsPerPerson Estimates as one comma-joined string.
#' @param conceptSummary,missingData,quality,sex Single `TRUE`/`FALSE`, as in
#'   OmopSketch.
#' @param dateRange `NULL` or one string `"YYYY-MM-DD,YYYY-MM-DD"`, `NA` for an
#'   open end.
#' @return A `summarised_result`, counts below `nfilter.tab` suppressed.
#' @export
summariseClinicalRecordsDS <- function(cdm,
                                       omopTableName,
                                       recordsPerPerson = "mean,sd,median,q25,q75,min,max",
                                       conceptSummary = TRUE,
                                       missingData = TRUE,
                                       quality = TRUE,
                                       sex = FALSE,
                                       dateRange = NULL) {
  dateRange <- dsDarwinHelpers::parseDateRange(dsDarwinHelpers::decodeVector(dateRange))
  result <- OmopSketch::summariseClinicalRecords(
    cdm,
    omopTableName = dsDarwinHelpers::decodeVector(omopTableName),
    recordsPerPerson = dsDarwinHelpers::decodeVector(recordsPerPerson),
    conceptSummary = conceptSummary,
    missingData = missingData,
    quality = quality,
    sex = sex,
    dateRange = dateRange
  )
  dsDarwinHelpers::applyDisclosureControl(result)
}
