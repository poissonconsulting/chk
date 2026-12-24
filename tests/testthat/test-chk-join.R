test_that("vld_join", {
  expect_true(vld_join(data.frame(z = 1), data.frame(z = 1:2), by = "z"))
  expect_false(vld_join(data.frame(z = 1), data.frame(z = 2), by = "z"))
  expect_true(vld_join(data.frame(z = 1:2), data.frame(z = 1:2), by = "z"))
})

test_that("vld_join with by = NULL", {
  expect_false(vld_join(data.frame(z = 1), data.frame(z = 1:2), by = NULL))
})

test_that("vld_join with names", {
  expect_true(vld_join(data.frame(z = 1), data.frame(a = 1:2), by = c(z = "a")))
  expect_false(vld_join(data.frame(z = 1), data.frame(a = 2), by = c(z = "a")))
  expect_error(
    vld_join(data.frame(z = 1), data.frame(a = 2), by = c(a = "z")),
    "undefined columns selected"
  )
  expect_true(vld_join(
    data.frame(z = 1, z2 = 2),
    data.frame(z = 1:2, z2 = 2:1),
    by = "z"
  ))
  expect_true(vld_join(
    data.frame(z = 1, z2 = 2),
    data.frame(z = 1:2, z2 = 2:1),
    by = c("z", "z2")
  ))
  expect_true(vld_join(
    data.frame(z = 1, z2 = 2),
    data.frame(z = 1:2, z2 = 1:2),
    by = "z"
  ))
  expect_false(vld_join(
    data.frame(z = 1, z2 = 2),
    data.frame(z = 1:2, z2 = 1:2),
    by = c("z", "z2")
  ))
})

test_that("vld_join with zero length", {
  expect_true(vld_join(
    data.frame(z = numeric(0)),
    data.frame(z = 2),
    by = c("z")
  ))
  expect_true(vld_join(
    data.frame(z = numeric(0)),
    data.frame(z = numeric(0)),
    by = c("z")
  ))
  expect_false(vld_join(
    data.frame(z = 1),
    data.frame(z = numeric(0)),
    by = c("z")
  ))
})

test_that("vld_join with missing values", {
  expect_false(vld_join(
    data.frame(z = NA_integer_),
    data.frame(z = 2),
    by = c("z")
  ))
  expect_false(vld_join(
    data.frame(z = 2),
    data.frame(z = NA_integer_),
    by = c("z")
  ))
  expect_true(vld_join(
    data.frame(z = NA_integer_),
    data.frame(z = NA_integer_),
    by = c("z")
  ))
})

test_that("chk_join", {
  expect_identical(
    chk_join(data.frame(z = 1), data.frame(z = 1), by = "z"),
    chk_join(data.frame(z = 1), data.frame(z = 1), by = "z")
  )
  expect_invisible(chk_join(data.frame(z = 1), data.frame(z = 1), by = "z"))
})

test_that("chk_join", {
  expect_chk_error(
    chk_join(data.frame(z = 1), data.frame(z = 2), by = "z"),
    "^All rows in `data.frame[(]z [=] 1[)]` must match at least one in the y object of class <d"
  )
})

test_that("vld_join with several columns distinguishes NA from 'NA'", {
  x <- data.frame(a = c("u", "u"), b = c(NA, "v"))
  y <- data.frame(a = c("u", "u"), b = c("NA", "v"))
  expect_false(vld_join(x, y, by = c("a", "b")))
  expect_false(vld_join(y, x, by = c("a", "b")))
  expect_true(vld_join(x, x, by = c("a", "b")))
})

test_that("vld_join with partially named by", {
  x <- data.frame(a = 1:2, b = 3:4)
  y <- data.frame(a = 1:2, c = 3:4)
  expect_true(vld_join(x, y, by = c("a", b = "c")))
  expect_false(vld_join(x, y[2:1, "c", drop = FALSE], by = c(a = "c")))
  y$c <- 4:3
  expect_false(vld_join(x, y, by = c("a", b = "c")))
})

test_that("vld_join with different column types", {
  x <- data.frame(a = 1:2, b = factor(c("u", "v")))
  y <- data.frame(b = c("v", "u"), a = c(2, 1))
  expect_true(vld_join(x, y, by = "b"))
  expect_true(vld_join(x, y, by = c("a", "b")))
})

test_that("vld_join errors if by is not in x", {
  expect_error(vld_join(data.frame(b = 1), data.frame(a = 1), by = "a"))
})
