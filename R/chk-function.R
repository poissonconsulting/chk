#' Check Function
#'
#' @description
#' Checks if is a function using
#'
#' `is.function(x) && (is.null(formals) || (length(formals(args(x))) > 0) == formals)`
#'
#' @details
#' If `formals = TRUE` the function must have at least one formal argument
#' and if `formals = FALSE` it must have none.
#' The arguments of primitive functions such as `sum()` are counted,
#' except for those such as `[` for which [args()] returns `NULL`.
#'
#' `r lifecycle::badge("deprecated")` Passing a count of the number of formal
#' arguments to `formals` is soft-deprecated.
#'
#' @inheritParams params
#' @inherit params return
#'
#' @family function_checkers
#' @family ellipsis_checkers
#' @family missing_checkers
#'
#' @seealso [is.function()] [formals()]
#' @seealso For more details about the use of this function,
#' please read the article
#' `vignette("chk-families")`.
#'
#' @examples
#' # chk_function
#' chk_function(mean)
#' chk_function(mean, formals = TRUE)
#' chk_function(sum, formals = TRUE)
#' try(chk_function(mean, formals = FALSE))
#' try(chk_function(1))
#' @export
chk_function <- function(x, formals = NULL, x_name = NULL) {
  deprecate_count_formals(formals, "chk_function")
  if (vld_function_impl(x, formals)) {
    return(invisible(x))
  }
  if (is.null(x_name)) {
    x_name <- deparse_backtick_chk(substitute(x))
  }
  if (!is.function(x)) {
    abort_chk(x_name, " must be a function", x = x, formals = formals)
  }
  if (vld_true(formals)) {
    abort_chk(
      x_name,
      " must have formal arguments",
      x = x,
      formals = formals
    )
  }
  if (vld_false(formals)) {
    abort_chk(
      x_name,
      " must not have formal arguments",
      x = x,
      formals = formals
    )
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
#' vld_function(function(x) x, formals = TRUE)
#' vld_function(function() 1, formals = TRUE)
#' vld_function(1)
#' vld_function(list(1))
#' @export
vld_function <- function(x, formals = NULL) {
  deprecate_count_formals(formals, "vld_function")
  vld_function_impl(x, formals)
}

vld_function_impl <- function(x, formals) {
  if (!is.function(x)) {
    return(FALSE)
  }
  if (is.null(formals)) {
    return(TRUE)
  }
  if (vld_flag(formals)) {
    if (is.primitive(x)) {
      # formals() is NULL for a primitive so use args(), which is itself
      # NULL for those without a recorded argument list such as `[`
      x <- args(x)
      if (is.null(x)) {
        return(!formals)
      }
    }
    return((length(formals(x)) > 0L) == formals)
  }
  length(formals(x)) == formals
}

deprecate_count_formals <- function(formals, fun) {
  if (is.null(formals) || vld_flag(formals)) {
    return(invisible())
  }
  if (!vld_count(formals)) {
    err("`formals` must be a flag or NULL.", call = rlang::caller_call(2))
  }
  user_env <- caller_env(2)
  deprecate_soft(
    "0.12.0",
    what = paste0(fun, "(formals = 'must be a flag or NULL')"),
    details = "Passing a count of the number of formal arguments is deprecated.",
    id = "chk_function_formals",
    user_env = user_env
  )
}
