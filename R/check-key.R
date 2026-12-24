#' Check Key
#'
#' @description
#' Checks if columns have unique rows.
#'
#' @details
#' If the test fails the rows with a duplicated key, including the first
#' occurrence of each, are stored in the error as the data frame `duplicates`.
#' To see them after an error use `rlang::last_error()$duplicates`.
#'
#' @inheritParams params
#' @param key A character vector of the columns that represent a unique key.
#' @param na_distinct A flag specifying whether missing values should be considered distinct.
#' @return An informative error if the test fails or an invisible copy of x.
#'
#' @family check
#'
#' @examples
#' x <- data.frame(x = c(1, 2), y = c(1, 1))
#' check_key(x)
#' try(check_key(x, "y"))
#'
#' # the rows with a duplicated key
#' rlang::catch_cnd(check_key(x, "y"))$duplicates
#' @export
check_key <- function(
  x,
  key = character(0),
  na_distinct = FALSE,
  x_name = NULL
) {
  if (is.null(x_name)) {
    x_name <- deparse_backtick_chk((substitute(x)))
  }
  chk_string(x_name)
  chk_data(x, x_name = x_name)
  chk_s3_class(key, "character")
  if (!length(key)) {
    return(invisible(x))
  }

  chk_unique(key)
  chk_not_any_na(key)
  chk_flag(na_distinct)

  check_names(x, key, x_name = x_name)

  # to ensure not tripped up by sf objects.
  x2 <- as.data.frame(x)

  incomparables <- if (na_distinct) NA else FALSE
  # because anyDuplicated() on a data frame compares integer64 as doubles
  int64 <- vapply(x2, inherits, TRUE, what = "integer64")
  x2[int64] <- lapply(x2[int64], as.character)
  if (.anyDuplicated(x2[key], incomparables = incomparables)) {
    abort_chk(
      "Column%s ",
      escape_types(cc(key, conj = " and ")),
      " in ",
      escape_types(x_name),
      " must be a unique key.",
      n = length(key),
      duplicates = as.data.frame(x)[
        .allDuplicated(x2[key], incomparables = incomparables),
        ,
        drop = FALSE
      ]
    )
  }
  invisible(x)
}
