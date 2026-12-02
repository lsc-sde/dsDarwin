# Iteration 15: `dsOmopConstructor` pair, `buildObservationPeriod` (HERON step 9)

Date: 2026-12-02. Builds on the assign pattern of [iteration 6](iteration-6-cohort-constructor-plan.md) and the step 9
row of [iteration 9](iteration-9-heron-study-plan.md). ADR candidates: none.

## Why

HERON step 9 rebuilds `observation_period` seven ways (`collapseDays` / `persistenceDays`) and summarises each one with
`ds.summariseObservationPeriod` and `ds.summariseTrend` (steps 6 and 8, already developed). Both wait for a rebuilt
cdm, `cdm_op`, which needs `OmopConstructor::buildObservationPeriod()` on the server.

## Goals

| Client → server (assign) | Arguments |
|---|---|
| `ds.buildObservationPeriod` → `buildObservationPeriodDS` | every native one: `cdm`, `collapseDays`, `persistenceDays`, `dateRange`, `censorAge`, `recordsFrom`, `periodTypeConceptId`; plus client `newobj`, `datasources` |

- New pair `dsOmopConstructor/`: Server package `dsOmopConstructor`, Client `dsOmopConstructorClient`.
- Step 9 runs in `examples/Heron-study/` (un-comment in `scripts/functions.R`, `library()` in `CodeToRun.R`);
  README matrix marks it developed.

Non-goals: `buildDrugEra`, `buildAchillesTables`, `collapseRecords`.

## Approaches

1. **All native arguments, vectors sent only when the analyst sets them (picked, user 2026-12-02).**
2. Only HERON's `collapseDays` / `persistenceDays`: smallest, but other studies would need a second iteration.
3. All arguments, always sent: the default call carries `c()` (`dsBase::vectorDS`), which an `avocado` or
   `non-permissive` server blocks, so HERON would fail there.

## Design

- **Server** `buildObservationPeriodDS(cdm, collapseDays = Inf, persistenceDays = Inf, dateRange = NULL,
  censorAge = 120, recordsFrom = NULL, periodTypeConceptId = 32817)`: calls `OmopConstructor::buildObservationPeriod()`
  and returns the cdm. A `NULL` `dateRange` / `recordsFrom` is left out of the native call, so its native default
  applies. `dateRange` goes through `dsDarwinHelpers::parseDateRange()`.
- **Client** `ds.buildObservationPeriod(cdm = "cdm", newobj = cdm, collapseDays = Inf, persistenceDays = Inf,
  dateRange = NULL, censorAge = 120, recordsFrom = NULL, periodTypeConceptId = 32817, datasources = NULL)`:
  `makeAssignWrapper()`; `dateRange` sent as `"YYYY-MM-DD"` strings (as `ds.trimToDateRange`); `NULL`s are dropped by
  `buildDSCall()`. Default `newobj = cdm` mirrors `cdm <- buildObservationPeriod(cdm)`; HERON passes `"cdm_op"`.
- **Disclosure:** assign, returns nothing. `collapseDays` / `persistenceDays` alone are not gated (every person
  kept, like `renameCohortDS`); `dateRange`, `recordsFrom` and `censorAge` other than 120 select records, so they call
  `checkSubsetAllowed()` (as `subsetDS`; final review 2026-12-02, per `spec/constraints/disclosure-control.md`).
  OmopConstructor validates every argument; `recordsFrom` is limited by `assertChoice` to 8 clinical tables. A raw
  call can pass a server symbol as a scalar argument and the native `persistenceDays (…) must be < collapseDays (…)`
  error echoes it (the #16 class).
- **Limit:** OmopConstructor always writes `<writeSchema>.observation_period`, so one rebuilt table per session:
  each build replaces the table every earlier rebuilt cdm reads (pinned by a client test). HERON reuses `cdm_op`.
- **Why `cdm` keeps its original table:** `cdmFromConDS` attaches the CDM `READ_ONLY` and writes to the in-memory
  `main`; the rebuilt `observation_period` lands there.

**Update 2026-12-02 (found on Opal):** with `writeSchema = "main"` the build failed (`Catalog Error: Table with name
observation_period does not exist`): CDMConnector's `listTables(schema = "main")` also sees the read-only
`cdm.main.observation_period`, so `compute()` tries to drop a table the in-memory `main` doesn't have. `cdmFromConDS`
now uses `writeSchema = c(catalog = "memory", schema = "main")` (`deploy/scripts/setup-opal.R`, `examples/cdm-test.R`);
an Opal set up before this needs the method set again. Pinned by the server test on a read-only attached GiBleed.

## Tests (GiBleed)

- Server: default and non-default (`dateRange`, `recordsFrom`, `censorAge`, `periodTypeConceptId`) match native
  OmopConstructor; a table outside the allowed list errors.
- Client (DSLite): `newobj = "cdm_op"` creates it and leaves `cdm$observation_period` unchanged; `Inf` passes; the
  default call is not blocked on a `non-permissive` server.

## Left to the builder

- Install `OmopConstructor@0.3.0` locally (pinned in `deploy/Dockerfile`) for tests.
- No Dockerfile change: `install-server-packages.R` picks up every `ds*/Server`.
