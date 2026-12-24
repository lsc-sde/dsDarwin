# dsDarwinHelpersClient

Shared client helpers for the dsDarwin packages: they build the
[DataSHIELD](https://datashield.org/) call and send it to every connected
server. Analysts don't call them directly; every other dsDarwin client package
needs this one installed first.

## Installation

From GitHub:

```r
install.packages("devtools")
devtools::install_github("lsc-sde/dsDarwin", subdir = "helpers/dsDarwinHelpers/Client", ref = "main")
```

Or from a local clone, with the top-level `dsDarwin` folder as the working
directory:

```r
install.packages("devtools")
devtools::install("helpers/dsDarwinHelpers/Client")
```
