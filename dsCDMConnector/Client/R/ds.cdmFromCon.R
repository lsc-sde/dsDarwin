#' Build the OMOP CDM reference on each server
#'
#' Client side of [CDMConnector::cdmFromCon()]: each server opens its own
#' OMOP CDM and keeps the `cdm_reference` in the session. Every other dsDarwin
#' call takes this object's name as its `cdm` argument.
#'
#' @details Sends an **assign** request. The analyst passes no database, path
#'   or schema: each server's admin sets which CDM it opens (DataSHIELD option
#'   `dsDarwin.cdm.path`). Nothing comes back.
#'   Server function called: \code{cdmFromConDS}
#'
#' The option of supporting projects resourcers will be next
#' @param newobj Name for the cdm object on the servers.
#' @param datasources DataSHIELD connections; `NULL` uses the default ones.
#' @return `NULL`, invisibly
#' @export
ds.cdmFromCon <- function(newobj = "cdm", datasources = NULL) {
  wrapper <- dsDarwinHelpersClient::makeAssignWrapper("cdmFromConDS")
  wrapper(datasources = datasources, newobj = newobj)
}
