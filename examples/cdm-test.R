# The session's cdm through DataSHIELD, analyst side: built on the server,
# only aggregates come back. The server is set up by its admin (locally: tilt up
# runs deploy/scripts/setup-opal.R).
# Run from the repo root: Rscript examples/cdm-test.R

library(DSOpal)
library(dsCDMConnectorClient)

# Two studies on one Opal, as in the DataSHIELD workshop: one login per study.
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

# Allowed: a published aggregate method. Only the class comes back, per study.
print(DSI::datashield.aggregate(conns, quote(classDS("cdm"))))

# One study only.
print(DSI::datashield.aggregate(conns["study1"], quote(classDS("cdm"))))

# Not allowed: the person table's rows.
try(DSI::datashield.aggregate(conns, quote(cdm$person)), silent = TRUE)
print(DSI::datashield.errors())

DSI::datashield.logout(conns)
