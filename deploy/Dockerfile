# Use the repository root as the build context. .dockerignore limits which
# files Docker receives.
# Ruck and the Delphi loader share this image so they use the same DuckDB
# version to read and write the Delphi-100k database.
FROM obiba/ruck:0.1.1-R4.6.2

# The Ruck base image sets the R version.
# The list includes packages that dsDarwin has yet to wrap. When adding a
# wrapper for another HERON package, add its tested version here.
RUN Rscript -e 'pak::pak(c( \
      "CohortConstructor@0.6.3", "CDMConnector@2.8.0", "omopgenerics@1.4.2", \
      "PatientProfiles@1.6.1", "CohortCharacteristics@1.1.3", \
      "OmopConstructor@0.3.0", "OmopSketch@1.1.1", "duckdb@2.0.1"))'

# Install the local R packages under ds*/Server and helpers/*/Server into
# the image so Ruck can load them at runtime. The installer handles package
# dependencies and checks that each server package loads.
COPY . /tmp/dsdarwin
RUN Rscript /tmp/dsdarwin/deploy/scripts/install-server-packages.R /tmp/dsdarwin \
 && rm -rf /tmp/dsdarwin
