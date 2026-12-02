#' Summarise the person table on each server
#'
#' Client side of [OmopSketch::summarisePerson()].
#'
#' @details Sends an **aggregate** request. Each server suppresses counts below
#'   its `nfilter.tab` before returning.
#'   Server function called: \code{summarisePersonDS}
#'
#' @inheritParams ds.summariseOmopSnapshot
#' @return A list with one `summarised_result` per server.
#' @examples
#' \dontrun{
#' # conns holds active study connections with cdm already assigned.
#' person <- ds.summarisePerson("cdm", datasources = conns)
#' }
#' @export
ds.summarisePerson <- function(cdm = "cdm", datasources = NULL) {
  wrapper <- dsDarwinHelpersClient::makeAggregateWrapper("summarisePersonDS")
  wrapper(datasources = datasources, cdm = dsDarwinHelpersClient::AsSymbol(cdm))
}
