# ADR-0005: Disclosure control is set by the server admin through the DataSHIELD settings

**Status:** Accepted
**Date:** 2026-11-30

ADR threshold met: sets the disclosure-control posture (who decides what a server function may do and return).

## Context

DataSHIELD gives the data custodian one set of disclosure settings, put as R options in the Opal DataSHIELD profile
([DataSHIELD wiki: Disclosure Control](https://wiki.datashield.org/en/opmanag/disclosure-control)):

| Setting | What it controls (wiki) |
|---|---|
| `nfilter.tab` | Minimum non-zero cell count in a returned table (default usually 3) |
| `nfilter.subset` | Minimum non-zero count of individuals in a subset (default 3) |
| `nfilter.glm` | Maximum model parameters as a proportion of the sample size (default 0.33) |
| `nfilter.string`, `nfilter.stringShort` | Maximum length of a string argument (80, 20) |
| `nfilter.kNN` | Minimum k for k-nearest neighbours (3) |
| `nfilter.levels.density`, `nfilter.levels.max` | Maximum share (0.33) and number (40) of unique levels returned |
| `nfilter.noise` | Minimum variance of noise added to a returned vector (0.25) |
| `datashield.privacyControlLevel` | Which subset of methods the server runs: `permissive` (anything goes), `avocado` (blocks known subsetting attacks), `banana` (blocks known inference attacks, default), `carrot` (blocks some known inference attacks), `non-permissive` (blocks all known attacks) |

dsBase ships the defaults as `default.*` options and reads each setting as the option, falling back to its `default.*`
(`dsBase::listDisclosureSettingsDS()`). Its methods gate themselves with
`dsBase::checkPermissivePrivacyControlLevel(<levels>)`, per the
[privacy control level table](https://wiki.datashield.org/en/opmanag/privacy-control-level): every subsetting method
(`subsetDS`, `dataFrameSubsetDS1/2`, `subsetByClassDS`) runs only at `permissive`, `banana` or `carrot`.

dsDarwin reads `nfilter.tab` today (`nfilterTab()`), but never the privacy control level. Its only contact with the
level is accidental: a vector sent to an assign call as `c(...)` runs as `dsBase::vectorDS`, which checks the level, so
`trimToDateRange` (two dates) is blocked at a strict server and `conceptCohort` (scalars) is not. Other DataSHIELD
wrappers take the threshold from the analyst (fedn-ds-sandbox: `minCellCount = 5` from the client), so the analyst can
turn suppression off.

## Decision

**Every disclosure decision in a dsDarwin server function comes from the DataSHIELD settings the admin puts in the
Opal profile, read the dsBase way.**

1. **Read through dsBase.** Settings are read with `dsBase::listDisclosureSettingsDS()`, levels checked with
   `dsBase::checkPermissivePrivacyControlLevel()`. dsBase is a required dependency of the server helpers; every Rock
   image has it.
2. **Fail closed.** An unset setting stops the function (as `nfilterTab()` already does); dsBase's level check blocks
   when the level is unset.
3. **Never from the analyst.** No client argument sets or relaxes a threshold or the level.
4. **No dsDarwin copies.** Packages don't introduce their own option for something a DataSHIELD setting covers, and
   don't redeclare `nfilter.*` or the level in `inst/DATASHIELD` (they come from dsBase).
5. **Same gate as the closest dsBase method.** Each server function is gated like its dsBase counterpart in the
   privacy control level table:
   - Functions that select people or records into a server object (CohortConstructor cohort builders and filters:
     `conceptCohortDS`, `demographicsCohortDS`, `trimToDateRangeDS`) are subsetting methods:
     `permissive`, `banana`, `carrot`, like `subsetDS`.
   - Functions that only relabel (`renameCohortDS`) are not gated, like `asCharacterDS`.
   - Aggregates are not gated by level, like `tableDS`; they suppress with `nfilter.tab` before returning.
   The level sets live once, in `dsDarwinHelpers`, so a change reaches every pair.

## Consequences

- An admin tightens or relaxes every dsDarwin function the same way as the dsBase functions next to it, with settings
  they already know. A `non-permissive` or `avocado` server blocks cohort building.
- The block no longer depends on how an argument travels (`c()` or an encoded string).
- `dsDarwinHelpers` (Server) imports dsBase. Local tests need dsBase installed (CRAN 6.3.5 = Rock), and every server and
  DSLite test sets the level, as the admin's profile does.
- New pairs must pick their gate from the table when they are written; the review checks it.
- Not decided here: which further settings the aggregates apply beyond `nfilter.tab` (`nfilter.subset` for cohort
  sizes, extremes, density: #16). When they are, they come from these settings.
- Once Accepted, add the rules to [disclosure-control.md](../constraints/disclosure-control.md).
