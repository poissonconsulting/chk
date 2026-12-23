#' Check Function
#'
#' @description
#' Checks if is a function using
#'
#' `is.function(x)`
#'
#' @inheritParams params
#' @inherit params return
#'
#' @family function_checkers
#' @family ellipsis_checkers
#' @family missing_checkers
#'
#' @seealso [is.function()]
#' @seealso For more details about the use of this function,
#' please read the article
#' `vignette("chk-families")`.
#'
#' @examples
#' # chk_function
#' chk_function(mean)
#' try(chk_function(1))
#' @export
chk_function <- function(x, formals = deprecated(), x_name = NULL) {
  if (is_present(formals)) {
    deprecate_soft("0.12.0", "chk_function(formals)")
  } else {
    formals <- NULL
  }
  if (vld_function_formals(x, formals)) {
    return(invisible(x))
  }
  if (is.null(x_name)) {
    x_name <- deparse_backtick_chk(substitute(x))
  }
  if (!is.function(x)) {
    abort_chk(x_name, " must be a function", x = x, formals = formals)
  }
  abort_chk(
    x_name,
    " must have ",
    formals,
    " formal arguments (not ",
    length(formals(x)),
    ")",
    x = x,
    formals = formals
  )
}

#' @describeIn chk_function Validate Function
#'
#' @examples
#' # vld_function
#' vld_function(mean)
#' vld_function(function(x) x)
#' vld_function(1)
#' vld_function(list(1))
#' @export
vld_function <- function(x, formals = deprecated()) {
  if (is_present(formals)) {
    deprecate_soft("0.12.0", "vld_function(formals)")
  } else {
    formals <- NULL
  }
  vld_function_formals(x, formals)
}

vld_function_formals <- function(x, formals) {
  is.function(x) && (is.null(formals) || length(formals(x)) == formals)
}
