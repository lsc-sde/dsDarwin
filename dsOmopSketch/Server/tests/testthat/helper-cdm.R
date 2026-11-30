# A fresh GiBleed CDM (omock, DuckDB) per call: unit tests never share state.
gibleedCdm <- function() {
  suppressMessages(omock::mockCdmFromDataset("GiBleed", source = "duckdb"))
}

nativeSuppressed <- function(result, threshold) {
  omopgenerics::suppress(result, minCellCount = threshold)
}

suppressedCounts <- function(result) {
  sum(result$estimate_name == "count" & result$estimate_value == "-")
}

# OmopSketch row order, density_* and the last digits of means change from run
# to run, even natively: compare sorted keys, numbers with tolerance.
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
