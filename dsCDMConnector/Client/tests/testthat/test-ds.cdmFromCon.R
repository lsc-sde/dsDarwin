test_that("ds.cdmFromCon leaves a cdm_reference on the server", {
  expect_null(ds.cdmFromCon("gibleed", datasources = conns))
  expect_s3_class(serverObject("cdm"), "cdm_reference")
})

test_that("ds.cdmFromCon names the server object with newobj", {
  ds.cdmFromCon("gibleed", newobj = "cdm2", datasources = conns)
  expect_s3_class(serverObject("cdm2"), "cdm_reference")
})
