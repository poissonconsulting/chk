test_that("check_key works", {
  expect_identical(check_key(data.frame()), data.frame())
  expect_invisible(check_key(data.frame()))
  expect_invisible(check_key(data.frame(x = 1)))
  expect_invisible(check_key(data.frame(x = 1), "x"))
  expect_invisible(check_key(data.frame(x = c(1, 1), y = 1:2), c("y", "x")))
  expect_invisible(check_key(
    data.frame(x = c(1, 1), y = c(NA, 1)),
    c("y", "x")
  ))
  expect_invisible(check_key(
    data.frame(x = c(1, 1), y = NA),
    c("y", "x"),
    na_distinct = TRUE
  ))
})

test_that("check_key fails", {
  x <- data.frame(x = c(1, 2), y = c(1, 1), z = NA)
  expect_chk_error(
    check_key(x, c("y", "y")),
    "`key` must be unique[.]$"
  )
  expect_chk_error(
    check_key(x, "y"),
    "^Column 'y' in `x` must be a unique key[.]$"
  )
  expect_chk_error(
    check_key(x, c("y", "z")),
    "^Columns 'y' and 'z' in `x` must be a unique key[.]$"
  )
})

test_that("check_key compares values of several columns exactly", {
  x <- data.frame(a = c("x", "x"), b = c(NA, "NA"))
  expect_invisible(check_key(x, c("a", "b")))
  y <- data.frame(a = c(1, 1), b = c(0.3, 0.1 + 0.2))
  expect_invisible(check_key(y, c("a", "b")))
})

test_that("check_key na_distinct does not depend on the order of key", {
  x <- data.frame(a = c(1, 1), b = c(NA, NA))
  expect_invisible(check_key(x, c("a", "b"), na_distinct = TRUE))
  expect_invisible(check_key(x, c("b", "a"), na_distinct = TRUE))
  expect_invisible(check_key(x[1, ], c("a", "b"), na_distinct = TRUE))
  expect_chk_error(check_key(x, c("a", "b")), "must be a unique key")
})

test_that("check_key error includes all rows with a duplicated key", {
  x <- data.frame(id = c(1, 2, 1, 3, 1), value = letters[1:5])
  err <- rlang::catch_cnd(check_key(x, "id"))
  expect_s3_class(err, "chk_error")
  expect_identical(err$duplicates, x[c(1, 3, 5), ])

  err <- rlang::catch_cnd(check_data(x, key = "id"))
  expect_identical(err$duplicates, x[c(1, 3, 5), ])
})

test_that("check_key error duplicates uses all the key columns", {
  x <- data.frame(a = c(1, 1, 1, 2), b = c("u", "v", "v", "v"), value = 1:4)
  err <- rlang::catch_cnd(check_key(x, c("a", "b")))
  expect_identical(err$duplicates, x[2:3, ])
})

test_that("check_key error duplicates respects na_distinct", {
  x <- data.frame(a = c(1, 1, 2, 2), b = c(NA, NA, 3, 3))
  err <- rlang::catch_cnd(check_key(x, c("a", "b")))
  expect_identical(err$duplicates, x)
  err <- rlang::catch_cnd(check_key(x, c("a", "b"), na_distinct = TRUE))
  expect_identical(err$duplicates, x[3:4, ])
})

test_that("check_key error includes percent signs in names", {
  x <- data.frame(1:2, c(1, 1))
  names(x) <- c("id", "cover%s")
  expect_chk_error(check_key(x, "cover%s"), "^Column 'cover%s' in `x` must be")
  expect_chk_error(check_key(x, "cover%s", x_name = "`%n`"), "in `%n` must be")
})

test_that("check_key names x in the error if it is not a data frame", {
  foo <- 1
  expect_chk_error(check_key(foo, "a"), "^`foo` must be a data.frame[.]$")
  expect_chk_error(
    check_key(foo, "a", x_name = "`bar`"),
    "^`bar` must be a data.frame[.]$"
  )
})
