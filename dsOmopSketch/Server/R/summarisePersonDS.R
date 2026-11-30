#' Summarise the person table
#'
#' Server aggregate method for `ds.summarisePerson()`. Runs
#' [OmopSketch::summarisePerson()] and returns it through
#' [dsDarwinHelpers::applyDisclosureControl()].
#'
#' @param cdm The session's `cdm_reference`.
#' @return A `summarised_result`, counts below `nfilter.tab` suppressed.
#' @export
summarisePersonDS <- function(cdm) {
  dsDarwinHelpers::applyDisclosureControl(OmopSketch::summarisePerson(cdm))
}
