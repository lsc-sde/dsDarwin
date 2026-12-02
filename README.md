# dsDarwin

DataShield wrapped versions of Darwin packages

## Packages

| Package | Function | Client | Server | Unit tests |
|---|---|:-:|:-:|---|
| [CohortConstructor](https://ohdsi.github.io/CohortConstructor/) | `ds.conceptCohort` | ✅ | ✅ | [Client](dsCohortConstructor/Client/tests/testthat) · [Server](dsCohortConstructor/Server/tests/testthat) |
| | `ds.demographicsCohort` | ✅ | ✅ | |
| | `ds.renameCohort` | ✅ | ✅ | |
| | `ds.trimToDateRange` | ✅ | ✅ | |
| | `ds.measurementCohort` | ❌ | ❌ | |
| | `ds.requireDemographics` | ❌ | ❌ | |
| | `ds.requireInDateRange` | ❌ | ❌ | |
| [CohortCharacteristics](https://darwin-eu.github.io/CohortCharacteristics/) | `ds.summariseCharacteristics` | ✅ | ✅ | [Client](dsCohortCharacteristics/Client/tests/testthat) · [Server](dsCohortCharacteristics/Server/tests/testthat) |
| | `ds.summariseCohortCount` | ❌ | ❌ | |
| | `ds.summariseCohortAttrition` | ❌ | ❌ | |
| | `ds.summariseLargeScaleCharacteristics` | ❌ | ❌ | |
| | `ds.summariseCohortOverlap` | ❌ | ❌ | |
| [OmopSketch](https://ohdsi.github.io/OmopSketch/) | `ds.summariseOmopSnapshot` | ✅ | ✅ | [Client](dsOmopSketch/Client/tests/testthat) · [Server](dsOmopSketch/Server/tests/testthat) |
| | `ds.summarisePerson` | ✅ | ✅ | |
| | `ds.summariseClinicalRecords` | ✅ | ✅ | |
| | `ds.summariseObservationPeriod` | ✅ | ✅ | |
| | `ds.summariseTrend` | ✅ | ✅ | |
| [PatientProfiles](https://darwin-eu.github.io/PatientProfiles/) | `ds.addSexQuery` | ❌ | ❌ | |
| [OmopConstructor](https://ohdsi.github.io/OmopConstructor/) | `ds.buildObservationPeriod` | ✅ | ✅ | [Client](dsOmopConstructor/Client/tests/testthat) · [Server](dsOmopConstructor/Server/tests/testthat) |

## Studies

| Study | Package | Function | Ready | Study code |
|---|---|---|:-:|---|
| [HERON-UK Characterisation](https://github.com/heron-uk/HERON-UK-Characterisation) | OmopSketch | `ds.summariseOmopSnapshot` | ✅ | [CodeToRun.R](examples/Heron-study/CodeToRun.R) |
| | CohortConstructor | `ds.demographicsCohort` | ✅ | |
| | CohortConstructor | `ds.renameCohort` | ✅ | |
| | CohortConstructor | `ds.trimToDateRange` | ✅ | |
| | CohortCharacteristics | `ds.summariseCharacteristics` | ✅ | |
| | OmopSketch | `ds.summarisePerson` | ✅ | |
| | OmopSketch | `ds.summariseObservationPeriod` | ✅ | |
| | OmopSketch | `ds.summariseClinicalRecords` | ✅ | |
| | OmopSketch | `ds.summariseTrend` | ✅ | |
| | PatientProfiles | `ds.addSexQuery` | ❌ | |
| | OmopConstructor | `ds.buildObservationPeriod` | ✅ | |
