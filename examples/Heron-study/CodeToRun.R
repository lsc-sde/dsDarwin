# HERON-UK Characterisation through DataSHIELD: HERON's
# CharacterisationCode/CodeToRun.R, analyst side.
# Run from any directory: Rscript path/to/examples/Heron-study/CodeToRun.R
# Build order of the ds.* functions still missing:
# spec/iteration-plans/iteration-9-heron-study-plan.md
#
# Run by the analyst: OPAL_URL and OPAL_ANALYST_* come from .Renviron (see
# .Renviron.example). Each server's admin sets it up first (locally:
# tilt up runs deploy/scripts/setup-opal.R):
#   - server packages published: dsCDMConnector, dsCohortConstructor,
#     dsOmopSketch, dsCohortCharacteristics, dsOmopConstructor
#   - the CDM as Opal resources study1.delphi and study2.delphi (one project
#     per study, duckdb:///..., ADR-0003), viewable by the analyst
#   - the analyst user
# Server session objects:
#   cdm_resource    the resource client for <study>.delphi
#   cdm             cdm_reference: CDM opened read-only, cohorts written to a
#                   per-session scratch DuckDB
#   cdm$population  cohort_table built by ds.demographicsCohort
#   cdm_op          cdm with a rebuilt observation_period (step 9)
# What comes back: one summarised_result per server and aggregate, bound here
# and exported.

library(DSOpal)
library(dsCDMConnectorClient)
library(dsCohortConstructorClient)
library(dsOmopSketchClient)
library(dsCohortCharacteristicsClient)
library(dsOmopConstructorClient)

scriptFile <- c(
  unlist(lapply(sys.frames(), function(f) f$ofile)),
  sub("^--file=", "", grep("^--file=", commandArgs(), value = TRUE))
)
studyDir <- if (length(scriptFile) > 0) {
  dirname(normalizePath(scriptFile[1]))
} else if (file.exists("RunCharacterisation.R")) {
  "."
} else {
  file.path("examples", "Heron-study")
}

# HERON's dbName, con, cdmSchema, writeSchema and prefix are set by each
# server's admin; cdm_name comes back in the results.
url <- Sys.getenv("OPAL_URL", "http://localhost:8880")
builder <- DSI::newDSLoginBuilder()
builder$append(
  server = "study1",
  url = url,
  user = Sys.getenv("OPAL_ANALYST_USER"),
  password = Sys.getenv("OPAL_ANALYST_PASSWORD"),
  driver = "OpalDriver"
)
builder$append(
  server = "study2",
  url = url,
  user = Sys.getenv("OPAL_ANALYST_USER"),
  password = Sys.getenv("OPAL_ANALYST_PASSWORD"),
  driver = "OpalDriver"
)
conns <- DSI::datashield.login(builder$build())

ds.cdmFromCon(
  list(study1 = "study1.delphi", study2 = "study2.delphi"),
  datasources = conns
)

# Applied again at export; each server has already suppressed with its own
# threshold (#16).
minCellCount <- 5

# HERON: as.Date(c("2012-01-01", NA)). Delphi-100k has no data after 2011.
dateRange <- as.Date(c(NA, NA))

runCharacterisation <- TRUE
runOmopConstructor <- TRUE


#Clean up after running the characterisation so no R stale sessions
tryCatch(
  source(file.path(studyDir, "RunCharacterisation.R")),
  finally = DSI::datashield.logout(conns)
)
