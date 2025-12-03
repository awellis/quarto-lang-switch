# Tests for build-translations utility functions
# Utilities are sourced by helper-source.R

test_that("exclude_paths filters out matching patterns", {
  paths <- c(
    "index.qmd",
    "about/index.qmd",
    "_extensions/foo/bar.qmd",
    "docs/output.qmd",
    "_site/index.qmd"
  )

  patterns <- c("^_extensions/", "^docs/", "^_site/")

  result <- exclude_paths(paths, patterns)

  expect_equal(result, c("index.qmd", "about/index.qmd"))
})

test_that("exclude_paths returns all paths when no patterns match", {
  paths <- c("index.qmd", "about/index.qmd")
  patterns <- c("^_extensions/", "^docs/")

  result <- exclude_paths(paths, patterns)

  expect_equal(result, paths)
})

test_that("exclude_paths handles empty input",
{
  expect_equal(exclude_paths(character(0), c("^foo/")), character(0))
})

test_that("format_output_path converts .qmd to .html", {
  expect_equal(format_output_path("about.qmd"), "/about.html")
  expect_equal(format_output_path("research/paper.qmd"), "/research/paper.html")
})

test_that("format_output_path converts index files to directories", {
  expect_equal(format_output_path("index.qmd"), "/")
  expect_equal(format_output_path("teaching/index.qmd"), "/teaching/")
  expect_equal(format_output_path("posts/2024/index.qmd"), "/posts/2024/")
})

test_that("format_output_path adds leading slash", {
  expect_true(startsWith(format_output_path("foo.qmd"), "/"))
  expect_true(startsWith(format_output_path("bar/baz.qmd"), "/"))
})

test_that("build_translation_entry returns correct structure", {
  # Use a temp directory for testing

withr::with_tempdir({
    # Create test files
    dir.create("subdir", recursive = TRUE)
    file.create("index.qmd")
    file.create("index.de.qmd")
    file.create("subdir/page.qmd")
    # No German version for subdir/page.qmd

    project_root <- getwd()

    # Test with German translation
    entry <- build_translation_entry("index.qmd", project_root)
    expect_equal(entry$en, "/")
    expect_equal(entry$de, "/de/")

    # Test without German translation
    entry2 <- build_translation_entry("subdir/page.qmd", project_root)
    expect_equal(entry2$en, "/subdir/page.html")
    expect_true(is.na(entry2$de))
  })
})
