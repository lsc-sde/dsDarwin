# dsCDMConnectorClient

This package demonstrates wrapped functions of the [CDMConnector](https://darwin-eu.github.io/CDMConnector/)
package, follow the website for more information.

[DataSHIELD](https://datashield.org/) runs
[CDMConnector](https://darwin-eu.github.io/CDMConnector/)
at each site. Each site opens its OMOP CDM database from an Opal resource set
up by its admin and keeps the `cdm` in the server session. Patient records stay
local, and every other dsDarwin function works on that `cdm`.



## Installation

Install the shared helper first, then this package.

From GitHub:

```r
install.packages("devtools")
devtools::install_github("lsc-sde/dsDarwin", subdir = "helpers/dsDarwinHelpers/Client", ref = "main")
devtools::install_github("lsc-sde/dsDarwin", subdir = "dsCDMConnector/Client", ref = "main")
```

Or from a local clone, with the top-level `dsDarwin` folder as the working
directory:

```r
install.packages("devtools")
devtools::install("helpers/dsDarwinHelpers/Client")
devtools::install("dsCDMConnector/Client")
```

Each site also needs the server package `dsCDMConnector` installed in its
Opal/Rock server, and an Opal resource pointing to its OMOP CDM database.
