#' Summarise the observation period table on each server
#'
#' Client side of [OmopSketch::summariseObservationPeriod()].
#'
#' @details Sends an **aggregate** request; each server suppresses counts below
#'   its `nfilter.tab`. Vectors and `ageGroup` are made on the server first
#'   ([dsDarwinHelpersClient::assignValue()]) and passed by name.
#'   Server function called: \code{summariseObservationPeriodDS}
#'
#' @inheritParams ds.summariseOmopSnapshot
#' @param missingData,quality,byOrdinal,sex `TRUE` or `FALSE`, as in OmopSketch.
#' @param estimates Estimates to compute, as in OmopSketch.
#' @param ageGroup `NULL` or an age group, e.g.
#'   `list(c(0, 17), old = c(18, Inf))`.
#' @param dateRange `NULL`, or two dates (`Date` or `"YYYY-MM-DD"`), `NA` for an
#'   open end.
#' @return A list with one `summarised_result` per server.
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
