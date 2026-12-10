# Iteration 16: two studies on one Opal

**Goal:** Run a multi-study analysis locally, as in the
[DataSHIELD beginners' workshop 2023](https://wiki.datashield.org/en/education/user-tutorial-2023):
one Opal and one Rock, one Opal project per study, and the analyst logs in once per study.

**Non-goals:** Kubernetes, a second Opal or Rock, splitting Delphi-100k across studies, relabelling
`cdm_name` per study (both studies return the same `cdm_name`, since they are the same file).

## Tasks

- [ ] `deploy/scripts/setup-opal.R`: create projects `study1` and `study2`, each with resource `delphi`
  on `DSDARWIN_CDM_PATH` and viewable by the analyst. Replaces `dsdarwin.delphi`.
- [ ] `examples/cdm-test.R`, `examples/Heron-study/CodeToRun.R`: two `builder$append()` (servers
  `study1`, `study2`, same URL), `ds.cdmFromCon(list(study1 = "study1.delphi", study2 = "study2.delphi"))`.
  `cdm-test.R` also shows a call on one study only (`datasources = conns["study1"]`).
- [ ] `ds.cdmFromCon` roxygen example: the new resource names.

No client or server function changes: every `ds.*` already takes `datasources`, and
`ds.cdmFromCon()` already takes one resource per server.

## Check

`tilt up` (or `Rscript deploy/scripts/setup-opal.R`), then `Rscript examples/cdm-test.R` prints one
result per study.

## ADR candidates

None.
