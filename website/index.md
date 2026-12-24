# dsDarwin

dsDarwin wraps [DARWIN EU](https://www.darwin-eu.org/) and OHDSI analytical packages for [DataSHIELD](https://www.datashield.org/), so analysts can run them on OMOP CDM data they cannot see.
Each wrapped function is a pair: a client `ds.*` function the analyst calls, and a server `*DS` function that runs next to the data and returns only disclosure-checked results.

- [Specification](spec/README.md): ADRs, constraints and iteration plans.
- [Docs](docs/agent-setup.md): agent setup, the HERON analysis and the OMOP cohort table.
- [Source code](https://github.com/lsc-sde/dsDarwin)
