# dsCohortCharacteristicsClient

This package demonstrates wrapped functions of the [CohortCharacteristics](https://darwin-eu.github.io/CohortCharacteristics/)
package, follow the website for more information. 

[DataSHIELD](https://datashield.org/) runs
[CohortCharacteristics](https://darwin-eu.github.io/CohortCharacteristics/)
at each site. Each site keeps its patient records local and returns only
summary statistics, with counts below its disclosure threshold suppressed.



## Installation

Install the shared helper first, then this package.

From GitHub:

```r
install.packages("devtools")
devtools::install_github("lsc-sde/dsDarwin", subdir = "helpers/dsDarwinHelpers/Client", ref = "main")
devtools::install_github("lsc-sde/dsDarwin", subdir = "dsCohortCharacteristics/Client", ref = "main")
```

Or from a local clone, with the top-level `dsDarwin` folder as the working
directory:

```r
install.packages("devtools")
devtools::install("helpers/dsDarwinHelpers/Client")
devtools::install("dsCohortCharacteristics/Client")
```

Each site also needs the server package `dsCohortCharacteristics` installed
in its Opal/Rock server.
