#' Summarise a CDM snapshot
#'
#' Server aggregate method for `ds.summariseOmopSnapshot()`. Runs
#' [OmopSketch::summariseOmopSnapshot()] and returns it through
#' [dsDarwinHelpers::applyDisclosureControl()].
#'
#' @param cdm The session's `cdm_reference`.
#' @return A `summarised_result`, counts below `nfilter.tab` suppressed.
#' @export
summariseOmopSnapshotDS <- function(cdm) {
  dsDarwinHelpers::applyDisclosureControl(OmopSketch::summariseOmopSnapshot(cdm))
}
