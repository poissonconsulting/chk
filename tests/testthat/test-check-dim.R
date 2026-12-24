test_that("check_dim length", {
  expect_identical(check_dim(1), 1)
  expect_invisible(check_dim(1))
  expect_chk_error(
    check_dim(1:2, dim = identity),
    "`dim[(]x[)]` must be a whole number [(]non-missing integer scalar or double equivalent[)][.]"
  )
  expect_identical(check_dim(integer(0)), integer(0))
  expect_chk_error(
    check_dim(integer(0), values = TRUE),
    "^`length[(]integer[(]0[)][)]` must be greater than 0, not 0[.]$"
  )
  expect_chk_error(
    check_dim(1, values = FALSE),
    "^`length[(]1[)]` must be equal to 0L[.]"
  )
  expect_identical(check_dim(2, values = 1), check_dim(2, values = 1))
  expect_chk_error(
    check_dim(1, values = 2),
    "^`length[(]1[)]` must be equal to 2[.]"
  )
  expect_chk_error(
    check_dim(1, values = 2:3),
    "^`length[(]1[)]` must be between 2 and 3, not 1[.]"
  )
  expect_chk_error(
    check_dim(1, values = 3:2),
    "^`length[(]1[)]` must be between 2 and 3, not 1[.]"
  )
  expect_identical(check_dim(1:2, values = 2:3), check_dim(1:2, values = 2:3))
  expect_chk_error(
    check_dim(2, values = c(2, 2)),
    "`length[(]2[)]` must be equal to 2[.]"
  )
  expect_chk_error(
    check_dim(2, values = c(2, 2, 2)),
    "`length[(]2[)]` must match 2, not 1[.]"
  )
  expect_chk_error(
    check_dim(2, values = c(3, 2, 2)),
    "`length[(]2[)]` must match 2 or 3, not 1[.]"
  )

  expect_chk_error(
    check_dim(1, values = 1.1),
    "^At least one of the following conditions must be met:\n[*] `values` must be a flag [(]TRUE or FALSE[)].\n[*] `values` must be a whole numeric vector \\(integer vector or double equivalent\\)\\.$"
  )
})

test_that("check_dim nrow", {
  expect_identical(
    check_dim(data.frame(x = 1), dim = nrow),
    check_dim(data.frame(x = 1), dim = nrow)
  )
  expect_invisible(check_dim(data.frame(x = 1), dim = nrow))
  expect_chk_error(
    check_dim(data.frame(x = integer(0)), values = TRUE, dim = nrow),
    "`nrow[(]data.frame[(]x = integer[(]0[)][)][)]` must be greater than 0, not 0[.]"
  )
  expect_chk_error(
    check_dim(
      data.frame(x = integer(0)),
      dim = nrow,
      dim_name = "ncol",
      values = TRUE
    ),
    "`ncol[(]data.frame[(]x = integer[(]0[)][)][)]` must be greater than 0, not 0[.]"
  )
  expect_chk_error(
    check_dim(
      data.frame(x = integer(0)),
      dim = nrow,
      x_name = "y",
      dim_name = "ncol",
      values = TRUE
    ),
    "`ncol[(]y[)]` must be greater than 0, not 0[.]"
  )
})

test_that("check_dim and check_length return x", {
  x <- c(10, 20, 30)
  expect_identical(check_length(x, 3), x)
  expect_identical(check_length(x, TRUE), x)
  expect_identical(check_length(x, c(1, 5)), x)
  expect_identical(check_length(x, c(3, 3)), x)
  expect_identical(check_length(x, c(1, 3, 5)), x)
  expect_identical(check_length(numeric(0), FALSE), numeric(0))
  data <- data.frame(a = 1:2)
  expect_identical(check_dim(data, dim = nrow, values = 2), data)
  expect_invisible(check_dim(data, dim = nrow, values = 2))
})
