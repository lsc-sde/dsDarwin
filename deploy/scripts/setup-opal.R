# Based on the different infrastructures, this script demonstrates the setup admin and analyst users, publish packages and create a CDM resource.

# -----------------------------------------------------------
# 1. Server packages to publish
# -----------------------------------------------------------
serverPackages <- c(
  "dsCDMConnector",
  "dsCohortConstructor",
  "dsOmopSketch",
  "dsCohortCharacteristics",
  "dsOmopConstructor"
)

# -----------------------------------------------------------
# 2. Helpers: environment values and retries
# -----------------------------------------------------------
requireEnv <- function(names) {
  values <- Sys.getenv(names)
  missing <- names[!nzchar(values)]
  if (length(missing) > 0) {
    cli::cli_abort(c(
      "Opal setup needs {.envvar {missing}}.",
      i = "Copy {.file .Renviron.example} to {.file .Renviron} and fill it in."
    ))
  }
  as.list(values)
}

retry <- function(what, f, attempts = 5, wait = 2) {
  for (attempt in seq_len(attempts)) {
    result <- tryCatch(list(f()), error = function(e) {
      cli::cli_inform("{what} attempt {attempt} failed: {conditionMessage(e)}")
      NULL
    })
    if (!is.null(result)) {
      return(result[[1]])
    }
    Sys.sleep(wait)
  }
  cli::cli_abort("{what} failed after {attempts} attempts.")
}

# -----------------------------------------------------------
# 3. CDM resources: one project per study
# -----------------------------------------------------------
# Like the DataSHIELD workshop's CNSIM1..3 on one Opal: each study is a project
# with resource delphi, all on the same CDM file. Recreated so a new
# DSDARWIN_CDM_PATH takes effect.
studies <- c("study1", "study2")

addCdmResource <- function(opal, project, path, analyst) {
  if (!opalr::opal.project_exists(opal, project)) {
    opalr::opal.project_create(opal, project, title = paste("dsDarwin", project))
  }
  if (opalr::opal.resource_exists(opal, project, "delphi")) {
    opalr::opal.resource_delete(opal, project, "delphi")
  }
  opalr::opal.resource_create(
    opal,
    project,
    "delphi",
    url = paste0("duckdb://", path),
    description = "Delphi-100k OMOP CDM 5.4"
  )
  opalr::opal.resource_perm_add(
    opal,
    project,
    "delphi",
    analyst,
    permission = "view"
  )
}

# -----------------------------------------------------------
# 4. Analyst user
# -----------------------------------------------------------
addAnalyst <- function(opal, user, password) {
  if (!opalr::oadmin.user_exists(opal, user)) {
    opalr::oadmin.user_add(opal, user, password = password)
  }
  opalr::dsadmin.perm_add(opal, user, type = "user", permission = "use")
}

# -----------------------------------------------------------
# 5. Opal setup
# -----------------------------------------------------------
setupOpal <- function() {
  if (!nzchar(Sys.getenv("OPAL_ADMIN_USER"))) {
    cli::cli_inform(
      "{.envvar OPAL_ADMIN_USER} not set: skipping Opal setup."
    )
    return(invisible(FALSE))
  }
  env <- requireEnv(c(
    "OPAL_ADMIN_USER",
    "OPAL_ADMIN_PASSWORD",
    "OPAL_ANALYST_USER",
    "OPAL_ANALYST_PASSWORD"
  ))
  url <- Sys.getenv("OPAL_URL", "http://localhost:8880")
  cdmPath <- Sys.getenv("DSDARWIN_CDM_PATH", "/data/delphi-100k.duckdb")

  # Opal takes a minute or two to start; Rock can answer 404 just after it starts.
  opal <- retry("Opal login", attempts = 90, function() {
    opalr::opal.login(env$OPAL_ADMIN_USER, env$OPAL_ADMIN_PASSWORD, url = url)
  })
  on.exit(opalr::opal.logout(opal))

  opalr::dsadmin.set_option(opal, "nfilter.tab", "5")
  retry("Publish", function() {
    for (package in serverPackages) {
      opalr::dsadmin.publish_package(opal, package)
    }
  })
  addAnalyst(opal, env$OPAL_ANALYST_USER, env$OPAL_ANALYST_PASSWORD)
  #Add the CDM resources for each study
  for (study in studies) {
    addCdmResource(opal, study, cdmPath, env$OPAL_ANALYST_USER)
  }
  opalr::dsadmin.profile_enable(opal, "default")

  cli::cli_inform(c(
    v = "Opal at {.url {url}} set up for {.val {env$OPAL_ANALYST_USER}}."
  ))
  invisible(TRUE)
}

setupOpal()
