# Tests for render-german utility functions
# Utilities are sourced by helper-source.R

# --- fix_relative_paths tests ---

test_that("fix_relative_paths adds ../ to existing ../ paths", {
  html <- '<link href="../styles.css">'
  result <- fix_relative_paths(html)
  expect_match(result, 'href="../../styles.css"')
})

test_that("fix_relative_paths adds ../ to site_libs references", {
  html <- '<script src="site_libs/quarto.js"></script>'
  result <- fix_relative_paths(html)
  expect_match(result, 'src="../site_libs/quarto.js"')
})

test_that("fix_relative_paths converts ./ to ../", {
  html <- '<a href="./page.html">Link</a>'
  result <- fix_relative_paths(html)
  expect_match(result, 'href="../page.html"')
})

test_that("fix_relative_paths handles search.json", {
  html <- '"search.json"'
  result <- fix_relative_paths(html)
  expect_match(result, '"../search.json"')
})

test_that("fix_relative_paths handles quarto:offset", {
  html <- '<meta name="quarto:offset" content="">'
  result <- fix_relative_paths(html)
  expect_match(result, 'content="../"')
})

test_that("fix_relative_paths handles nested ../ paths", {
  html <- '<link href="../../deep/styles.css">'
  result <- fix_relative_paths(html)
  expect_match(result, 'href="../../../deep/styles.css"')
})

# --- translate_navbar tests ---

test_that("translate_navbar translates Research to Forschung", {
  html <- '<span class="menu-text">Research</span>'
  result <- translate_navbar(html)
  expect_match(result, '<span class="menu-text">Forschung</span>')
})

test_that("translate_navbar translates Teaching to Lehre", {
  html <- '<span class="menu-text">Teaching</span>'
  result <- translate_navbar(html)
  expect_match(result, '<span class="menu-text">Lehre</span>')
})
test_that("translate_navbar translates About to Über uns", {
  html <- '<span class="menu-text">About</span>'
  result <- translate_navbar(html)
  expect_match(result, '<span class="menu-text">Über uns</span>')
})

test_that("translate_navbar fixes research link", {
  html <- '<a href="../../research/index.html">Research</a>'
  result <- translate_navbar(html)
  expect_match(result, 'href="/de/research/index.html"')
})

test_that("translate_navbar fixes teaching link", {
  html <- '<a href="../teaching/index.html">Teaching</a>'
  result <- translate_navbar(html)
  expect_match(result, 'href="/de/teaching/index.html"')
})

test_that("translate_navbar fixes home link", {
  html <- '<a href="../index.html">Home</a>'
  result <- translate_navbar(html)
  expect_match(result, 'href="/de/index.html"')
})

test_that("translate_navbar handles multiple translations in one document", {
  html <- paste0(
    '<span class="menu-text">Research</span>',
    '<span class="menu-text">Teaching</span>',
    '<span class="menu-text">About</span>'
  )
  result <- translate_navbar(html)

  expect_match(result, "Forschung")
  expect_match(result, "Lehre")
  expect_match(result, "Über uns")
  expect_no_match(result, ">Research<")
  expect_no_match(result, ">Teaching<")
  expect_no_match(result, ">About<")
})
