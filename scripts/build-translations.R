#!/usr/bin/env Rscript
# build-translations.R
# Scans project for .qmd files and generates _translations.yml
# Run this before quarto render to build the translation registry

library(yaml)
library(fs)
library(purrr)
library(stringr)
library(cli)

# Source utility functions
source(file.path(getwd(), "R", "build-translations-utils.R"))

# --- Main script ---

cli_alert_info("Building translation registry...")

project_root <- getwd()

exclude_patterns <- c(
  "^_extensions/",
  "^docs/",
  "/template/",
  "^_site/",
  "^\\.quarto/"
)

# Find and filter .qmd files
qmd_files <- dir_ls(project_root, recurse = TRUE, glob = "*.qmd") |>
  path_rel(project_root) |>
  exclude_paths(exclude_patterns) |>
  discard(\(f) str_detect(f, "\\.de\\.qmd$"))

# Build translation entries
translations <- qmd_files |>
  set_names() |>
  map(\(f) build_translation_entry(f, project_root))

# Use output paths as keys
names(translations) <- map_chr(translations, "en")

# Log results
walk(translations, \(entry) {
  if (!is.na(entry$de)) {
    cli_alert_success("{entry$en} -> {entry$de}")
  } else {
    cli_alert_warning("{entry$en} (no German translation)")
  }
})

# Write registry
n_translated <- sum(map_lgl(translations, \(x) !is.na(x$de)))
output <- list(
  generated = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
  total_pages = length(translations),
  translated = n_translated,
  translations = translations
)

write_yaml(output, "_translations.yml")

cli_alert_success("Generated _translations.yml:")
cli_bullets(c(
  " " = "Total pages: {output$total_pages}",
  " " = "Translated: {output$translated}",
  " " = "Missing: {output$total_pages - output$translated}"
))
