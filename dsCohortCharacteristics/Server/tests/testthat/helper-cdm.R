# A fresh GiBleed CDM (omock, DuckDB) with a general-population cohort per call.
gibleedCdm <- function() {
  suppressMessages({
    cdm <- omock::mockCdmFromDataset("GiBleed", source = "duckdb")
    cdm$population <- CohortConstructor::demographicsCohort(cdm, "population")
    cdm$bands <- CohortConstructor::demographicsCohort(cdm, "bands", ageRange = list(c(0, 50), c(51, 150)))
  })
  cdm
}

heronEstimates <- list(
  date = c("min", "q25", "median", "q75", "max"),
  numeric = c("min", "q25", "median", "q75", "max", "mean", "sd", "density"),
  categorical = c("count", "percentage"),
  binary = c("count", "percentage")
)

nativeSuppressed <- function(cohort, threshold, ...) {
  result <- suppressMessages(CohortCharacteristics::summariseCharacteristics(cohort, ...))
  omopgenerics::suppress(result, minCellCount = threshold)
}

# Row order, density_* and the last digits of means change from run to run:
# compare sorted keys, numbers with tolerance.
comparable <- function(result) {
  result <- result[!startsWith(result$estimate_name, "density"), ]
  keys <- setdiff(names(result), "estimate_value")
  result <- result[do.call(order, unname(as.list(result[keys]))), ]
  value <- suppressWarnings(as.numeric(result$estimate_value))
  list(keys = as.data.frame(result[keys]), value = value, text = result$estimate_value[is.na(value)])
}

expectSameResult <- function(out, native) {
  expect_s3_class(out, "summarised_result")
  expect_equal(comparable(out), comparable(native), ignore_attr = TRUE)
  expect_equal(omopgenerics::settings(out), omopgenerics::settings(native))
}
