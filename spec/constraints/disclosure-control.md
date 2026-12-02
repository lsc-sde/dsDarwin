# Disclosure control

What server functions may send back to the analyst. Which suppression rule aggregates apply (omopgenerics `minCellCount` vs DataSHIELD `nfilter.*`) is still open: issue #16.

- Server functions never return row-level data to the client. Assign functions return nothing.
- Every aggregate function checks its output against the DataSHIELD disclosure thresholds (`nfilter.*`) before returning it.
- Every disclosure decision comes from the DataSHIELD settings the admin sets in the Opal profile
  ([DataSHIELD wiki](https://wiki.datashield.org/en/opmanag/disclosure-control)). Rationale: [ADR-0005](../adr/0005-disclosure-control-set-by-admin.md).
- Read settings through dsBase: `dsBase::listDisclosureSettingsDS()` (each `nfilter.*` and `datashield.privacyControlLevel`,
  falling back to its `default.*`), via the `dsDarwinHelpers` helpers (`nfilterTab()`).
- Fail closed: an unset setting stops the function.
- No client argument sets or relaxes a threshold or the privacy control level.
- Don't introduce a package option for something a DataSHIELD setting covers, and don't redeclare `nfilter.*` or the level
  under `Options:` in `inst/DATASHIELD`; they come from dsBase. Declare only options this package introduces.
- Gate each server function like its closest dsBase method in the
  [privacy control level table](https://wiki.datashield.org/en/opmanag/privacy-control-level), with the `dsDarwinHelpers` checks:
  functions that select people or records into a server object call `checkSubsetAllowed()` (as `subsetDS`); relabelling
  functions and aggregates are not gated by level, and aggregates suppress with `nfilter.tab` before returning.
- Error and warning messages reach the analyst: never put data values in them.
