# HERON's CharacterisationCode/scripts/functions.R as client-side
# compositions of ds.* calls. Each ds.* aggregate returns one
# summarised_result per server; bindServers() makes it one.
# `NOT DEVELOPED [step N]`: the intended call, commented out until its pair
# exists. Order and blockers:
# spec/iteration-plans/iteration-9-heron-study-plan.md

bindServers <- function(x) {
  if (is.null(x)) {
    return(NULL)
  }
  omopgenerics::bind(unname(x))
}

addObservationPeriodName <- function(x, name) {
  if (is.null(x)) {
    return(NULL)
  }
  set <- omopgenerics::settings(x = x) |>
    dplyr::mutate(name_observation_period = .env$name)
  omopgenerics::newSummarisedResult(x = x, settings = set)
}

# HERON's summariseImdRecords() collect()s observation rows: that code moves
# inside the server function, only the summarised_result comes back.
summariseImdRecords <- function(cdm, datasources) {
  # NOT DEVELOPED [step 10] ds.summariseImdRecords -> summariseImdRecordsDS
  #   (package open, aggregate). Blocked on: package home (ADR candidate);
  #   a CDM with IMD records to test (Delphi has none).
  # bindServers(ds.summariseImdRecords(
  #   cdm = cdm,
  #   conceptId = 35812882,
  #   datasources = datasources
  # ))
  NULL
}

summariseCustomObservationPeriod <- function(cdm,
                                             collapseDays,
                                             persistenceDays,
                                             dateRange,
                                             name,
                                             datasources) {
  omopgenerics::logMessage(paste0("Building observation period ", name))
  # NOT DEVELOPED [step 9] ds.buildObservationPeriod -> buildObservationPeriodDS
  #   (dsOmopConstructor, assign). Stored as `cdm_op` so `cdm` keeps the
  #   original observation_period. Inf is no blocker: an assign takes it as
  #   is (tested on Opal 2026-12-01). Needs the dsOmopConstructor pair.
  # ds.buildObservationPeriod(
  #   cdm = cdm,
  #   newobj = "cdm_op",
  #   collapseDays = collapseDays,
  #   persistenceDays = persistenceDays,
  #   datasources = datasources
  # )
  res1 <- NULL
  res2 <- NULL

  omopgenerics::logMessage(paste0(
    "Summarise observation period table: ", name
  ))
  # [step 6] ds.summariseObservationPeriod is developed; waits for `cdm_op`
  #   (step 9).
  # res1 <- bindServers(ds.summariseObservationPeriod(
  #   cdm = "cdm_op",
  #   byOrdinal = TRUE,
  #   sex = FALSE,
  #   dateRange = dateRange,
  #   quality = FALSE,
  #   missingData = FALSE,
  #   datasources = datasources
  # ))

  omopgenerics::logMessage(paste0(
    "Summarise trends of observation period: ", name
  ))
  # [step 8] ds.summariseTrend is developed; waits for `cdm_op` (step 9).
  # res2 <- bindServers(ds.summariseTrend(
  #   cdm = "cdm_op",
  #   sex = FALSE,
  #   episode = "observation_period",
  #   interval = "years",
  #   output = c("record", "person", "person-days", "age"),
  #   dateRange = dateRange,
  #   datasources = datasources
  # ))

  result <- Filter(Negate(is.null), list(
    addObservationPeriodName(res1, name),
    addObservationPeriodName(res2, name)
  ))
  if (length(result) == 0) {
    return(NULL)
  }
  omopgenerics::bind(result)
}

# Not ported: HERON's isTableEmpty() loop (OmopSketch skips empty tables on
# the server; the clinical records step reports them), dropSourceTable()
# (session tables vanish at logout), listSourceTables().
databaseCharacteristics <- function(cdm,
                                    omopTableName,
                                    sex,
                                    ageGroup,
                                    interval,
                                    inObservation,
                                    dateRange,
                                    datasources) {
  omopgenerics::validateAgeGroupArgument(ageGroup, multipleAgeGroup = FALSE)

  startTime <- Sys.time()
  result <- list()

  cli::cli_inform(paste(cli::symbol$arrow_right, "Getting cdm snapshot"))
  # [step 1] dsOmopSketch aggregate.
  result$snapshot <- bindServers(ds.summariseOmopSnapshot(
    cdm = cdm,
    datasources = datasources
  ))

  cli::cli_inform(paste(
    cli::symbol$arrow_right, "Getting population characteristics"
  ))
  sexCohort <- if (sex) "Both"
  # NOT DEVELOPED: with ageGroup HERON binds the general population and one
  #   cohort per age range (omopgenerics::bind) into `population`. Only
  #   step 5 reads them, so the general population is enough for now.
  ds.demographicsCohort(
    cdm = cdm,
    name = "population",
    sex = sexCohort,
    datasources = datasources
  )

  # [step 3] replaces HERON's settings() + newCohortTable(cohortSetRef = set).
  ds.renameCohort(
    cdm = cdm,
    cohort = "population",
    newCohortName = "general_population",
    datasources = datasources
  )

  # [step 4] Dates cross Opal as "YYYY-MM-DD" strings.
  ds.trimToDateRange(
    cdm = cdm,
    cohort = "population",
    dateRange = dateRange %||% c(NA, NA),
    datasources = datasources
  )

  # NOT DEVELOPED ds.addSexQuery -> addSexQueryDS (dsPatientProfiles,
  #   assign). Only reached with sex = TRUE; adds the sex column used by
  #   step 5.
  # if (sex) {
  #   ds.addSexQuery(cohort = paste0(cdm, "$population"), datasources = datasources)
  # }

  # NOT DEVELOPED [step 5] ds.summariseCharacteristics ->
  #   summariseCharacteristicsDS (dsCohortCharacteristics, aggregate).
  #   The `estimates` list can likely go like ageGroup (assigned first with
  #   ds.make; untested). Blocked on: suppression of quantiles, min/max and
  #   density estimates (#16).
  # result$populationCharacteristics <- bindServers(
  #   ds.summariseCharacteristics(
  #     cohort = paste0(cdm, "$population"),
  #     estimates = list(
  #       date = c("min", "q25", "median", "q75", "max"),
  #       numeric = c(
  #         "min", "q25", "median", "q75", "max", "mean", "sd", "density"
  #       ),
  #       categorical = c("count", "percentage"),
  #       binary = c("count", "percentage")
  #     ),
  #     datasources = datasources
  #   )
  # )

  cli::cli_inform(paste(cli::symbol$arrow_right, "Summarising person table"))
  # [step 2] dsOmopSketch aggregate.
  result$person <- bindServers(ds.summarisePerson(
    cdm = cdm,
    datasources = datasources
  ))

  cli::cli_inform(paste(
    cli::symbol$arrow_right, "Summarising clinical records"
  ))
  # [step 7] Vectors cross Opal as one comma-joined string; OmopSketch
  # skips empty tables, so the tables missing from the result are the empty
  # ones (HERON's isTableEmpty() message).
  clinicalRecords <- ds.summariseClinicalRecords(
    cdm = cdm,
    omopTableName = omopTableName,
    recordsPerPerson = c("median", "q25", "q75", "min", "max"),
    sex = FALSE,
    dateRange = dateRange,
    conceptSummary = TRUE,
    missingData = TRUE,
    datasources = datasources
  )

  #Essentially isEmptyTable() function 
  for (server in names(clinicalRecords)) {
    covered <- intersect(omopTableName, clinicalRecords[[server]]$group_level)
    cli::cli_inform("{server}: the characterisation will focus on the following OMOP tables: {covered}")
  }
  result$clinicalRecords <- bindServers(clinicalRecords)

  cli::cli_inform(paste(
    cli::symbol$arrow_right, "Summarising observation period"
  ))
  # [step 6] dsOmopSketch aggregate. ageGroup goes as given: the labels
  #   validation adds ("0 to 19") cannot cross Opal.
  result$observationPeriod <- bindServers(ds.summariseObservationPeriod(
    cdm = cdm,
    sex = sex,
    ageGroup = ageGroup,
    dateRange = dateRange,
    datasources = datasources
  ))

  cli::cli_inform(paste(
    cli::symbol$arrow_right, "Summarising observation period trends"
  ))
  # [step 8] dsOmopSketch aggregate.
  result$trend <- bindServers(ds.summariseTrend(
    cdm = cdm,
    episode = "observation_period",
    event = "observation_period",
    output = "person-days",
    interval = interval,
    sex = FALSE,
    dateRange = dateRange,
    inObservation = inObservation,
    datasources = datasources
  ))

  cli::cli_inform(paste(
    cli::symbol$arrow_right, "Summarising clinical records trends"
  ))
  # [step 8] OmopSketch skips empty tables.
  result$clinical_trend <- bindServers(ds.summariseTrend(
    cdm = cdm,
    event = omopTableName,
    output = "record",
    interval = interval,
    sex = FALSE,
    dateRange = dateRange,
    inObservation = inObservation,
    datasources = datasources
  ))

  dur <- abs(as.numeric(Sys.time() - startTime, units = "secs"))
  cli::cli_inform(paste(
    cli::symbol$smiley, "Database characterisation finished. Code ran in",
    floor(dur / 60), "min and", dur %% 60 %/% 1, "sec"
  ))

  if (length(result) == 0) {
    return(NULL)
  }
  omopgenerics::bind(result)
}
