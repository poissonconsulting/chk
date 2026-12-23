test_that("vld_whole_numeric", {
  expect_true(vld_whole_numeric(numeric(0)))
  expect_true(vld_whole_numeric(integer(0)))
  expect_false(vld_whole_numeric(logical(0)))
  expect_true(vld_whole_numeric(Inf))
  expect_true(vld_whole_numeric(NA_integer_))
  expect_true(vld_whole_numeric(NA_real_))
  expect_false(vld_whole_numeric(NA))
  expect_true(vld_whole_numeric(1))
  expect_true(vld_whole_numeric(1L))
  expect_false(vld_whole_numeric(1.1))
  expect_false(vld_whole_numeric(-1.1))
  expect_true(vld_whole_numeric(c(1, 2)))
  expect_false(vld_whole_numeric(TRUE))
})

test_that("chk_whole_numeric", {
  expect_identical(chk_whole_numeric(1L), 1L)
  expect_invisible(chk_whole_numeric(1L))
  expect_identical(chk_whole_numeric(1), 1)
  expect_identical(chk_whole_numeric(Inf), Inf)
  expect_chk_error(
    chk_whole_numeric(TRUE),
    "^`TRUE` must be a whole numeric vector [(]integer vector or double equivalent[)][.]$"
  )
  expect_chk_error(
    chk_whole_numeric(TRUE, x_name = "`c(1,2)`"),
    "^`c[(]1,2[)]` must be a whole numeric vector [(]integer vector or double equivalent[)][.]$"
  )
})

test_that("vld_list", {
  expect_true(vld_list(list()))
  expect_true(vld_list(list(1)))
  expect_true(vld_list(list(x = 1)))
  x <- list(x = 1)
  class(x) <- "nlist"
  expect_true(vld_list(x))
  expect_false(vld_list(1))
})

test_that("chk_list", {
  expect_identical(chk_list(list()), list())
  expect_invisible(chk_list(list()))
  expect_chk_error(chk_list(1), "^`1` must be a list[.]$")
  expect_chk_error(
    chk_list(1, x_name = "`list()`"),
    "^`list[(][)]` must be a list[.]$"
  )
})

test_that("vld_function", {
  expect_true(vld_function(c))
  expect_true(vld_function(function() {}))
  expect_false(vld_function(1))
})

test_that("vld_function with flag formals", {
  expect_true(vld_function(function() {}, formals = FALSE))
  expect_false(vld_function(function() {}, formals = TRUE))
  expect_true(vld_function(function(x = 1) {}, formals = TRUE))
  expect_false(vld_function(function(x = 1) {}, formals = FALSE))
  expect_true(vld_function(function(x = 1, y = 3) {}, formals = TRUE))
  expect_true(vld_function(function(...) {}, formals = TRUE))
  expect_false(vld_function(1, formals = TRUE))
  expect_false(vld_function(1, formals = FALSE))
})

test_that("vld_function with flag formals counts arguments of primitives", {
  expect_true(vld_function(sum, formals = TRUE))
  expect_false(vld_function(sum, formals = FALSE))
  expect_true(vld_function(c, formals = TRUE))
  expect_true(vld_function(length, formals = TRUE))
  expect_invisible(chk_function(sum, formals = TRUE))
  expect_no_warning(expect_false(vld_function(`[`, formals = TRUE)))
  expect_no_warning(expect_true(vld_function(`[`, formals = FALSE)))
  expect_chk_error(
    chk_function(sum, formals = FALSE),
    "^`sum` must not have formal arguments[.]$"
  )
})

test_that("chk_function and vld_function error if formals is not valid", {
  rlang::local_options(lifecycle_verbosity = "warning")

  msg <- "^`formals` must be a flag or NULL[.]$"
  expect_error(chk_function(mean, formals = NA), msg)
  expect_error(chk_function(mean, formals = c(TRUE, FALSE)), msg)
  expect_error(chk_function(mean, formals = "1"), msg)
  expect_error(chk_function(mean, formals = -1), msg)
  expect_error(chk_function(mean, formals = 1.5), msg)
  expect_error(vld_function(mean, formals = NA), msg)
  expect_error(vld_function(1, formals = c(1, 2)), msg)
  expect_no_warning(try(chk_function(mean, formals = NA), silent = TRUE))
})

test_that("vld_function with count formals", {
  rlang::local_options(lifecycle_verbosity = "quiet")

  expect_true(vld_function(function() {}, formals = 0))
  expect_false(vld_function(function() {}, formals = 1))
  expect_true(vld_function(function(x = 1) {}, formals = 1))
  expect_false(vld_function(function(x = 1, y = 3) {}, formals = 1))
  expect_true(vld_function(function(x = 1, y = 3) {}, formals = 2L))
})

test_that("chk_function", {
  expect_identical(chk_function(c), c)
  expect_invisible(chk_function(c))
  expect_chk_error(chk_function(1), "^`1` must be a function[.]$")
  expect_chk_error(
    chk_function(1, x_name = "Function()"),
    "^Function[(][)] must be a function[.]$"
  )
})

test_that("chk_function with flag formals", {
  expect_invisible(chk_function(mean, formals = TRUE))
  expect_invisible(chk_function(function() {}, formals = FALSE))
  expect_chk_error(
    chk_function(function() {}, formals = TRUE, x_name = "`fun`"),
    "^`fun` must have formal arguments[.]$"
  )
  expect_chk_error(
    chk_function(mean, formals = FALSE),
    "^`mean` must not have formal arguments[.]$"
  )
  expect_chk_error(
    chk_function(1, formals = TRUE),
    "^`1` must be a function[.]$"
  )
})

test_that("chk_function with count formals", {
  rlang::local_options(lifecycle_verbosity = "quiet")

  expect_invisible(chk_function(mean, formals = 2))
  expect_chk_error(
    chk_function(mean, formals = 3),
    "^`mean` must have 3 formal arguments [(]not 2[)][.]$"
  )
})

test_that("count formals is soft-deprecated in chk_function and vld_function", {
  lifecycle::expect_deprecated(
    chk_function(mean, formals = 2),
    "must be a flag"
  )
  lifecycle::expect_deprecated(
    vld_function(mean, formals = 2),
    "must be a flag"
  )
})

test_that("flag and NULL formals are not deprecated", {
  rlang::local_options(lifecycle_verbosity = "warning")

  expect_no_warning(chk_function(mean))
  expect_no_warning(chk_function(mean, formals = TRUE))
  expect_no_warning(vld_function(mean, formals = FALSE))
})

test_that("vld_scalar", {
  expect_true(vld_scalar(1))
  expect_true(vld_scalar(NA))
  expect_false(vld_scalar(integer(0)))
  expect_false(vld_scalar(1:2))
  expect_false(vld_scalar(list()))
  expect_true(vld_scalar(list(x = 1)))
  expect_true(vld_scalar(matrix(1)))
  expect_false(vld_scalar(matrix(1:2)))
  expect_true(vld_scalar(data.frame(x = 1:10)))
  expect_false(vld_scalar(data.frame(x = 1, y = 2)))
})

test_that("chk_scalar", {
  expect_identical(chk_scalar(1), 1)
  expect_invisible(chk_scalar(1))
  expect_chk_error(
    chk_scalar(1:2),
    "^`1:2` must be a scalar [(]length 1[)][.]$"
  )
})
