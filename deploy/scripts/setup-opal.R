# Sets up an Opal for the dsDarwin examples from environment values (see.Renviron.example)

serverPackages <- c(
  "dsCDMConnector",
  "dsCohortConstructor",
  "dsOmopSketch",
  "dsCohortCharacteristics",
  "dsOmopConstructor"
)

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

# Rock can answer 404 for a moment after it starts.
publishPackages <- function(opal, packages, attempts = 5) {
  for (attempt in seq_len(attempts)) {
    published <- tryCatch(
      {
        for (package in packages) {
          opalr::dsadmin.publish_package(opal, package)
        }
        TRUE
      },
      error = function(e) {
        cli::cli_inform(
          "Publish attempt {attempt} failed: {conditionMessage(e)}"
        )
        FALSE
      }
    )
    if (published) {
      return(invisible(TRUE))
    }
    Sys.sleep(2)
  }
  cli::cli_abort(
    "Could not publish {.pkg {packages}} after {attempts} attempts."
  )
}

addAnalyst <- function(opal, user, password) {
  if (!opalr::oadmin.user_exists(opal, user)) {
    opalr::oadmin.user_add(opal, user, password = password)
  }
  opalr::dsadmin.perm_add(opal, user, type = "user", permission = "use")
}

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

  opal <- opalr::opal.login(
    env$OPAL_ADMIN_USER,
    env$OPAL_ADMIN_PASSWORD,
    url = url
  )
  on.exit(opalr::opal.logout(opal))

  opalr::dsadmin.set_option(opal, "dsDarwin.cdm.path", cdmPath)
  opalr::dsadmin.set_option(opal, "nfilter.tab", "5")
  publishPackages(opal, serverPackages)
  addAnalyst(opal, env$OPAL_ANALYST_USER, env$OPAL_ANALYST_PASSWORD)
  opalr::dsadmin.profile_enable(opal, "default")

  cli::cli_inform(c(
    v = "Opal at {.url {url}} set up for {.val {env$OPAL_ANALYST_USER}}."
  ))
  invisible(TRUE)
}

setupOpal()
