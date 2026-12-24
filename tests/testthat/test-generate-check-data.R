test_that("generate_check_data generates code that revalidates the source", {
  data <- data.frame(
    count = c(1L, 3L, NA),
    species = factor(c("a", "b", "a"), levels = c("a", "b")),
    weight = c(1.5, 2.0, 3.2),
    name = c("x", "y", "z"),
    flag = c(TRUE, FALSE, TRUE),
    grade = ordered(c("lo", "hi", "mid"), levels = c("lo", "mid", "hi")),
    day = as.Date(c("2020-01-01", "2020-06-15", "2020-12-31"))
  )
  code <- generate_check_data(data, data_name = "data")
  expect_identical(eval(parse(text = code)), data)
})

test_that("generate_check_data captures class, range, levels and NAs", {
  data <- data.frame(
    count = c(1L, 3L, NA),
    species = factor(c("a", "b", "a"), levels = c("a", "b")),
    weight = c(1.5, 2.0, 3.2)
  )
  expect_identical(
    generate_check_data(data, data_name = "data"),
    paste0(
      "check_data(\n",
      "  data,\n",
      "  values = list(\n",
      "    count = c(1L, 3L, NA),\n",
      "    species = factor(c(\"a\", \"b\"), levels = c(\"a\", \"b\")),\n",
      "    weight = c(1.5, 3.2)\n",
      "  )\n",
      ")"
    )
  )
})

test_that("generate_check_data uses the name of x by default", {
  my_data <- data.frame(x = 1L)
  code <- generate_check_data(my_data)
  expect_match(code, "^check_data\\(\n  my_data,", fixed = FALSE)
})

test_that("generate_check_data handles missing values", {
  # zero-length (class only) permits NAs; all-NA column
  expect_match(
    generate_check_data(data.frame(x = NA_real_), data_name = "d"),
    "x = numeric(0)",
    fixed = TRUE
  )
  # NA present with values present adds an explicit NA
  expect_match(
    generate_check_data(data.frame(x = c(1, 2, NA)), data_name = "d"),
    "x = c(1, 2, NA)",
    fixed = TRUE
  )
  # ordered factor with NA
  expect_match(
    generate_check_data(
      data.frame(x = ordered(c("a", NA), levels = c("a", "b"))),
      data_name = "d"
    ),
    "x = factor(c(\"a\", \"b\", NA), levels = c(\"a\", \"b\"), ordered = TRUE)",
    fixed = TRUE
  )
})

test_that("generate_check_data backticks non-syntactic names", {
  data <- data.frame(x = 1:3)
  names(data) <- "my col"
  expect_match(
    generate_check_data(data, data_name = "d"),
    "`my col` = c(1L, 3L)",
    fixed = TRUE
  )
})

test_that("generate_check_data handles a data frame with no columns", {
  expect_identical(
    generate_check_data(data.frame(), data_name = "data"),
    "check_data(data)"
  )
})

test_that("generate_check_data prints and returns invisibly", {
  expect_output(generate_check_data(data.frame(x = 1L), data_name = "d"))
  expect_invisible(generate_check_data(data.frame(x = 1L), data_name = "d"))
})

test_that("generate_check_data checks its arguments", {
  expect_chk_error(
    generate_check_data(1),
    "^`1` must be a data.frame[.]$"
  )
  expect_chk_error(
    generate_check_data(data.frame(x = 1), data_name = 1),
    "must be a string"
  )
})

test_that("generate_check_data code passes for fractional dates and times", {
  for (origin in c("2020-01-01", "1960-01-01")) {
    data <- data.frame(
      day = as.Date(origin) + c(0.5, 10.5),
      time = as.POSIXct(origin, tz = "UTC") + c(0.5, 10.5)
    )
    utils::capture.output(code <- generate_check_data(data))
    expect_identical(eval(parse(text = code)), data)
  }
})

expect_code_passes <- function(data) {
  utils::capture.output(code <- generate_check_data(data))
  expect_identical(eval(parse(text = code)), data)
}

test_that("generate_check_data code passes for difftime", {
  data <- data.frame(x = as.difftime(c(1, 2), units = "mins"))
  expect_code_passes(data)
  data$x[2] <- NA
  expect_code_passes(data)
  data$x[1] <- NA
  expect_code_passes(data)
  expect_code_passes(data[0, , drop = FALSE])
})

test_that("generate_check_data code passes for integer64", {
  skip_if_not_installed("bit64")
  data <- data.frame(x = bit64::as.integer64(c("1", "9007199254740993", NA)))
  expect_code_passes(data)
  expect_code_passes(data[1, , drop = FALSE])
  expect_code_passes(data[3, , drop = FALSE])
  expect_code_passes(data[0, , drop = FALSE])
})

test_that("generate_check_data code passes for unusual column names", {
  for (name in c("a`b", "a\\b", "a b", "if", "a\"b")) {
    data <- data.frame(x = 1:2)
    names(data) <- name
    expect_code_passes(data)
  }
})

test_that("generate_check_data omits columns check_data cannot check", {
  data <- data.frame(x = 1:2)
  data$list <- list(1, 2)
  data$lt <- as.POSIXlt(c("2020-01-01", "2020-01-02"), tz = "UTC")
  data$matrix <- matrix(1:4, 2)
  expect_message(
    expect_code_passes(data),
    "^Columns 'list', 'lt' and 'matrix' in `data` are not atomic vectors so are omitted[.]"
  )
  data <- data["list"]
  expect_message(
    expect_code_passes(data),
    "^Column 'list' in `data` is not an atomic vector so is omitted[.]"
  )
})
