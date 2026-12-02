# Server helpers called from inside the dsDarwin *DS functions (no inst/DATASHIELD of their own).
#' Disclosure threshold for counts
#'
#' Reads the admin's threshold through [dsBase::listDisclosureSettingsDS()]:
#' `nfilter.tab`, falling back to `default.nfilter.tab` (ADR-0005). With
#' neither set it stops: no result leaves the server without a threshold.
#'
#' @return The threshold, a single number.
#' @export
nfilterTab <- function() {
  option <- dsBase::listDisclosureSettingsDS()$nfilter.tab
  if (is.null(option)) {
    cli::cli_abort(c(
      "No disclosure threshold set.",
      i = "Set {.code nfilter.tab} in the Opal DataSHIELD profile."
    ))
  }
  threshold <- suppressWarnings(as.numeric(option))
  if (length(threshold) != 1 || is.na(threshold) || threshold < 1) {
    cli::cli_abort(c(
      "Malformed disclosure threshold {.code nfilter.tab}.",
      x = "Got {.val {option}}; need a single number of at least 1."
    ))
  }
  threshold
}

#' Check the admin's privacy control level allows subsetting
#'
#' For server functions that select people or records into a server object
#' (cohort builders and filters). Same levels as the dsBase subsetting methods
#' (`subsetDS`): `permissive`, `banana`, `carrot` (ADR-0005). Reads
#' `datashield.privacyControlLevel`, falling back to
#' `default.datashield.privacyControlLevel`; unset blocks.
#'
#' @return `NULL`, invisibly; stops with dsBase's `BLOCKED` error otherwise.
#' @export
checkSubsetAllowed <- function() {
  dsBase::checkPermissivePrivacyControlLevel(c("permissive", "banana", "carrot"))
}

#' Check a cohort to summarise
#'
#' `cdm` must be a `cdm_reference`, `cdm[[cohort]]` an existing
#' `cohort_table`, and every `cohortId` one of its cohort definition ids.
#' Messages name the argument only, never values or table contents.
#'
#' @param cdm The session's `cdm_reference`.
#' @param cohort Name of the cohort table in `cdm`.
#' @param cohortId `NULL` or cohort definition ids to check.
#' @return `NULL`, invisibly; stops otherwise.
#' @export
checkCohortTable <- function(cdm, cohort, cohortId = NULL) {
  if (!inherits(cdm, "cdm_reference")) {
    cli::cli_abort(c(
      "{.arg cdm} must be a {.cls cdm_reference}.",
      x = "You supplied {.cls {class(cdm)}}."
    ))
  }
  if (!is.character(cohort) || length(cohort) != 1 || !cohort %in% names(cdm) ||
        !inherits(cdm[[cohort]], "cohort_table")) {
    cli::cli_abort(c(
      "{.arg cohort} must name a cohort table in the cdm.",
      i = "Build it first, e.g. with {.fn ds.demographicsCohort}."
    ))
  }
  if (is.null(cohortId)) {
    return(invisible(NULL))
  }
  ids <- omopgenerics::settings(cdm[[cohort]])$cohort_definition_id
  if (!all(cohortId %in% ids)) {
    cli::cli_abort(
      "{.arg cohortId} must be ids of cohorts in {.arg cohort}.",
      call = NULL
    )
  }
  invisible(NULL)
}

#' Apply disclosure control to an aggregate result
#'
#' The threshold is always [nfilterTab()]. A `summarised_result` goes through
#' [omopgenerics::suppress()], which also hides estimates linked to a
#' suppressed count. In any other data frame, numeric columns whose name
#' matches `count`, `n_records`, `n_subjects` or `number` have counts above 0
#' and below the threshold set to `NA`, per cell, so one small cohort does not
#' hide the others. Anything else stops.
#' Need to be used for cohortCharacteristics 
#' @param result A `summarised_result` or a data frame of counts.
#' @return `result` with small counts suppressed.
#' @export
applyDisclosureControl <- function(result) {
  threshold <- nfilterTab()
  if (inherits(result, "summarised_result")) {
    return(omopgenerics::suppress(result, minCellCount = threshold))
  }
  if (!is.data.frame(result)) {
    cli::cli_abort(c(
      "Disclosure control needs a {.cls summarised_result} or a data frame.",
      x = "Got {.cls {class(result)}}."
    ))
  }
  countCols <- grep("count|n_records|n_subjects|number", names(result), value = TRUE, ignore.case = TRUE)
  for (col in countCols) {
    x <- result[[col]]
    if (is.numeric(x)) {
      x[x > 0 & x < threshold] <- NA
      result[[col]] <- x
    }
  }
  result
}

#' Check an age group without echoing it
#'
#' Runs [omopgenerics::validateAgeGroupArgument()], replacing its error with
#' one that holds no values: an analyst can point `ageGroup` at a server
#' object.
#'
#' @param ageGroup The age group argument, as it reached the server.
#' @param multipleAgeGroup As in omopgenerics.
#' @return `NULL`, invisibly; stops otherwise.
#' @export
checkAgeGroup <- function(ageGroup, multipleAgeGroup = TRUE) {
  tryCatch(
    omopgenerics::validateAgeGroupArgument(
      ageGroup,
      multipleAgeGroup = multipleAgeGroup
    ),
    error = function(e) {
      cli::cli_abort(
        c(
          "{.arg ageGroup} is not a valid age group.",
          i = "Use a list of non-overlapping {.code c(lower, upper)} pairs."
        ),
        call = NULL
      )
    }
  )
  invisible(NULL)
}

#' Parse a date range sent as ISO strings
#'
#' @param dateRange `NULL`, or two `"YYYY-MM-DD"` strings, `NA` for an open end.
#' @return A `Date` pair, or `NULL`.
#' @export
parseDateRange <- function(dateRange) {
  if (is.null(dateRange)) {
    return(NULL)
  }
  dates <- as.Date(as.character(dateRange), format = "%Y-%m-%d")
  if (length(dates) != 2 || any(is.na(dates) & !is.na(dateRange))) {
    cli::cli_abort(
      "{.arg dateRange} must be two {.code YYYY-MM-DD} dates or {.code NA}."
    )
  }
  dates
}
