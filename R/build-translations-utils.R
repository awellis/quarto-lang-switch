# build-translations-utils.R
# Pure functions for build-translations.R

library(purrr)
library(stringr)
library(fs)

#' Filter out paths matching exclusion patterns
#' @param paths Character vector of file paths
#' @param patterns Character vector of regex patterns to exclude
#' @return Filtered character vector
exclude_paths <- function(paths, patterns) {
  discard(paths, \(p) any(str_detect(p, patterns)))
}

#' Convert a .qmd path to its output HTML path
#' @param qmd_path Path to a .qmd file (relative)
#' @return Output path with leading slash, index files as directories
format_output_path <- function(qmd_path) {
  qmd_path |>
    str_replace("\\.qmd$", ".html") |>
    str_replace("/index\\.html$", "/") |>
    str_replace("^index\\.html$", "/") |>
    (\(p) if (!str_starts(p, "/")) paste0("/", p) else p)()
}

#' Build a translation entry for a given English .qmd file
#' @param qmd_path Path to English .qmd file (relative)
#' @param project_root Project root directory
#' @return List with en and de paths (de is NA if no translation exists)
build_translation_entry <- function(qmd_path, project_root) {
  de_file <- str_replace(qmd_path, "\\.qmd$", ".de.qmd")
  en_path <- format_output_path(qmd_path)
  de_path <- paste0("/de", en_path)

  has_de <- file_exists(path(project_root, de_file))

  list(
    en = en_path,
    de = if (has_de) de_path else NA_character_
  )
}
