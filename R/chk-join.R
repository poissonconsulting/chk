#' Check Join
#'
#' @description
#' Checks if all rows in x match at least one in y.
#'
#' @inheritParams params
#' @param y A data.frame with columns in by.
#' @inherit params return
#'
#' @family misc_checkers
#'
#' @seealso For more details about the use of this function,
#' please read the article
#' `vignette("chk-families")`.
#'
#' @examples
#' # chk_join
#' chk_join(data.frame(z = 1), data.frame(z = 1:2), by = "z")
#' try(chk_join(data.frame(z = 1), data.frame(z = 2), by = "z"))
#' @export
chk_join <- function(x, y, by, x_name = NULL) {
  if (vld_join(x, y, by)) {
    return(invisible(x))
  }
  if (is.null(x_name)) {
    x_name <- deparse_backtick_chk(substitute(x))
  }
  y_name <- as_label(y)
  obj_of <- if (grepl("^<", y_name)) "the y object of class " else NULL
  abort_chk(
    "All rows in ",
    x_name,
    " must match at least one in ",
    obj_of,
    y_name,
    x = x,
    y = y,
    by = by
  )
}

#' @describeIn chk_join Validate Join
#'
#' @examples
#' # vld_join
#' vld_join(data.frame(z = 1), data.frame(z = 1:2), by = "z")
#' vld_join(data.frame(z = 1), data.frame(z = 2), by = "z")
#' vld_join(data.frame(z = 1), data.frame(a = 1:2), by = c(z = "a"))
#' vld_join(data.frame(z = 1), data.frame(a = 2), by = c(z = "a"))
#' @export
vld_join <- function(x, y, by) {
  if (is.null(by)) {
    return(FALSE)
  }
  by_x <- by
  if (!is.null(names(by))) {
    named <- names(by) != ""
    by_x[named] <- names(by)[named]
  }
  x <- join_columns(x, by_x)
  y <- join_columns(y, by)
  if (!length(x)) {
    return(!nrow(x) || nrow(y) > 0L)
  }
  # match each column separately then compare the positions
  # because pasting the values does not distinguish NA from "NA"
  x_match <- Map(match, x, y)
  y_match <- Map(match, y, y)
  all(
    !Reduce(`|`, lapply(x_match, is.na)) &
      do.call("paste", unname(x_match)) %in% do.call("paste", unname(y_match))
  )
}

join_columns <- function(x, by) {
  x <- as.data.frame(x)[unname(by)]
  # because match() compares integer64 as doubles
  int64 <- vapply(x, inherits, TRUE, what = "integer64")
  x[int64] <- lapply(x[int64], as.character)
  x
}
