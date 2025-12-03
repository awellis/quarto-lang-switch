# Integration tests for build scripts
# Utilities are sourced by helper-source.R

library(yaml)
library(fs)

test_that("build-translations generates valid _translations.yml", {
  withr::with_tempdir({
    # Create a minimal project structure
    dir_create("subdir")
    file_create("index.qmd")
    file_create("index.de.qmd")
    file_create("subdir/page.qmd")

    project_root <- getwd()

    # Simulate what build-translations.R does
    qmd_files <- dir_ls(project_root, recurse = TRUE, glob = "*.qmd") |>
      path_rel(project_root) |>
      purrr::discard(\(f) stringr::str_detect(f, "\\.de\\.qmd$"))

    translations <- qmd_files |>
      purrr::set_names() |>
      purrr::map(\(f) build_translation_entry(f, project_root))

    names(translations) <- purrr::map_chr(translations, "en")

    output <- list(
      generated = format(Sys.time(), "%Y-%m-%d %H:%M:%S"),
      total_pages = length(translations),
      translated = sum(purrr::map_lgl(translations, \(x) !is.na(x$de))),
      translations = translations
    )

    write_yaml(output, "_translations.yml")

    # Verify output
    expect_true(file_exists("_translations.yml"))

    result <- read_yaml("_translations.yml")
    expect_equal(result$total_pages, 2)
    expect_equal(result$translated, 1)
    expect_equal(result$translations$`/`$de, "/de/")
    expect_true(is.na(result$translations$`/subdir/page.html`$de))
  })
})

test_that("render-german processes HTML files correctly", {
  withr::with_tempdir({
    # Create docs structure with German HTML file
    dir_create("docs")

    sample_html <- paste0(
      '<!DOCTYPE html>\n',
      '<html>\n',
      '<head>\n',
      '  <link href="site_libs/quarto.css" rel="stylesheet">\n',
      '  <meta name="quarto:offset" content="">\n',
      '</head>\n',
      '<body>\n',
      '  <nav>\n',
      '    <a href="../index.html">Home</a>\n',
      '    <span class="menu-text">Research</span>\n',
      '    <span class="menu-text">Teaching</span>\n',
      '  </nav>\n',
      '</body>\n',
      '</html>'
    )

    readr::write_file(sample_html, "docs/index.de.html")

    # Process the file
    docs_dir <- path(getwd(), "docs")
    de_dir <- path(docs_dir, "de")
    dir_create(de_dir)

    src_path <- path(docs_dir, "index.de.html")
    dest_path <- path(de_dir, "index.html")

    processed <- src_path |>
      readr::read_file() |>
      translate_navbar() |>
      fix_relative_paths()

    readr::write_file(processed, dest_path)

    # Verify transformations
    result <- readr::read_file(dest_path)

    # Check path fixes
    expect_match(result, 'href="../site_libs/quarto.css"')
    expect_match(result, 'content="../"')

    # Check navbar translations
    expect_match(result, "Forschung")
    expect_match(result, "Lehre")
    expect_no_match(result, ">Research<")
    expect_no_match(result, ">Teaching<")

    # Check link fix
    expect_match(result, 'href="/de/index.html"')
  })
})

test_that("full pipeline works with example directory structure", {
  # Skip if example directory doesn't exist
  skip_if_not(dir_exists("example"))

  withr::with_tempdir({
    # Copy example structure
    dir_copy(path(getwd(), "..", "example"), "example")

    project_root <- path(getwd(), "example")

    # Run build-translations logic
    qmd_files <- dir_ls(project_root, recurse = TRUE, glob = "*.qmd") |>
      path_rel(project_root) |>
      purrr::discard(\(f) stringr::str_detect(f, "\\.de\\.qmd$"))

    expect_gt(length(qmd_files), 0)

    translations <- qmd_files |>
      purrr::set_names() |>
      purrr::map(\(f) build_translation_entry(f, project_root))

    # Should find at least the index files
    expect_true(any(purrr::map_lgl(translations, \(x) !is.na(x$de))))
  })
})
