# This code demonstration of cdm object and aggregated results

library(DSOpal)
library(dsCDMConnectorClient)
url <- Sys.getenv("OPAL_URL", "http://localhost:8880")

# Admin - opalr
o <- opalr::opal.login(
  Sys.getenv("OPAL_ADMIN_USER"), Sys.getenv("OPAL_ADMIN_PASSWORD"), url = url
)
opalr::dsadmin.set_option(o, "dsDarwin.cdm.path", "/data/delphi-100k.duckdb") # Same as profile

# Rock can answer 404 for a moment after start: retry.
for (attempt in 1:5) {
  published <- tryCatch({
    opalr::dsadmin.publish_package(o, "dsCDMConnector")
    TRUE
  }, error = function(e) {
    message("publish attempt ", attempt, " failed: ", conditionMessage(e))
    FALSE
  })
  if (published) break
  Sys.sleep(2)
}
stopifnot(published)

if (!opalr::oadmin.user_exists(o, Sys.getenv("OPAL_ANALYST_USER"))) {
  opalr::oadmin.user_add(
    o, Sys.getenv("OPAL_ANALYST_USER"),
    password = Sys.getenv("OPAL_ANALYST_PASSWORD")
  )
}
opalr::dsadmin.perm_add(
  o, Sys.getenv("OPAL_ANALYST_USER"), type = "user", permission = "use"
)

opalr::dsadmin.profile_enable(o, "default")
opalr::opal.logout(o)


# Analyst perspective
builder <- DSI::newDSLoginBuilder()
builder$append(
    server = "local", url = url, user = Sys.getenv("OPAL_ANALYST_USER"),
    password = Sys.getenv("OPAL_ANALYST_PASSWORD"), driver = "OpalDriver"
)
con <- DSI::datashield.login(builder$build())

ds.cdmFromCon(datasources = con)

# Allowed: a published aggregate method. Only the class comes back.
print(DSI::datashield.aggregate(con, quote(classDS("cdm"))))


#Not allowed: a person counts
try(DSI::datashield.aggregate(con, quote(cdm$person)))
DSI::datashield.errors()


DSI::datashield.logout(con)
