# Iteration 13: disclosure settings come from the admin (privacy control level)

Date: 2026-11-30. Builds on [iteration 12](iteration-12-omop-sketch-plan.md).
ADR candidates: [ADR-0005](../adr/0005-disclosure-control-set-by-admin.md) (written 2026-11-30, Accepted by user 2026-11-30).

## Why

dsDarwin reads `nfilter.tab` from the Opal profile but ignores `datashield.privacyControlLevel`. Cohort builders run
at a `non-permissive` server; `trimToDateRange` is blocked only because its `c()` runs as `dsBase::vectorDS`.

## Goals

- `dsDarwinHelpers` (Server) imports dsBase and reads settings through it:
  - `nfilterTab()` reads `dsBase::listDisclosureSettingsDS()$nfilter.tab` (same fallback, still fails closed).
  - New `checkSubsetAllowed()`: `dsBase::checkPermissivePrivacyControlLevel(c("permissive", "banana", "carrot"))`.
- `conceptCohortDS`, `demographicsCohortDS`, `trimToDateRangeDS` call `checkSubsetAllowed()` first.
  `renameCohortDS` and the five OmopSketch aggregates stay ungated (ADR-0005, decision 5).
- Server and DSLite tests set `default.datashield.privacyControlLevel = "banana"`, the dsBase default.

## Non-goals

- Further `nfilter.*` rules for aggregates (#16).
- Moving `ds.trimToDateRange` off `c()`: with the explicit gate, `vectorDS` checks the same levels.

## Tests (written first)

- Helpers: `checkSubsetAllowed()` passes at `banana`, `carrot`, `permissive`; blocks at `non-permissive`, `avocado`
  and when unset. `nfilterTab()` tests unchanged.
- Each gated `*DS`: blocked at `non-permissive` on GiBleed; existing tests run at `banana`.
- DSLite: one client test per gated pair shows the block reaches the analyst.

## Done when

1. Helper, `dsCohortConstructor` and `dsOmopSketch` tests pass, both packages each side.
2. Rock image rebuilt; `examples/cohort-walkthrough.R` still runs at the profile's `banana`.
