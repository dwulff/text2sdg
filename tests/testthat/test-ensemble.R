# Test that detect_sdg returns an error when the input is not a character vector or a tCorpus object
test_that("detect_sdg returns an error when the input is not a character vector or a tCorpus object", {
  test_text <- 1:2
  expect_error(detect_sdg(test_text), "Argument text must be either class character or corpustools::tCorpus.")
})

# Test that detect_sdg returns an error when the synthetic argument is not one of "none", "third", "equal", or "triple"
test_that("detect_sdg returns an error when the synthetic argument is not one of 'none', 'third', 'equal', or 'triple'", {
  test_text <- c("Test text for SDG", "Test text for SDGs")
  expect_error(detect_sdg(test_text, synthetic = "invalid"), 'Argument synthetic must be one or more of "none","third","equal", or "triple".')
})

# Test that detect_sdg works when no SDGs are detected and that it returns a tibble with the correct columns
test_that("detect_sdg returns a tibble", {
  skip_on_cran()
  test_text <- c("a")
  expected_result <- tibble::tibble(
    document = factor(),
    sdg = character(),
    system = character(),
    hit = integer()
  )
  result <- detect_sdg(test_text)

  expect_equal(result, expected_result)
})

# Test that detect_sdg throws expected error with empty string as input
test_that("run detect_sdg with empty string", {
  test_text <- c("")
  expect_error(detect_sdg(test_text), "Argument text must not be an empty string.")
})


# Test that filtering SDGs works
test_that("filtering SDGs works", {
  skip_on_cran()
  test_text <- projects[c(19, 50, 83)]

  result <- detect_sdg(test_text, synthetic = c("none"), sdgs = c(3, 5))

  expect_equal(result %>%
    dplyr::distinct(sdg) %>%
    dplyr::pull(sdg), c("SDG-03", "SDG-05"))
})

# Test that system_hits attribute is preserved when ensemble returns no hits
test_that("detect_sdg preserves system_hits when ensemble predictions are all 0", {
  skip_on_cran()
  test_text <- projects[1]

  result <- detect_sdg(test_text, verbose = FALSE)
  expected_system_hits <- detect_sdg_systems(
    text = test_text,
    systems = c("Aurora", "Elsevier", "Auckland", "SIRIS", "SDSN", "SDGO"),
    output = "documents",
    verbose = FALSE
  )

  expect_equal(nrow(result), 0)
  expect_equal(names(result), c("document", "sdg", "system", "hit"))
  expect_equal(attr(result, "system_hits"), expected_system_hits)
})
