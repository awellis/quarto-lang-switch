# Helper to source utility files from the correct location

# testthat runs from tests/testthat/, so we need to go up two levels
project_root <- normalizePath(file.path(getwd(), "..", ".."))

source(file.path(project_root, "R", "build-translations-utils.R"))
source(file.path(project_root, "R", "render-german-utils.R"))
