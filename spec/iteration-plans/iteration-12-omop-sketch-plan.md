# Iteration 12: `dsOmopSketch` pairs for HERON (steps 1, 2, 6, 7, 8)

Date: 2026-11-25. Builds on [iteration 9](iteration-9-heron-study-plan.md) (backlog) and
[iteration 11](iteration-11-trim-to-date-range-plan.md) (dates as ISO strings).
ADR candidates: see the end (none written).

## Why

HERON calls five OmopSketch functions. All five are aggregates: the first dsDarwin pairs that send results back to the
analyst. Disclosure control uses what the helpers have today (`applyDisclosureControl()` →
`omopgenerics::suppress(minCellCount = nfilterTab())`, user 2026-11-25); the gaps go in the edge-case list below
for #16.

## Goals

| Step | Client → server (aggregate) | HERON arguments wrapped |
|---|---|---|
| 1 | `ds.summariseOmopSnapshot` → `summariseOmopSnapshotDS` | `cdm` |
| 2 | `ds.summarisePerson` → `summarisePersonDS` | `cdm` |
| 6 | `ds.summariseObservationPeriod` → `summariseObservationPeriodDS` | `cdm, byOrdinal, sex, dateRange, quality, missingData` |
| 7 | `ds.summariseClinicalRecords` → `summariseClinicalRecordsDS` | `cdm, omopTableName, recordsPerPerson, conceptSummary, missingData, sex, dateRange` |
| 8 | `ds.summariseTrend` → `summariseTrendDS` | `cdm, event, episode, output, interval, sex, inObservation, dateRange` |

- Each server function returns its `summarised_result` through `dsDarwinHelpers::applyDisclosureControl()`.
- Each client function returns one `summarised_result` per server (list named by server), as `datashield.aggregate()` does.
- `examples/Heron-study/` runs steps 1, 2, 6, 7, 8 of `databaseCharacteristics()`.
- Results compared with native HERON on Delphi-100k (the "Comparison" section, filled in after the run).

## Non-goals

- `ageGroup` (a nested list; HERON passes `NULL`) and `estimates` (HERON uses the default): left out of the client,
  OmopSketch defaults apply. Added 2026-12-01: `ageGroup` via `dsBaseClient::ds.make()`, `estimates` via `encodeVector()`.
- Steps 6 and 8 inside `summariseCustomObservationPeriod()`: they need `cdm_op` from step 9 (OmopConstructor).
- A new disclosure rule (#16). Edge cases are listed, not fixed.
- Dropping empty tables on the server: OmopSketch 1.1.0 already skips them with a warning (probed on GiBleed).

## Approach

**Vectors cannot reach an aggregate as `c(...)`.** Opal 6.2.2 `default` profile, tested live 2026-11-25:
`datashield.aggregate(conns, quote(classDS(c("a", "b"))))` → `No such DataSHIELD 'AGGREGATE' method with name: c`.
dsBase registers `c` and `list` as assign methods only. Registering `c` as an aggregate would return raw server
objects (`c(D$age)`), so that route is closed.

So vector arguments cross as one comma-joined string, the dsBase "transmit" convention (e.g. `ds.dataFrame`):

```
client  encodeVector(c("drug_exposure", "measurement"))  -> "drug_exposure,measurement"
        encodeVector(as.Date(c("2012-01-01", NA)))        -> "2012-01-01,NA"
server  decodeVector("2012-01-01,NA")                     -> c("2012-01-01", NA)
        parseDateRange(...)                               -> as.Date(c("2012-01-01", NA))
```

- `encodeVector()` in `dsDarwinHelpersClient` (refuses values containing `,`), `decodeVector()` and
  `parseDateRange()` in `dsDarwinHelpers`. `parseDateRange()` moves from `dsCohortConstructor` (was
  `parse_date_range()`), so `trimToDateRangeDS()` uses the shared one.
- Scalars (`TRUE`, `"years"`) and `NULL`s go as today; `NULL`s are dropped, so the OmopSketch default applies.
- Argument values are checked by OmopSketch itself on the server; the server checks only the decoding.

```
ds.summariseClinicalRecords("cdm", omopTableName = tabs, dateRange = dr)
  -> makeAggregateWrapper("summariseClinicalRecordsDS")
     summariseClinicalRecordsDS(cdm = cdm, omopTableName = "visit_occurrence,...", dateRange = "NA,NA", ...)
Rock: decode -> OmopSketch::summariseClinicalRecords(...) -> applyDisclosureControl() -> summarised_result
```

## Files

- `helpers/dsDarwinHelpers/{Server,Client}`: `decodeVector`, `parseDateRange`, `encodeVector` + tests.
- `dsCohortConstructor/Server/R/trimToDateRangeDS.R`: use `dsDarwinHelpers::parseDateRange()`.
- `dsOmopSketch/Server` (package `dsOmopSketch`): five `*DS.R`, `inst/DATASHIELD`, tests on GiBleed.
- `dsOmopSketch/Client` (package `dsOmopSketchClient`): five `ds.*.R`, DSLite tests.
- `examples/Heron-study/CodeToRun.R`, `scripts/functions.R`; iteration-9 backlog.

## Done when

1. Helper, server and client tests pass; `dsCohortConstructor` tests still pass.
2. Rock image rebuilt, `dsOmopSketch` published in Opal, `examples/Heron-study/CodeToRun.R` returns results for
   steps 1, 2, 6, 7, 8 on Delphi-100k.
3. The comparison with native HERON is written below.

## Disclosure edge cases (for #16, not fixed here)

What `applyDisclosureControl()` (= `omopgenerics::suppress()`) still lets out. Counts from the GiBleed probe at threshold 3.

1. **Extremes and dates.** `suppress()` only touches counts and their linked estimates. Left after suppression:
   snapshot `observation_period` `start_date`/`end_date` (earliest and latest date in the CDM: 2 rows); person
   `Year of birth` `min`/`max`, `q05`/`q95` (12 rows); observation period `min`/`max`/`q05`/`q95` and `density_x`/`density_y`
   (3,084 of 3,126 rows); clinical records `recordsPerPerson` `min`/`max` (26 rows). DataSHIELD never returns these
   (dsBase gives quantiles with noise or none).
2. **Zero is not suppressed.** `0 < count < threshold` is hidden, `0` is shown (omopgenerics and DataSHIELD agree).
3. **Differencing.** Two `dateRange`s one day apart, or `omopTableName` with and without a table in the trend
   percentages, can give back a suppressed cell by subtraction. Same open point as the `nfilter.subset` note in
   iteration 11.
4. **Threshold mismatch.** The server suppresses at `nfilter.tab` (3 on the local Opal); HERON exports at
   `minCellCount = 5`. The client re-suppresses at export, so the CSV matches; the in-session objects do not.
5. **Messages.** Checked live: OmopSketch warnings ("There are 2649 individuals not included in the person table")
   do not reach the analyst through Opal; errors do, in full, with the server call. An OmopSketch or omopgenerics
   error that prints a count or an ID would leak. No error wrapping yet.
6. **Infrastructure in the snapshot.** `write_schema`, `write_prefix`, `source_name`, `holder_name` come from the
   session's `cdm_source`/write settings. Not about people, but they show server internals.
7. **Percentages are covered.** Checked on the Delphi run: all 157 percentages linked to a suppressed count are
   suppressed too. What stays open is complementary suppression (a total minus the other cells, edge case 3).
8. **Density is not reproducible.** `density_x`/`density_y` differ between two native runs on the same data (258 of
   them on GiBleed), so they can never be matched exactly and each run returns slightly different curves.
9. **Double suppression at export.** Server-suppressed cells arrive as `"-"`; the client's
   `exportSummarisedResult(minCellCount = 5)` warns `NAs introduced by coercion` on them and leaves them suppressed.

## Structure notes (how assign and aggregate behave today)

- Assign pairs can take vectors (`c` is an assign method), aggregates cannot: the same `ds.*` argument has to be encoded
  differently by call type. `buildDSCall()` does not know the call type.
- `makeAggregateWrapper()` returns the raw per-server list; there is no client-side pooling helper yet. HERON's
  `bindServers()` binds per-server results in the example.
- DSLite enforces the same rule as Opal (`DataSHIELD configuration does not allow expression: c`), so the DSLite
  client tests catch a vector sent as `c(...)` to an aggregate.
- [fedn-ds-sandbox](https://github.com/lsc-sde/fedn-ds-sandbox) (`da4c90a`) builds calls as text, vectors as
  `c('a', 'b')` with unescaped quotes: it works for its assign calls only and is open to quote injection. Its
  aggregates take `minCellCount` from the client (default 5), so the analyst can turn suppression off; dsDarwin
  reads `nfilter.tab` on the server. Same `omopgenerics::suppress()`, so the edge cases above apply to fedn too.
- Server packages reach Rock only by rebuilding the image (Opal refuses local installs), then each new package needs
  `dsadmin.publish_package()`.

## ADR candidates

- **Argument encoding through Opal** (iteration 9 candidate, now concrete): comma-joined strings for vectors in
  aggregates, ISO strings for dates. Changes what crosses the client/server boundary.
- **Disclosure rule for aggregates** (#16): what to do with extremes, density and percentages (edge cases 1, 3, 5, 8).

## Comparison with native HERON

Run 2026-11-25 on Delphi-100k, all dates (`dateRange = c(NA, NA)`), steps 1, 2, 6, 7, 8 of `databaseCharacteristics()`,
all exported at `minCellCount = 5`. Three result sets:

- **dsDarwin**: `examples/Heron-study/CodeToRun.R` through Opal 6.2.2 → Rock (OmopSketch 1.1.1, omopgenerics 1.4.2),
  server threshold `nfilter.tab = 3`. 37 s for the whole study run.
- **native-Rock**: HERON's same OmopSketch calls run directly in the Rock container on the same DuckDB file, no
  DataSHIELD. 27 s.
- **HERON-ref**: HERON's own `result_characterisation_Delphi-100k-alldates_2026_11_16.csv` (OmopSketch 1.0.0.900,
  omopgenerics 1.3.4).

| result_type | dsDarwin vs native-Rock | dsDarwin vs HERON-ref |
|---|---|---|
| summarise_omop_snapshot | 15/15 equal | 14 equal; `snapshot_date` is the run date; `write_prefix` only in HERON's setup |
| summarise_person | 145/145 equal | 145/145 equal |
| summarise_trend | 2,116/2,116 equal | 2,116/2,116 equal |
| summarise_clinical_records | 858/858 equal | 257 equal; 11 `Number subjects` percentages differ (1.1 divides by all persons: 99.89 %, 1.0 gave 100 %); missing-data and type-concept rows restructured in 1.1 |
| summarise_observation_period | 3,126/3,126 equal | 170 equal; 0 non-density differences; 2,940 density values differ (edge case 8); 16 missing-data rows restructured |

Tier-1 targets in [heron-analysis.md](../../docs/heron-analysis.md) all match (persons 99,523; Female 50,046; Male 49,477;
year-of-birth median 1994; observation period subjects 99,523, median duration 2,492; measurement records 13,713,259;
death subjects 2,809; 2011 trend visit_occurrence 272,248, death 461).

**Conclusion:** the pairs add no difference to OmopSketch. Every difference from HERON's file comes from OmopSketch
1.0.0.900 → 1.1.1 (pinning: #17).
