withr::local_options(
  default.datashield.privacyControlLevel = "banana",
  .local_envir = testthat::teardown_env()
)
