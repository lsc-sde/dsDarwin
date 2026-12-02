# dsOmopConstructor `buildObservationPeriod` Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A DataSHIELD assign pair `ds.buildObservationPeriod` → `buildObservationPeriodDS` wrapping
`OmopConstructor::buildObservationPeriod()`, so HERON step 9 runs through Opal.

**Architecture:** New `dsOmopConstructor/` folder with `Server/` (package `dsOmopConstructor`) and `Client/`
(package `dsOmopConstructorClient`), shaped exactly like `dsCohortConstructor/` (`renameCohortDS` / `ds.renameCohort`).
Client builds the call with `dsDarwinHelpersClient::makeAssignWrapper()`; `NULL` arguments are dropped by
`buildDSCall()` so the server's (= OmopConstructor's) default applies.

**Tech Stack:** R, OmopConstructor 0.3.0, omopgenerics, dsDarwinHelpers(Client), DSI, DSLite, testthat 3, omock GiBleed.

**Spec:** [iteration-15-omop-constructor-design.md](iteration-15-omop-constructor-design.md)

## Global Constraints

- File names without prefix: `buildObservationPeriodDS.R`, `ds.buildObservationPeriod.R`, `test-buildObservationPeriodDS.R`, `test-ds.buildObservationPeriod.R` (user preference over ADR-0004).
- Copy `DESCRIPTION` fields (Authors@R, License, Roxygen, edition, Depends R >= 4.1.0) from the `dsCohortConstructor` packages.
- No privacy-level gate (`checkSubsetAllowed()` not called); no argument checks beyond `parseDateRange()`: OmopConstructor validates.
- Minimal code comments; roxygen per the `roxygen-docs` skill (name the server function called, example with `cdmFromConDS()`).
- No commits: the user reviews and commits.
- Unit tests on GiBleed only.

## Review Focus

- `dateRange = c("2000-01-01", NA)` (open end): must pass and match native → Task 1 and Task 2 tests.
- `persistenceDays > collapseDays`: native error reaches the analyst as a DataSHIELD error, not a crash → Task 2 test.
- `recordsFrom = "person"` (not an allowed table): error, nothing assigned → Task 1 and Task 2 tests.
- Calling twice with `newobj = "cdm_op"` (HERON loops 7 variants): second call replaces the first, `cdm` untouched → Task 2 test.
- `non-permissive` server with the HERON call (scalars only): not blocked → Task 2 test.

---

### Task 1: Server package `dsOmopConstructor`

**Files:**
- Create: `dsOmopConstructor/Server/DESCRIPTION` (Imports: `dsDarwinHelpers`, `OmopConstructor`; Suggests: `dplyr`, `omock`, `omopgenerics`, `testthat (>= 3.0.0)`)
- Create: `dsOmopConstructor/Server/inst/DATASHIELD` (`AssignMethods:` `buildObservationPeriodDS`)
- Create: `dsOmopConstructor/Server/R/buildObservationPeriodDS.R`
- Create: `dsOmopConstructor/Server/tests/testthat.R`, `tests/testthat/helper-cdm.R` (copy `gibleedCdm()` from dsCohortConstructor)
- Test: `dsOmopConstructor/Server/tests/testthat/test-buildObservationPeriodDS.R`

**Interfaces:**
- Produces: `buildObservationPeriodDS(cdm, collapseDays = Inf, persistenceDays = Inf, dateRange = NULL, censorAge = 120, recordsFrom = NULL, periodTypeConceptId = 32817)` → `cdm_reference` with rebuilt `observation_period`. `dateRange` is a character vector of 2 (`"YYYY-MM-DD"` or `NA`) or `NULL`.

- [ ] **Step 1: Install OmopConstructor locally**

Run: `Rscript -e 'pak::pkg_install("OmopConstructor@0.3.0")'`
Expected: `packageVersion("OmopConstructor")` is `0.3.0`.

- [ ] **Step 2: Write the failing tests**

```r
opRows <- function(cdm) {
  dplyr::collect(cdm$observation_period) |> dplyr::arrange(person_id, observation_period_start_date)
}

test_that("default call matches native buildObservationPeriod", {
  cdm <- gibleedCdm()
  expect_equal(opRows(buildObservationPeriodDS(cdm)),
               opRows(OmopConstructor::buildObservationPeriod(gibleedCdm())))
})

test_that("every argument reaches OmopConstructor", {
  native <- OmopConstructor::buildObservationPeriod(
    gibleedCdm(), collapseDays = 365, persistenceDays = 0,
    dateRange = as.Date(c("2000-01-01", NA)), censorAge = 60,
    recordsFrom = "condition_occurrence", periodTypeConceptId = 44814724
  )
  ds <- buildObservationPeriodDS(
    gibleedCdm(), collapseDays = 365, persistenceDays = 0,
    dateRange = c("2000-01-01", NA), censorAge = 60,
    recordsFrom = "condition_occurrence", periodTypeConceptId = 44814724
  )
  expect_equal(opRows(ds), opRows(native))
})

test_that("recordsFrom outside OmopConstructor's tables errors", {
  expect_error(buildObservationPeriodDS(gibleedCdm(), recordsFrom = "person"))
})

test_that("bad dateRange errors", {
  expect_error(buildObservationPeriodDS(gibleedCdm(), dateRange = "2000-01-01"), "dateRange")
})
```

- [ ] **Step 3: Run tests to verify they fail**

Run: `Rscript -e 'devtools::test("dsOmopConstructor/Server")'`
Expected: FAIL, `could not find function "buildObservationPeriodDS"`.

- [ ] **Step 4: Implement `buildObservationPeriodDS()`**

Build the argument list, drop `NULL` `dateRange`/`recordsFrom`, `dateRange` through `dsDarwinHelpers::parseDateRange()`,
`do.call(OmopConstructor::buildObservationPeriod, ...)`, return the cdm. Roxygen + `@export`; `devtools::document()`.

- [ ] **Step 5: Run tests to verify they pass**

Run: `Rscript -e 'devtools::document("dsOmopConstructor/Server"); devtools::test("dsOmopConstructor/Server")'`
Expected: all PASS. Then `devtools::check("dsOmopConstructor/Server")`: 0 errors, 0 warnings; `devtools::install(...)`.

---

### Task 2: Client package `dsOmopConstructorClient`

**Files:**
- Create: `dsOmopConstructor/Client/DESCRIPTION` (Imports: `dsDarwinHelpersClient`; Suggests: `DSI`, `DSLite`, `dsOmopConstructor`, `dplyr`, `omock`, `OmopConstructor`, `testthat (>= 3.0.0)`, `withr`)
- Create: `dsOmopConstructor/Client/R/ds.buildObservationPeriod.R`
- Create: `dsOmopConstructor/Client/tests/testthat.R`, `tests/testthat/setup-dslite.R` (copy dsCohortConstructor's with `include = "dsOmopConstructor"`, keeping `cdmFromConDS`, `c`, `list`, privacy option, `serverCdm()`-style getter for any symbol, `strictConns()`, `expectBlocked()`)
- Test: `dsOmopConstructor/Client/tests/testthat/test-ds.buildObservationPeriod.R`, `tests/testthat/test-arguments.R`

**Interfaces:**
- Consumes: `buildObservationPeriodDS` (Task 1).
- Produces: `ds.buildObservationPeriod(cdm = "cdm", newobj = cdm, collapseDays = Inf, persistenceDays = Inf, dateRange = NULL, censorAge = 120, recordsFrom = NULL, periodTypeConceptId = 32817, datasources = NULL)` → `invisible(NULL)`.

- [ ] **Step 1: Write the failing tests**

`test-arguments.R`: client formals ⊇ `names(formals(OmopConstructor::buildObservationPeriod))` (as dsCohortConstructor's).

`test-ds.buildObservationPeriod.R`, with `serverObject(name)` reading the DSLite session:

```r
test_that("HERON call builds cdm_op and leaves cdm alone", {
  before <- dplyr::collect(serverObject("cdm")$observation_period)
  expect_null(ds.buildObservationPeriod("cdm", newobj = "cdm_op", collapseDays = Inf,
                                        persistenceDays = 0, datasources = conns))
  native <- OmopConstructor::buildObservationPeriod(gibleedNative(), collapseDays = Inf, persistenceDays = 0)
  expect_equal(nrow(dplyr::collect(serverObject("cdm_op")$observation_period)),
               nrow(dplyr::collect(native$observation_period)))
  expect_equal(dplyr::collect(serverObject("cdm")$observation_period), before)
})

test_that("a second call replaces cdm_op", { ... collapseDays = 365, persistenceDays = 0 → row count equals native 365/0 })

test_that("vector arguments get through", {
  ds.buildObservationPeriod("cdm", newobj = "cdm_op", dateRange = as.Date(c("2000-01-01", NA)),
                            recordsFrom = c("condition_occurrence", "drug_exposure"), censorAge = 60,
                            datasources = conns)
  # row count equals native with the same arguments
})

test_that("persistenceDays > collapseDays is a DataSHIELD error", {
  expect_error(ds.buildObservationPeriod("cdm", newobj = "cdm_bad", collapseDays = 1,
                                         persistenceDays = 5, datasources = conns), "DataSHIELD errors")
})

test_that("recordsFrom outside the allowed tables is a DataSHIELD error", { recordsFrom = "person" })

test_that("HERON call is not blocked on a non-permissive server", {
  strict <- strictConns()
  expect_null(ds.buildObservationPeriod("cdm", newobj = "cdm_op", collapseDays = 365,
                                        persistenceDays = 0, datasources = strict))
})
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `Rscript -e 'devtools::test("dsOmopConstructor/Client")'`
Expected: FAIL, `could not find function "ds.buildObservationPeriod"`.

- [ ] **Step 3: Implement `ds.buildObservationPeriod()`**

`makeAssignWrapper("buildObservationPeriodDS")`, `cdm = AsSymbol(cdm)`; non-`NULL` `dateRange` converted as
`ds.trimToDateRange` does (`as.character`, all-`NA` → `as.logical`). Roxygen per `roxygen-docs` (assign, server
function called, `newobj` default, example with `newobj = "cdm_op"`).

- [ ] **Step 4: Run tests to verify they pass**

Run: `Rscript -e 'devtools::document("dsOmopConstructor/Client"); devtools::test("dsOmopConstructor/Client")'`
Expected: all PASS; `devtools::check(...)` 0 errors, 0 warnings; `devtools::install(...)`.

---

### Task 3: HERON step 9 on Opal

**Files:**
- Modify: `examples/Heron-study/scripts/functions.R:45-56` (un-comment the call; drop the NOT DEVELOPED note for step 9; un-comment steps 6 and 8 that wait for `cdm_op`)
- Modify: `examples/Heron-study/CodeToRun.R:8-24` (`library(dsOmopConstructorClient)`, package in the published list)
- Modify: wherever the example admin step publishes server packages (as for `dsCohortCharacteristics`): add `dsOmopConstructor`
- Modify: `README.md:27,43` (✅ Client/Server, link to tests)

- [ ] **Step 1: Rebuild Rock**

Run: `docker compose -f deploy/docker/docker-compose.yml up -d --build rock` (or Tilt).
Expected: build log shows `dsOmopConstructor` installed; `docker exec dsdarwin-rock-1 Rscript -e 'library(dsOmopConstructor)'` succeeds.

- [ ] **Step 2: Run HERON with `runOmopConstructor <- TRUE` on Delphi-100k**

Expected: `summarise_observation_period` names `First to extract`, `First to last`, `Ongoing`, `Collapse 365`, … with
counts matching [docs/heron-analysis.md](../../docs/heron-analysis.md) (e.g. First to extract: 99427 records,
median 7619 days).
