#!/usr/bin/env Rscript
# render-german.R
# Moves German .de.html files from docs/ to docs/de/ and fixes relative paths
# Run this AFTER quarto render to organize German content

library(fs)
library(stringr)
library(purrr)
library(readr)
library(cli)

# Source utility functions
source(file.path(getwd(), "R", "render-german-utils.R"))

#' Process a single German HTML file
#' @param src_path Source file path
#' @param docs_dir Docs directory path
#' @param de_dir German output directory path
#' @return Destination path on success, NULL on failure
process_german_file <- function(src_path, docs_dir, de_dir) {
  rel_path <- path_rel(src_path, docs_dir)
  dest_rel <- str_replace(rel_path, "\\.de\\.html$", ".html")
  dest_path <- path(de_dir, dest_rel)

  dir_create(path_dir(dest_path))

  # Read -> transform -> write pipeline
  src_path |>
    read_file() |>
    translate_navbar() |>
    fix_relative_paths() |>
    write_file(dest_path)

  file_delete(src_path)

  # Handle associated _files directory (e.g., foo.de.html -> foo.de_files)
  files_dir <- str_replace(src_path, "\\.html$", "_files")

  if (dir_exists(files_dir)) {
    dest_files <- str_replace(dest_path, "\\.html$", "_files")
    if (dir_exists(dest_files)) dir_delete(dest_files)
    file_move(files_dir, dest_files)
    cli_alert_info("  (moved _files directory)")
  }

  dest_path
}

# --- Main script ---

cli_alert_info("Organizing German content...")

docs_dir <- path(getwd(), "docs")
de_dir <- path(docs_dir, "de")
dir_create(de_dir)

# Find German HTML files, excluding those already in /de/
de_files <- dir_ls(docs_dir, recurse = TRUE, glob = "*.de.html") |>
  keep(\(f) !str_detect(f, "/de/"))

if (length(de_files) == 0) {
  cli_alert_warning("No German content files found (*.de.html in docs/)")
  cli_alert_info("Run 'quarto render' first to generate the site.")
  quit(status = 0)
}

cli_alert_info("Found {length(de_files)} German content files to organize")

# Process all files with error handling
safe_process <- possibly(process_german_file, otherwise = NULL)

results <- de_files |>
  set_names() |>
  map(\(f) {
    cli_alert("Processing: {path_rel(f, docs_dir)}")
    safe_process(f, docs_dir, de_dir)
  })

# Report results
successes <- compact(results)
failures <- length(results) - length(successes)

cli_alert_success("Organization complete:")
cli_bullets(c(
  " " = "Processed: {length(successes)}",
  " " = "Failed: {failures}"
))

if (failures > 0) {
  quit(status = 1)
}
