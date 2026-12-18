# dsCohortConstructorClient

This package demonstrates wrapped functions of the [CohortConstructor](https://ohdsi.github.io/CohortConstructor/)
package, follow the website for more information.

[DataSHIELD](https://datashield.org/) runs
[CohortConstructor](https://ohdsi.github.io/CohortConstructor/)
at each site. Each site builds cohorts from its own OMOP CDM and keeps them in
the server `cdm`. Patient records stay local and nothing comes back; summarise
the cohorts with the other dsDarwin packages, such as
`dsCohortCharacteristicsClient`.

## Installation

Install the shared helper first, then this package.

From GitHub:

```r
install.packages("devtools")
devtools::install_github("lsc-sde/dsDarwin", subdir = "helpers/dsDarwinHelpers/Client", ref = "main")
devtools::install_github("lsc-sde/dsDarwin", subdir = "dsCohortConstructor/Client", ref = "main")
```

Or from a local clone, with the top-level `dsDarwin` folder as the working
directory:

```r
install.packages("devtools")
devtools::install("helpers/dsDarwinHelpers/Client")
devtools::install("dsCohortConstructor/Client")
```

Each site also needs the server package `dsCohortConstructor` installed in its
Opal/Rock server, and the `cdm` made with `ds.cdmFromCon` from
`dsCDMConnectorClient`.
