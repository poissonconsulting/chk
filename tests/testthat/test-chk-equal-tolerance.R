test_that("tolerance is used for date times", {
  x <- as.POSIXct("2020-01-01", tz = "UTC")
  expect_true(vld_equal(x, x + 10, tolerance = 100))
  expect_false(vld_equal(x, x + 10, tolerance = 1))
  expect_true(vld_equivalent(x, x + 10, tolerance = 100))
  expect_false(vld_equivalent(x, x + 10, tolerance = 1))
  expect_true(vld_all_equal(c(x, x + 10), tolerance = 100))
  expect_true(vld_all_equivalent(c(x, x + 10), tolerance = 100))
  expect_identical(chk_equal(x, x + 10, tolerance = 100), x)
  expect_chk_error(chk_equal(x, x + 10, tolerance = 1))
  data <- data.frame(x = x)
  expect_true(vld_equal(data, data.frame(x = x + 10), tolerance = 100))
})

test_that("date times are equal within 0.001 seconds by default", {
  x <- as.POSIXct("2020-01-01", tz = "UTC")
  expect_true(vld_equal(x, x + 0.0005))
  expect_false(vld_equal(x, x + 0.01))
  expect_true(vld_equivalent(x, x + 0.0005))
})

test_that("tolerance is used for numbers", {
  expect_true(vld_equal(1, 1.1, tolerance = 0.2))
  expect_false(vld_equal(1, 1.1, tolerance = 0.01))
  expect_true(vld_equal(list(1), list(1.1), tolerance = 0.2))
  expect_true(vld_equivalent(c(a = 1), c(b = 1.1), tolerance = 0.2))
})
