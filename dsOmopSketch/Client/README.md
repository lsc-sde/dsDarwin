# dsOmopSketchClient

This package demonstrates wrapped functions of the [OmopSketch](https://ohdsi.github.io/OmopSketch/)
package, follow the website for more information.

[DataSHIELD](https://datashield.org/) runs
[OmopSketch](https://ohdsi.github.io/OmopSketch/)
at each site. Each site summarises its own OMOP CDM, from the snapshot and
person table to clinical records and trends over time. Patient records stay
local and only summary statistics come back, with counts below the site's
disclosure threshold suppressed.

## Installation

Install the shared helper first, then this package.

From GitHub:

```r
install.packages("devtools")
devtools::install_github("lsc-sde/dsDarwin", subdir = "helpers/dsDarwinHelpers/Client", ref = "main")
devtools::install_github("lsc-sde/dsDarwin", subdir = "dsOmopSketch/Client", ref = "main")
```

Or from a local clone, with the top-level `dsDarwin` folder as the working
directory:

```r
install.packages("devtools")
devtools::install("helpers/dsDarwinHelpers/Client")
devtools::install("dsOmopSketch/Client")
```

Each site also needs the server package `dsOmopSketch` installed in its
Opal/Rock server, and the `cdm` made with `ds.cdmFromCon` from
`dsCDMConnectorClient`.
