# render-german-utils.R
# Pure functions for render-german.R

library(stringr)
library(purrr)

# --- Replacement tables (data, not code) ---

#' Path fixes for assets when moving files one level deeper into /de/
path_fixes <- c(
  # Paths starting with ../ need one more ../
  '(href|src)="(\\.\\./)'
    = '\\1="../\\2',
  # Root-level site_libs references
  '(href|src)="(site_libs/)'
    = '\\1="../\\2',
  # Paths starting with ./ become ../
  '(href|src)="\\./([^"]*)"'
    = '\\1="../\\2"',
  # search.json references in JSON
  '"(\\.\\./)*search\\.json"'
    = '"../\\1search.json"',
  # quarto:offset meta tag
  '"quarto:offset" content="(\\.\\./)*"'
    = '"quarto:offset" content="../\\1"'
)

#' Navbar text translations
navbar_text <- c(
  "Research" = "Forschung",
  "Teaching" = "Lehre",
  "About"    = "Über uns"
)

#' Navbar link fixes (convert relative to absolute /de/ paths)
navbar_links <- c(
  'href="(\\.\\./)+research/index\\.html"'
    = 'href="/de/research/index.html"',
  'href="(\\.\\./)+teaching/index\\.html"'
    = 'href="/de/teaching/index.html"',
  'href="(\\.\\./)+workshops/index\\.html"'
    = 'href="/de/workshops/index.html"',
  'href="(\\.\\./)+posts/index\\.html"'
    = 'href="/de/posts/index.html"',
  'href="(\\.\\./)+about/index\\.html"'
    = 'href="/de/about/index.html"',
  'href="(\\.\\./)+index\\.html"'
    = 'href="/de/index.html"'
)

# --- Pure functions ---

#' Fix relative paths in HTML content for files moved to /de/
#' @param html HTML content as string
#' @return Modified HTML content
fix_relative_paths <- function(html) {
  str_replace_all(html, path_fixes)
}

#' Build navbar text replacement patterns from translation table
#' @return Named character vector for str_replace_all
build_navbar_patterns <- function() {
  patterns <- str_glue('<span class="menu-text">{names(navbar_text)}</span>')
  replacements <- str_glue('<span class="menu-text">{navbar_text}</span>')
  set_names(replacements, patterns)
}

#' Translate navbar labels and fix links for German pages
#' @param html HTML content as string
#' @return Modified HTML content
translate_navbar <- function(html) {
  text_patterns <- build_navbar_patterns()

  html |>
    str_replace_all(text_patterns) |>
    str_replace_all(navbar_links)
}
