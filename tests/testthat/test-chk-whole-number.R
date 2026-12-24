test_that("vld_whole_number", {
  expect_chk_error(
    chk_whole_number(1.1),
    "^`1.1` must be a whole number [(]non-missing integer scalar or double equivalent[)][.]$"
  )
  expect_chk_error(
    chk_whole_number(1.1, x_name = 1L),
    "^1 must be a whole number [(]non-missing integer scalar or double equivalent[)][.]$"
  )
})

test_that("chk_whole_number", {
  expect_identical(chk_whole_number(1), 1)
  expect_invisible(chk_whole_number(1))
  expect_chk_error(
    chk_whole_number(1.1),
    "^`1.1` must be a whole number [(]non-missing integer scalar or double equivalent[)][.]$"
  )
  expect_chk_error(
    chk_whole_number(1.1, x_name = 1L),
    "^1 must be a whole number [(]non-missing integer scalar or double equivalent[)][.]$"
  )
})

test_that("vld_whole_number rounds to the nearest whole number", {
  expect_true(vld_whole_number(0.29 * 100))
  expect_true(vld_whole_number((0.1 + 0.7) * 10))
  expect_true(vld_whole_number(3 - 1e-10))
  expect_true(vld_whole_number(3 + 1e-10))
  expect_true(vld_count(0.29 * 100))
})

test_that("vld_whole_number does not depend on the size of the number", {
  expect_false(vld_whole_number(1e8 + 0.5))
  expect_false(vld_whole_number(12345678.1))
  expect_false(vld_whole_number(-1e8 - 0.5))
  expect_true(vld_whole_number(1e15))
  expect_true(vld_whole_number(-Inf))
  expect_false(vld_whole_number(NaN))
})

test_that("vld_whole_numeric checks each value", {
  expect_true(vld_whole_numeric(c(0.29 * 100, NA, Inf)))
  expect_true(vld_whole_numeric(NA_real_))
  expect_true(vld_whole_numeric(numeric(0)))
  expect_false(vld_whole_numeric(c(0.5, 1e9 + 0.5)))
  expect_false(vld_whole_numeric(c(1, 1e8 + 0.5)))
})
