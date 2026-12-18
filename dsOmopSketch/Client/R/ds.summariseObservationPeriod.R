#' Summarise the observation period table on each server
#'
#' Describes each study's observation periods at once: how many each person
#' has, how long they last and the gap to the next one, plus missing data and
#' quality checks. Runs [OmopSketch::summariseObservationPeriod()] on each
#' server and returns only the summary.
#' @inheritParams ds.summariseOmopSnapshot
#' @param estimates Character, the estimates to compute, e.g.
#'   `c("median", "q25", "q75")`.
#' @param missingData `TRUE` or `FALSE`. If `TRUE`, summarise missing values.
#' @param quality `TRUE` or `FALSE`. If `TRUE`, run basic data quality checks.
#' @param byOrdinal `TRUE` or `FALSE`. If `TRUE`, also report the 1st, 2nd, ...
#'   observation period separately.
#' @param sex `TRUE` or `FALSE`. If `TRUE`, stratify the results by sex.
#' @param ageGroup Age bands to stratify by, e.g.
#'   `list(child = c(0, 17), adult = c(18, Inf))`; `NULL` for none.
#' @param dateRange Two dates, as `Date` or `"YYYY-MM-DD"`, `NA` for an open
#'   end; `NULL` for no restriction.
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
#' periods <- ds.summariseObservationPeriod(
#'   "cdm",
#'   estimates = c("median", "q25", "q75"),
#'   sex = TRUE,
#'   ageGroup = list(child = c(0, 17), adult = c(18, Inf)),
#'   datasources = connections
#' )
#' omopgenerics::bind(periods)
#'
#' DSI::datashield.logout(connections)
#' }
#' @export
ds.summariseObservationPeriod <- function(cdm = "cdm",
                                          estimates = c(
                                            "mean", "sd", "min", "q05", "q25",
                                            "median", "q75", "q95", "max", "density"
                                          ),
                                          missingData = TRUE,
                                          quality = TRUE,
                                          byOrdinal = TRUE,
                                          sex = FALSE,
                                          ageGroup = NULL,
                                          dateRange = NULL,
                                          datasources = NULL) {
  wrapper <- dsDarwinHelpersClient::makeAggregateWrapper("summariseObservationPeriodDS")
  wrapper(
    datasources = datasources,
    cdm = dsDarwinHelpersClient::AsSymbol(cdm),
    estimates = dsDarwinHelpersClient::assignValue(estimates, "estimates", datasources),
    byOrdinal = byOrdinal,
    sex = sex,
    ageGroup = dsDarwinHelpersClient::assignAgeGroup(ageGroup, datasources),
    quality = quality,
    missingData = missingData,
    dateRange = dsDarwinHelpersClient::assignValue(dateRange, "dateRange", datasources)
  )
}
