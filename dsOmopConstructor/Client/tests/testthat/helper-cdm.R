gibleedCdm <- function() {
  suppressMessages(omock::mockCdmFromDataset("GiBleed", source = "duckdb"))
}

observationPeriods <- function(cdm) {
  cdm$observation_period |>
    dplyr::collect() |>
    dplyr::arrange(.data$person_id, .data$observation_period_start_date)
}

nativeObservationPeriods <- function(...) {
  cdm <- suppressMessages(
    OmopConstructor::buildObservationPeriod(gibleedCdm(), ...)
  )
  observationPeriods(cdm)
}
