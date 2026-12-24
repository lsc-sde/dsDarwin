# AGENTS.md

Entry point for every coding agent working in this repo (Claude Code, opencode, GitHub Copilot, goose).

## Project description

dsDarwin wraps DARWIN EU OMOP R packages for DataSHIELD, so analysts can run them on data they cannot see.
First target: **CohortConstructor**, for the [HERON-UK Characterisation](https://github.com/heron-uk/HERON-UK-Characterisation) study on **Delphi-100k**.

Delphi-100k is a synthetic OMOP CDM 5.4 shipped by omock (`omock::mockCdmFromDataset("delphi-100k_5.4", source = "duckdb")`).
It is the first dataset, not the target: the same packages must run on any OMOP CDM, so no Delphi-specific schemas, table names or concept IDs in package code.

Every wrapped function becomes a pair:

- **Server package**: installed in a Rock R-server image, run by Opal, next to the data. Returns only disclosure-checked results.
- **Client package**: what the analyst calls from their own R session. Sends calls to the server and combines the results.

## How a call reaches the data

`ds.*` (client) → DSI → DSOpal → Opal → Rock R server → `*DS` (server package) → data.

- Writing the pair (assign vs aggregate, `inst/DATASHIELD`, DSLite tests): the [client-server-pair](.agents/skills/client-server-pair/SKILL.md) and [dslite-tests](.agents/skills/dslite-tests/SKILL.md) skills.
- Load data: [`DSI::datashield.assign.table()`](https://datashield.github.io/DSI/reference/datashield.assign.table.html), [`DSI::datashield.assign.resource()`](https://datashield.github.io/DSI/reference/datashield.assign.resource.html) (how the `cdm` is loaded: #14).
- Register a server package in Opal: [`opalr::dsadmin.install_package()`](https://www.obiba.org/opalr/reference/dsadmin.install_package.html), then [`opalr::dsadmin.publish_package()`](https://www.obiba.org/opalr/reference/dsadmin.publish_package.html).

## Repo layout

```
dsDarwin/
├── .agents/skills/        # shared agent skills; .claude/skills symlinks here
├── dsCDMConnector/        # wraps CDMConnector: ds.cdmFromCon() -> cdmFromConDS() builds the session `cdm` from an Opal DuckDB resource (resourcer >= 1.6.0)
├── dsCohortConstructor/   # wraps CohortConstructor; folder = server package name
│   ├── Client/            # client R package dsCohortConstructorClient: ds.* functions
│   └── Server/            # server R package dsCohortConstructor: *DS assign/aggregate functions, baked into the Rock image
├── dsCohortCharacteristics/ # wraps CohortCharacteristics (summariseCharacteristics, HERON step 5)
├── ds<DarwinPackage>/     # same Client/Server pair per wrapped DARWIN package
├── helpers/
│   └── dsDarwinHelpers/   # shared by every pair: Server (disclosure control, argument checks), Client (call building, assign/aggregate wrappers)
├── deploy/
│   ├── Tiltfile           # local dev loop: wraps docker/docker-compose.yml
│   ├── docker/            # local stack: Opal + Rock + one-off delphi-setup loader (Delphi-100k DuckDB on the omop-data volume)
│   ├── scripts/           # load-delphi.R (run by delphi-setup), install-server-packages.R (Rock image, CI), setup-opal.R (run by Tilt; Opal admin setup from .Renviron: packages, CDM path, analyst user)
│   ├── Dockerfile         # Rock image: rock-base + pinned DARWIN packages (iteration 9) + the server packages (build context: repo root)
│   ├── yaml/              # (planned) Opal config values and profiles
│   └── k8s/               # (planned) Kubernetes manifests
├── examples/              # runnable analyses: cdm-test.R; Heron-study/ (HERON CodeToRun through DataSHIELD, analyst side; undeveloped calls marked)
├── docs/                  # agent-setup.md, heron-analysis.md (HERON targets vs fedn, #12); (planned) wrapping guide, CONTRIBUTING.md
├── spec/                  # ADRs, constraints, iteration plans
├── pkgdown/               # _pkgdown.yml shared by every Client site + build.R (adds each site's source link and URL from its folder)
├── website/               # Zensical site source (zensical.toml): index.md, packages.md (links to the pkgdown sites) + symlinks to spec/ and docs/; preview: uvx zensical serve
└── .github/workflows/     # docs.yml: Zensical + pkgdown sites to GitHub Pages; (planned) R CMD check, Rock image build and push
```

Each `Client/` and `Server/` folder is a standalone R package. Build, check and install each one on its own.

## Rules

1. **Spec first.** Read `spec/` before changing behaviour.
   Write an ADR in `spec/adr/` (copy `template.md`) only for a decision that meets the [ADR threshold](spec/README.md#when-to-write-an-adr); most iterations need none or one. If unsure, don't write one: note the choice in the iteration plan or PR and let a human decide.
   Agent-written ADRs stay `Proposed`, at most one per PR, and name the threshold they meet. Only a human sets `Accepted`.
2. **Constraints.** Read every file in [spec/constraints/](spec/constraints/) and follow them.
3. Every agent: before coding, write `spec/iteration-plans/iteration-N-<slug>-plan.md` (naming in [spec/README.md](spec/README.md)) and list any ADR candidates in it.
   With superpowers, save `brainstorming` designs and `writing-plans` plans there, not in `docs/superpowers/`.
4. **TDD.** Write a failing `testthat` test first before writing the implementation code. For a bug or regression, first add a test that reproduces it, then fix it; the test stays so it can't come back.
   Unit tests use the omock `GiBleed` CDM (6 MB); Delphi-100k (1.5 GB) is for end-to-end runs.

## Build, check, test

Run these from the repo root, once per package (`helpers/dsDarwinHelpers/Server`, `helpers/dsDarwinHelpers/Client`, `dsCDMConnector/Server`, `dsCDMConnector/Client`, `dsCohortConstructor/Server`, `dsCohortConstructor/Client`; install the helpers first):

```sh
Rscript -e 'devtools::document("dsCohortConstructor/Server")'   # roxygen -> NAMESPACE, man/
Rscript -e 'devtools::test("dsCohortConstructor/Server")'       # testthat
Rscript -e 'devtools::check("dsCohortConstructor/Server")'      # R CMD check
Rscript -e 'devtools::install("dsCohortConstructor/Server")'
Rscript pkgdown/build.R dsCDMConnector/Client                  # pkgdown site (Clients only); no argument builds every Client
```

## Reference docs

Link to these docs, do not copy them into the repo.
MCP servers, skills and plugins for agents: [docs/agent-setup.md](docs/agent-setup.md).
Cohort table, its attributes, and what stays on the server vs what can come back: [docs/omop-cohort-table.md](docs/omop-cohort-table.md).

**Specs (this repo)**
- [spec/README.md](spec/README.md): what goes where and the naming scheme
- [spec/adr/](spec/adr/): architecture decision records
- [spec/constraints/](spec/constraints/): constraints every change must follow
- [spec/iteration-plans/](spec/iteration-plans/): what is built in each iteration

**Opal / DataSHIELD**
- Opal docs: https://opaldoc.obiba.org/en/latest/
- DataSHIELD admin in Opal: https://opaldoc.obiba.org/en/latest/web-user-guide/administration/datashield.html
- Rock R server docs: https://rockdoc.obiba.org/en/latest/
- opalr (Opal R client): https://www.obiba.org/opalr/
- DSI (DataSHIELD interface): https://datashield.github.io/DSI/
- DSOpal (DSI driver for Opal): https://datashield.github.io/DSOpal/
- DSLite: https://datashield.github.io/DSLite/
- DataSHIELD wiki: https://wiki.datashield.org/

**Context7**
- Use the context7 mcp for the fresh documentation for the new tools or if current link docs above don't answer the question

**DARWIN EU**
- CohortConstructor: https://ohdsi.github.io/CohortConstructor/
- omopgenerics: https://darwin-eu.github.io/omopgenerics/
- CDMConnector: https://darwin-eu.github.io/CDMConnector/
- omock (mock and synthetic CDMs, incl. Delphi-100k): https://ohdsi.github.io/omock/
- Also used by HERON: [OmopSketch](https://ohdsi.github.io/OmopSketch/), [CohortCharacteristics](https://darwin-eu.github.io/CohortCharacteristics/), [PatientProfiles](https://darwin-eu.github.io/PatientProfiles/), [OmopConstructor](https://ohdsi.github.io/OmopConstructor/)
- HERON-UK Characterisation study: https://github.com/heron-uk/HERON-UK-Characterisation
