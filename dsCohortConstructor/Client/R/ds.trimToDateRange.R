#' Trim a cohort to a date range on each server
#'
#' Keeps only the cohort time inside a date range, at every study at once:
#' entries are cut to fit and those wholly outside it are dropped. Runs
#' [CohortConstructor::trimToDateRange()] on each server; patient records stay
#' there and nothing comes back.
#' @param cdm Character, name of the cdm object **on the servers**, made by
#'   `ds.cdmFromCon`.
#' @param cohort Character, name of the cohort table **in the server cdm**,
#'   e.g. `"population"` made by `ds.demographicsCohort`.
#' @param dateRange Two dates, as `Date` or `"YYYY-MM-DD"`; `NA` leaves that
#'   end open.
#' @param cohortId The `cohort_definition_id`s to trim; `NULL` trims every
#'   cohort in the table.
#' @param datasources DataSHIELD connections; `NULL` uses the connections open
#'   in the session.
#' @return `NULL`, invisibly. Each server keeps the trimmed cohort in
#'   `cdm$<cohort>`.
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
#' ds.demographicsCohort("cdm", "population", ageRange = c(18, 150),
#'                       datasources = connections)
#'
#' # from 2012 onwards, no end date
#' ds.trimToDateRange(
#'   "cdm", "population",
#'   dateRange = as.Date(c("2012-01-01", NA)),
#'   datasources = connections
#' )
#'
#' DSI::datashield.logout(connections)
#' }
#' @export
ds.trimToDateRange <- function(cdm = "cdm",
                               cohort,
                               dateRange,
                               cohortId = NULL,
                               datasources = NULL) {
  dateRange <- as.character(dateRange)
  if (all(is.na(dateRange))) {
    dateRange <- as.logical(dateRange)
  }


  wrapper <- dsDarwinHelpersClient::makeAssignWrapper("trimToDateRangeDS")
  wrapper(
    datasources = datasources,
    newobj = cdm,
    cdm = dsDarwinHelpersClient::AsSymbol(cdm),
    cohort = cohort,
    dateRange = dateRange,
    cohortId = cohortId
  )
}
