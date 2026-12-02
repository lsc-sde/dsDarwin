# Iteration 14: `cdmFromConDS` as a package (dsCDMConnector)

Date: 2026-12-01. Builds on [iteration 3](iteration-3-cdm-session-plan.md) (option route) and [iteration 13](iteration-13-admin-disclosure-settings-plan.md).
ADR candidate: the CDM reaches the session through a DataSHIELD option, not the Opal resource of
[ADR-0003](../adr/0003-cdm-through-opal-resource.md) (Accepted), until Opal's resource work lands. A human decides
whether this needs an ADR; none written.

## Why

`cdmFromConDS()` lives as inline code in `examples/concept-cohort.R` and `examples/cdm-test.R`; the admin pastes it into
Opal with `dsadmin.set_method()`. Server code belongs in a tested package baked into the Rock image (iteration 3, next 3).

## Goals

- New pair at the top level, like `dsCohortConstructor`:
  - `dsCDMConnector/Server` (pkg `dsCDMConnector`): `R/cdmFromConDS.R`, same body as today (option
    `dsDarwin.cdm.path`, in-memory DuckDB, CDM attached `READ_ONLY` as catalog `cdm`, cohorts in `main`).
    `AssignMethods: cdmFromConDS`.
  - `dsCDMConnector/Client` (pkg `dsCDMConnectorClient`): `R/ds.cdmFromCon.R`,
    `ds.cdmFromCon(newobj = "cdm", datasources = NULL)` through `makeAssignWrapper()`.
- Examples: admin publishes `dsCDMConnector` (after `dsadmin.rm_method(o, "cdmFromConDS")`) instead of `set_method`;
  analysts call `ds.cdmFromCon()` in `concept-cohort.R`, `cdm-test.R`, `cohort-walkthrough.R`, `Heron-study/CodeToRun.R`.
- Roxygen on both functions: where the path comes from, schemas fixed in code, resource route (ADR-0003) as the planned
  replacement. One pointer comment where a non-DuckDB connection would go.
- AGENTS.md: pair in the repo tree and the build list.

## Non-goals

- Opal resource route, Postgres, `deploy/` or Dockerfile changes (`ds*/Server` is already installed into Rock;
  CDMConnector and duckdb already pinned).
- Changing the `cdmFromConDS` stubs in the `dsCohortConstructor` / `dsOmopSketch` DSLite tests.
- A check for an unset option (iteration 3 decision: fails inside DBI).

## Approaches

| Approach | Trade-off | Picked |
|---|---|---|
| Package the option route as-is | Small; no downstream signature changes; one admin path per profile | yes (user) |
| Resource route (`DuckDBResourceConnector`, iteration-5 design of 2026-11-17, never committed) | Per-CDM permissions; more moving parts; Opal is preparing a pull request, so later | no |
| dsOMOP as resource | Tried 2026-11-26: no `cdm_reference`, read-write DuckDB | no |
| Pair under `helpers/` | Not a helper; user wants it like the other pairs | no (user) |

## Tests (written first, GiBleed written to a temp DuckDB file)

- Server: returns a `cdm_reference` with `person`; writing into the `cdm` catalog fails, writing a cohort to `main`
  works; two calls on the same file both work.
- Client (DSLite with the real `dsCDMConnector`): `ds.cdmFromCon()` leaves a `cdm_reference` named by `newobj`.

## Done when

1. `devtools::test()` and `devtools::check()` pass for both packages.
2. Rock image rebuilt; `Rscript examples/concept-cohort.R` and `examples/cohort-walkthrough.R` run on the local stack.
