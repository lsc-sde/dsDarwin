# Wrapper layout

How every client/server pair is built and filed. Rationale: [ADR-0004](../adr/0004-wrappers-use-helpers-and-assign-aggregate-layout.md).
Names of packages and functions: [conventions.md](conventions.md).

## Reuse the helpers

- A wrapped function holds only what is specific to it: how its arguments map to the server call, and the DARWIN
  function it runs. Everything shared comes from `dsDarwinHelpersClient` (client) and `dsDarwinHelpers` (server).
- Client functions send their call through `makeAssignWrapper()` or `makeAggregateWrapper()`.
- Server functions use the helpers for checks and disclosure control (e.g. `checkCohortTable()`, `checkSubsetAllowed()`,
  `applyDisclosureControl()`, `parseDateRange()`); see [disclosure-control.md](disclosure-control.md).
- Shared code that no helper has yet goes into a new helper, with its tests, not into the pair.

## File by assign or aggregate

`R/` can't have subfolders, so a file name starts with the section of `inst/DATASHIELD` its server function is in:

| Package | Assign | Aggregate |
|---|---|---|
| Server `R/` | `assign-conceptCohortDS.R` | `aggregate-summariseTrendDS.R` |
| Client `R/` | `assign-ds.conceptCohort.R` | `aggregate-ds.summariseTrend.R` |
| `tests/testthat/` | `test-assign-conceptCohortDS.R`, `test-assign-ds.conceptCohort.R` | `test-aggregate-summariseTrendDS.R`, `test-aggregate-ds.summariseTrend.R` |

- Function names don't change ([ADR-0002](../adr/0002-package-and-function-naming.md)); only file names carry the prefix.
- Files that hold no DataSHIELD function (setup and helper test files) take no prefix.
- The pairs written before ADR-0004 was accepted (`dsCohortConstructor`, `dsOmopSketch`) are renamed in one change of
  their own. Until then, a new file in one of those packages follows this table.
