# Iteration 14: `dsCohortCharacteristics` pair for HERON (step 5)

Date: 2026-12-01. Builds on [iteration 12](iteration-12-omop-sketch-plan.md) (aggregate pattern, disclosure edge
cases) and the `ageGroup` work of 2026-12-01 (`assignAgeGroup()` via `dsBaseClient::ds.make()`).
ADR candidates: none (see the end).

**Update 2026-12-02 (user):** `encodeVector()`/`decodeVector()` removed. `assignList()` became
`assignValue(x, newobj, datasources)`: one value goes inline, several values or a list go through `ds.make` and are
passed by name, for every aggregate (dsOmopSketch too). Cost accepted: an `avocado` or `non-permissive` server blocks
every call with a vector of several values (edge case 11), and arguments passed by name can point at server objects
whose values DARWIN error messages would echo (not handled yet, #16). Mentions of `assignList`/`encodeVector` below
are the original design.

## Why

HERON step 5 (`result$populationCharacteristics`) is the last CohortCharacteristics call in `databaseCharacteristics()`
and is commented out as NOT DEVELOPED in `examples/Heron-study/scripts/functions.R`. Wrapping it lets the port return
the population characteristics HERON reports (counts, age, sex, prior observation).

## Goals

| Step | Client → server (aggregate) | Arguments wrapped |
|---|---|---|
| 5 | `ds.summariseCharacteristics` → `summariseCharacteristicsDS` | `cdm`, `cohort`, `estimates` (HERON's); `cohortId`, `counts`, `demographics` (scalars, no transport work: builder's call) |

- New pair `dsCohortCharacteristics/` (Server package `dsCohortCharacteristics`, Client `dsCohortCharacteristicsClient`).
- Shared client helper `assignList(x, newobj, datasources)`: assigns a list on the servers with `ds.make` and returns
  `AsSymbol(newobj)`. `assignAgeGroup()` becomes a call to it; `estimates` uses it too.
- Step 5 runs in `examples/Heron-study/` and matches native HERON on Delphi-100k (reference: `summarise_characteristics`
  in [docs/heron-analysis.md](../../docs/heron-analysis.md)).
- Opal verification run traced in MLflow, as for `ageGroup`: the `deploy/` MLflow overlay (`localhost:5050`) records
  the DataSHIELD calls; checked with the mlflow MCP (`search_traces`) that `ds.make` and `summariseCharacteristicsDS`
  ran and the result passed `applyDisclosureControl()`.

## Non-goals

- The other `summariseCharacteristics` arguments: `ageGroup`, `strata`, the twelve `*Intersect*` lists,
  `otherVariables`, `weights`. HERON does not use them; they stay at the CohortCharacteristics defaults.
- The HERON `ageGroup` population cohorts (`omopgenerics::bind` wrapper) and `ds.addSexQuery` (dsPatientProfiles):
  step 5 runs on the general population with `sex = FALSE`, as today.
- A new disclosure rule (#16). Edge cases are listed, not fixed.

## Approaches (for `estimates`)

`estimates` is a named list of character vectors; Opal refuses `list()` and `c()` inside an aggregate call.

| | How | Trade-off |
|---|---|---|
| **A (picked, user 2026-12-01)** | Assign first with `ds.make`, pass the symbol | Same route as `ageGroup`, dsBase only, one shared helper for both |
| B | One encoded string `"date=min,q25;numeric=..."`, decoded on the server | No extra round trip; a second custom format, single-use |
| C | HERON's estimates fixed on the server, no argument | Smallest; not a general wrapper (AGENTS.md: any OMOP CDM) |

## Design

```
ds.summariseCharacteristics("cdm", cohort = "population", estimates = est)
  client: assignList(est, "estimates")   -> ds.make('list(date = c("min", ...), ...)', newobj = "estimates")
          makeAggregateWrapper("summariseCharacteristicsDS")
            summariseCharacteristicsDS(cdm = cdm, cohort = "population", estimates = estimates, ...)
  Rock:   cdm[[cohort]] must be a cohort_table
          -> CohortCharacteristics::summariseCharacteristics(...) -> applyDisclosureControl() -> summarised_result

assignAgeGroup(ag) (dsOmopSketch, unchanged behaviour) -> assignList(lapply(ag, as.numeric), "ageGroup")
```

- **Client.** `ds.summariseCharacteristics()` returns one `summarised_result` per server, like the dsOmopSketch clients.
  `NULL` arguments are dropped so CohortCharacteristics defaults apply; `estimates = NULL` skips the assign.
  `cohortId` goes through `encodeVector()` and is decoded to numeric on the server (one or several ids).
- **`assignList()`** keeps `assignAgeGroup()`'s label check (names must be syntactic: Opal cannot parse `"0 to 19"`)
  and applies it to any list. `assignAgeGroup()` keeps its numeric coercion and its fixed `newobj = "ageGroup"`.
- **Server.** Aggregate, so no privacy-level gate (ADR-0005); output through `applyDisclosureControl()`
  (`omopgenerics::suppress(minCellCount = nfilterTab())`), as iteration 12. A missing or non-cohort `cohort` stops with
  a message naming only the argument, never data values (disclosure-control.md).
- **Registration.** `inst/DATASHIELD` `AggregateMethods: summariseCharacteristicsDS`. CohortCharacteristics 1.1.3 and
  PatientProfiles 1.6.1 are already pinned in `deploy/Dockerfile`; `install-server-packages.R` picks up any
  `ds*/Server`, so only the Opal publish list (`examples/concept-cohort.R`) changes.
- **Files.** `fooDS.R` / `ds.foo.R` naming, as the existing pairs (no `assign-`/`aggregate-` prefix).
- **Tests.** Server on omock GiBleed with a demographics cohort; client with DSLite; `assignList()` in
  `dsDarwinHelpersClient` tests; existing `assignAgeGroup()` and dsOmopSketch tests stay green.

## Risks

1. **Quoted values in `ds.make`: cleared.** Probed on the local Opal 2026-12-01: HERON's full `estimates` list
   (203-character expression) made `estimates` as a `list` of 4 named `date`, `numeric`, `categorical`, `binary`;
   `estimates$date` is `character`, length 5. Same probe for `cohortId`: `1L` and `1` arrive as `numeric`;
   `c(1, 2)` is refused inside an aggregate, so several ids go through `encodeVector()`.
2. **More extremes leave the server.** `summariseCharacteristics` returns min/max of cohort start/end dates, age and
   prior observation, and `density` for numerics. Same policy as iteration 12: shipped with count suppression only,
   added to the #16 edge-case list.

## Done when

1. Helper, server and client tests pass; dsOmopSketch and dsCohortConstructor tests still pass.
2. Rock image rebuilt, `dsCohortCharacteristics` published in Opal, step 5 uncommented in
   `examples/Heron-study/scripts/functions.R` and returns results on Delphi-100k.
3. Comparison with native HERON written below; new disclosure edge cases added for #16.

## Next to wrap (later iterations)

| Function | Package | Why / what it needs |
|---|---|---|
| `ageGroup` argument of `summariseCharacteristics` | CohortCharacteristics | Free via `assignAgeGroup()`; `checkAgeGroup()` on the server |
| `strata`, `ageGroup` cohorts in step 5 | CohortCharacteristics + omopgenerics `bind` | HERON with `ageGroup`: `bind` wrapper (assign), per-band `ds.renameCohort` |
| `addSexQuery` | PatientProfiles | HERON with `sex = TRUE` (assign, new dsPatientProfiles pair) |
| `summariseCohortCount`, `summariseCohortAttrition` | CohortCharacteristics | Cheapest next: counts only, no new transport |
| `summariseCohortOverlap`, `summariseCohortTiming` | CohortCharacteristics | Two cohorts; timing returns day distributions (#16 extremes) |
| `summariseLargeScaleCharacteristics` | CohortCharacteristics | Per-concept counts; window list via `assignList()` |
| `summariseCohortCodelist` | CohortCharacteristics | Codelist metadata; check what it reveals |
| `*Intersect*` arguments of `summariseCharacteristics` | CohortCharacteristics | Nested lists via `assignList()`; concept sets need a disclosure review |

## ADR candidates

None. `assignList()` is a helper generalisation, reversible in one PR. The disclosure posture is unchanged (#16 stays
open).

## Comparison with native HERON

Run 2026-12-01 on the local Opal (Delphi-100k, `nfilter.tab = 5`), `examples/Heron-study/CodeToRun.R` end to end
(37 s), export `Results/result_characterisation_Delphi-2M_2026_12_01.csv`. Step 5 against `summarise_characteristics`
in [docs/heron-analysis.md](../../docs/heron-analysis.md):

| variable | estimate | native HERON | dsDarwin |
|---|---|---|---|
| Number records | count | 99523 | 99523 |
| Number subjects | count | 99523 | 99523 |
| Age | median | 6 | 6 |
| Sex Female | count / percentage | 50046 / 50.2858635692252 | 50046 / 50.2858635692252 |
| Sex Male | count / percentage | 49477 / 49.7141364307748 | 49477 / 49.7141364307748 |
| Prior observation | median | 0 | 0 |

4,147 `general_population` rows, none suppressed. MLflow trace `tr-cc7d0c1cc923926faf6297b6796b92b6` (session
`d3b58f12…`): ASSIGN `estimates` (Opal rewrites to `base::list(date = dsBase::vectorDS(...), ...)`),
`dsBase::testObjExistsDS("estimates")`, then AGGREGATE
`dsCohortCharacteristics::summariseCharacteristicsDS(cdm = cdm, cohort = "population", counts = TRUE,
demographics = TRUE, estimates = estimates)`, all OK.

A first run right after the Rock restart stopped at step 7 (`summariseClinicalRecordsDS`, unchanged here) with a
DataSHIELD error that neither the trace nor the Rock/Opal logs recorded; not reproduced in a standalone call or a full
rerun.

### Disclosure edge cases for #16 (not fixed here)

10. **Cohort extremes.** Step 5 returns `min`/`max`/`q25`/`q75` for `Cohort start date`, `Cohort end date`, `Age`,
    `Prior observation`, `Future observation`, `Days in cohort`, `Days to next record` (one each), and 1,024
    `density_*` rows for each of the four numeric variables. `suppress()` leaves all of them; same class as
    iteration 12 edge case 1.
11. **`estimates` assign is level-gated.** Opal runs the `c()` inside `ds.make` as `dsBase::vectorDS`, which checks
    `datashield.privacyControlLevel` (ADR-0005; allowed: `permissive`, `banana`, `carrot`). An `avocado` or
    `non-permissive` server refuses
    `ds.summariseCharacteristics(estimates = ...)`; the defaults (`estimates = list()`) still run. Same for
    `assignAgeGroup()`.
