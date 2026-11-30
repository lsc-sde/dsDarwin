#' Summarise the CDM snapshot on each server
#'
#' Client side of [OmopSketch::summariseOmopSnapshot()].
#'
#' @details Sends an **aggregate** request. Each server suppresses counts below
#'   its `nfilter.tab` before returning.
#'   Server function called: \code{summariseOmopSnapshotDS}
#'
#' @param cdm Name of the cdm object on the servers (made by `cdmFromConDS()`).
#' @param datasources DataSHIELD connections; `NULL` uses the default ones.
#' @return A list with one `summarised_result` per server.
#' @examples
#' \dontrun{
#' # conns holds active study connections with cdm already assigned.
#' snapshot <- ds.summariseOmopSnapshot("cdm", datasources = conns)
#' omopgenerics::bind(unname(snapshot))
#' }
#' @export
ds.summariseOmopSnapshot <- function(cdm = "cdm", datasources = NULL) {
  wrapper <- dsDarwinHelpersClient::makeAggregateWrapper("summariseOmopSnapshotDS")
  wrapper(datasources = datasources, cdm = dsDarwinHelpersClient::AsSymbol(cdm))
}
