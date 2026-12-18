# dsDarwin

Standardised analytical packages from **DARWIN EU** and **OHDSI** provide validated, reproducible methods for generating real-world evidence across Observational Medical Outcomes Partnership (**OMOP**) Common Data Model databases. Conducting these analyses through a federated network model is essential because it allows researchers to query diverse, multi-institutional patient populations without centralising sensitive clinical data or breaching governance boundaries. **DataSHIELD** offers a mature, privacy-preserving infrastructure specifically engineered for such federated execution, preventing individual-level data disclosure while returning non-disclosive summary statistics. This repository bridges that gap by wrapping DARWIN EU and OHDSI analytical packages into DataSHIELD-compatible server and client interfaces, enabling privacy-preserving federated execution directly over OMOP-mapped data nodes.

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

## Getting started

This is the installation guide of the dsDarwin this will explain which studies can be run and what you need to have before running the code. 

For this particular example we will be using the HERON - Characterisation study  

### 1. Install Docker and Tilt

Install Docker Desktop (or Docker Engine with the Compose v2 plugin), then install Tilt. 

[Docker installation](https://docs.docker.com/get-docker/) 
[Tilt installation](https://docs.tilt.dev/install.html)

Make sure it is running using terminal or use Docker Desktop

This will be useful commands: 

```sh
docker info
tilt version
```

### 2. Install R and RStudio

Install R first, then RStudio Desktop. In the same terminal, run `Rscript --version` to check that Tilt can find R. If the command is missing, add R's `bin` directory to your PATH and reopen the terminal. 

[Download R](https://cran.r-project.org/)  
[Download RStudio Desktop](https://posit.co/download/rstudio-desktop/)

### 3. Configure `.Renviron`

Download and extract the repository from GitHub, or clone it from a terminal if you have Git installed. [dsDarwin on GitHub](https://github.com/lsc-sde/dsDarwin)

```sh
git clone https://github.com/lsc-sde/dsDarwin.git
cd dsDarwin
```

Using the .Renviron.example create your version of .Renviron this make sure you can add to the Opal your administrator credentials and analyst user. You can create your own admin or analyst info or you can copy from the example

[Environment template](.Renviron.example) 
[Docker Compose configuration](deploy/docker/docker-compose.yml)

### 4. Start the local stack

From the repository root, run these commands in your terminal.

```sh
cd deploy
tilt up
```

Keep Tilt running. Press Space in the Tilt terminal to open its dashboard. The first run can take a while as Tilt builds the Rock image and downloads and loads Delphi-100k. 

Wait for `setup-opal` to finish and check its logs for the message `Opal at http://localhost:8880 set up for 'analyst'.` The URL and username reflect your configuration.

 This step publishes the server packages and prepares the analyst account and data resource.

### 5. Install the client packages in RStudio

In RStudio, choose **Session → Set Working Directory → Choose Directory** and select the top-level `dsDarwin` folder. Run the following in the RStudio Console. Until the dsDarwin client packages are available on CRAN, install them from this checkout, starting with the shared helper. You can install either all packages or keep the desired. See examples

Install packages from Github

```r
install.packages("devtools")
devtools::install_github("lsc-sde/dsDarwin", subdir = "helpers/dsDarwinHelpers/Client", ref = "main")
devtools::install_github("lsc-sde/dsDarwin", subdir = "dsCDMConnector/Client", ref = "main")
...
```

OR if using locally 

```r
install.packages("devtools")
setwd("~/Documents/dsDarwin")
devtools::install("helpers/dsDarwinHelpers/Client")
devtools::install("dsCDMConnector/Client")
...
```

### 6. Run the HERON study example

[HERON study script](examples/Heron-study/CodeToRun.R)

```r
readRenviron(".Renviron") #Or in Rstudio set working directory
source("examples/Heron-study/CodeToRun.R")
```

Look for the exported CSV results and run log in `examples/Heron-study/Results/`.

### 7. See the MLflow traces

`tilt up` also starts MLflow, and Opal sends it a trace of every DataSHIELD call. 

Open [http://localhost:5050](http://localhost:5050) (or the `mlflow` link in the Tilt dashboard) and go to **Experiments → Default → Traces**. Each trace shows the DataSHIELD calls Opal ran with how long each took and any error.

[MLflow Docker Compose configuration](deploy/docker/docker-compose.mlflow.yml)