---
icon: lucide/shield
---

# dsDarwin

Standardised analytical packages from [DARWIN EU](https://www.darwin-eu.org/) and OHDSI provide validated, reproducible methods for generating real-world evidence across Observational Medical Outcomes Partnership (OMOP) Common Data Model databases. Conducting these analyses through a federated network model is essential because it allows researchers to query diverse, multi-institutional patient populations without centralising sensitive clinical data or breaching governance boundaries. [DataSHIELD](https://www.datashield.org/) offers a mature, privacy-preserving infrastructure specifically engineered for such federated execution, preventing individual-level data disclosure while returning non-disclosive summary statistics. This repository bridges that gap by wrapping DARWIN EU and OHDSI analytical packages into DataSHIELD-compatible server and client interfaces, enabling privacy-preserving federated execution directly over OMOP-mapped data nodes.

## What dsDarwin does

Each wrapped function is a pair: a client `ds.*` function the analyst calls, and a server `*DS` function that runs next to the data.

1. **Analyst** logs in to one or more sites and calls a `ds.*` function from their own R session
2. **Opal** at each site passes the call to its R server
3. **Server function** runs the DARWIN package on that site's OMOP CDM
4. **Disclosure-checked results** come back to the analyst, one per site

## Key properties

- **Patient records stay local**: the CDM and its cohorts never leave the server session
- **Small counts suppressed**: summaries hide counts below each site's disclosure threshold
- **Many sites at once**: the same call runs at every connected site
- **Familiar functions**: `ds.conceptCohort()` runs `CohortConstructor::conceptCohort()`

## Quick start

With `connections` from `DSI::datashield.login()`:

```r
library(dsCDMConnectorClient)
library(dsCohortConstructorClient)
library(dsCohortCharacteristicsClient)

# open the OMOP CDM at each site
ds.cdmFromCon("dsdarwin.delphi", datasources = connections)

# build a cohort of adults
ds.demographicsCohort("cdm", "population", ageRange = c(18, 150),
                      datasources = connections)

# summarise it
ds.summariseCharacteristics("cdm", "population", datasources = connections)
```

See [Packages](packages.md) for installation and every function.

## Documentation structure

| Section | Contents |
|---|---|
| [Packages](packages.md) | Function reference for each client package |
| [Agent setup](docs/agent-setup.md) | Setting up coding agents to work on dsDarwin |
| [HERON analysis](docs/heron-analysis.md) | What the HERON-UK Characterisation study needs |
| [OMOP cohort table](docs/omop-cohort-table.md) | What a cohort table holds and what can be returned |
| [Specification](spec/README.md) | ADRs, constraints and iteration plans |
