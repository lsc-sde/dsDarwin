#Sharable build site for package down functions
shared <- yaml::read_yaml("pkgdown/_pkgdown.yml")
pkgs <- sub("/+$", "", commandArgs(trailingOnly = TRUE))
if (length(pkgs) == 0) {
  pkgs <- dirname(Sys.glob(c(
    "ds*/Client/DESCRIPTION",
    "helpers/*/Client/DESCRIPTION"
  )))
}
for (pkg in pkgs) {
  shared$repo$url$source <- paste0(
    "https://github.com/lsc-sde/dsDarwin/blob/main/",
    pkg,
    "/"
  )
  shared$url <- paste0(
    "https://lsc-sde.github.io/dsDarwin/",
    basename(dirname(pkg))
  )
  devtools::document(pkg)
  pkgdown::build_site(pkg, override = shared, preview = FALSE, devel = TRUE)
}
