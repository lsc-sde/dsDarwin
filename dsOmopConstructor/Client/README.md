# dsOmopConstructorClient

This package demonstrates wrapped functions of the [OmopConstructor](https://ohdsi.github.io/OmopConstructor/)
package, follow the website for more information.

[DataSHIELD](https://datashield.org/) runs
[OmopConstructor](https://ohdsi.github.io/OmopConstructor/)
at each site. Each site rebuilds the observation period table of its own OMOP
CDM and keeps the result in the server session. Patient records stay local and
nothing comes back.

## Installation

Install the shared helper first, then this package.

From GitHub:

```r
install.packages("devtools")
devtools::install_github("lsc-sde/dsDarwin", subdir = "helpers/dsDarwinHelpers/Client", ref = "main")
devtools::install_github("lsc-sde/dsDarwin", subdir = "dsOmopConstructor/Client", ref = "main")
```

Or from a local clone, with the top-level `dsDarwin` folder as the working
directory:

```r
install.packages("devtools")
devtools::install("helpers/dsDarwinHelpers/Client")
devtools::install("dsOmopConstructor/Client")
```

Each site also needs the server package `dsOmopConstructor` installed in its
Opal/Rock server, and the `cdm` made with `ds.cdmFromCon` from
`dsCDMConnectorClient`.
