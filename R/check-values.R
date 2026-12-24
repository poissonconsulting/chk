#' Check Values and Class
#'
#' @description
#' Checks values and S3 class of an atomic object.
#'
#' @details
#' To check the class simply pass a vector of the desired class.
#'
#' To check that x does not include missing values pass
#' a single non-missing value (of the correct class).
#'
#' To allow it to include missing values include a missing value.
#'
#' To check that it only includes missing values only pass
#' a missing value (of the correct class).
#'
#' To check the range of the values in x pass two non-missing values
#' (as well as the missing value if required).
#'
#' To check that x only includes specific values
#' pass three or more non-missing values.
#'
#' In the case of a factor if `values` has two or more levels
#' then the levels of `x` must be identical,
#' including their order, to the levels of `values`.
#' A factor with less than two levels only checks that `x` is a factor.
#' Thus `factor(1)` allows any factor without missing values,
#' `factor(c(1, NA))` any factor with or without missing values and
#' `factor(NA)` any factor with all missing values.
#'
#' @inheritParams params
#' @param values An atomic vector specifying the S3 class and possible values.
#' @return An informative error if the test fails or an invisible copy of x.
#'
#' @family check
#'
#' @examples
#' check_values(1, numeric(0))
#' check_values(1, 2)
#' try(check_values(1, 1L))
#' try(check_values(NA_real_, 1))
#' @export
check_values <- function(x, values, x_name = NULL) {
  if (is.null(x_name)) {
    x_name <- deparse_backtick_chk((substitute(x)))
  }
  chk_string(x_name)
  chk_atomic(x, x_name = x_name)
  chk_vector(values)
  chk_atomic(values)

  class <- class(values)[1]
  chk_class(x, class, x_name = x_name)
  if (is.factor(values) && nlevels(values) > 1) {
    x_name_levels <- backtick_chk(p0("levels(", unbacktick_chk(x_name), ")"))
    # using super/subset for more informative errors than chk_identical()
    chk_superset(levels(x), levels(values), x_name = x_name_levels)
    chk_subset(levels(x), levels(values), x_name = x_name_levels)
    chk_orderset(levels(x), levels(values), x_name = x_name_levels)
  }
  if (!length(x) || !length(values)) {
    return(invisible(x))
  }
  if (vld_not_any_na(values)) {
    chk_not_any_na(x, x_name = x_name)
  }
  if (vld_all_na(values)) {
    chk_all_na(x, x_name = x_name)
  }
  y <- x[!is.na(x)]
  values <- values[!is.na(values)]
  if (!length(y) || length(values) < 2) {
    return(invisible(x))
  }
  if (identical(length(values), 2L)) {
    values <- sort(unique(values))
    if (identical(length(values), 1L)) {
      chk_all(y, chk_equal, values, x_name = x_name)
    } else if (
      !is.factor(values) || (nlevels(values) >= 3 && is.ordered(values))
    ) {
      chk_range(y, values, x_name = x_name)
    }
  } else {
    chk_subset(y, sort(unique(values)), x_name = x_name)
  }
  invisible(x)
}
