#' Construct Tidyverse Style Message
#'
#' If `tidy = TRUE` constructs a tidyverse style message by
#'
#' \itemize{
#'   \item Capitalizing the first character if possible.
#'   \item Adding a trailing . if missing.
#' }
#'
#' Also if `n != NULL` replaces the recognized `sprintf`-like types.
#'
#' @section `sprintf`-like types:
#'
#' The following recognized `sprintf`-like types can be used in a message:
#'
#' \describe{
#'   \item{`n`}{The value of n.}
#'   \item{`s`}{'' if n == 1 otherwise 's'}
#'   \item{`es`}{'' if n == 1 otherwise 'es'}
#'   \item{`r`}{'is' if n == 1 otherwise 'are'}
#'   \item{`ies`}{'y' if n == 1 otherwise 'ies'}
#'   \item{`y`}{'y' if n == 1 otherwise 'ie'. Soft-deprecated for `ies`. `r lifecycle::badge("deprecated")`}
#'   \item{`%`}{A literal '%'.}
#' }
#'
#' A single `n` applies to every type in the message.
#'
#' The types are replaced in a single left to right pass and a replacement
#' is never rescanned, so
#'
#' \itemize{
#'   \item `%%` gives a literal '%' that cannot start another type:
#'   `%%s` gives '%s'.
#'   \item A '%' that does not start a recognized type is left as is.
#' }
#'
#' @param ... Multiple objects that are converted to a string using
#' `paste0(..., collapse = '')`.
#' @param n The number to use as n when converting the `sprintf`-like types
#' described in [message_chk()], or `NULL` to leave them as is.
#' @param tidy A flag specifying whether capitalize the first character and add a missing period.
#'
#' @return A string of the message.
#' @export
#'
#' @examples
#' # the types are only replaced if n is supplied
#' message_chk("there %r %n", " problem director%ies")
#' message_chk("there %r %n", " problem director%ies", n = 1)
#' message_chk("There %r %n", " problem director%ies.", n = 3)
#' message_chk("there %r %n problem value%s", n = 1)
#' message_chk("there %r %n problem value%s", n = 3)
#' message_chk("there %r %n problem class%es", n = 1)
#' message_chk("there %r %n problem class%es", n = 3)
#' # %% gives a literal % which does not start another type
#' message_chk("%n%% of value%s", n = 2)
#' message_chk("use %%s to pluralize %n value%s", n = 2)
#' # a % that does not start a recognized type is left as is
#' message_chk("%n value%s must be > 50%", n = 2)
#' # tidy = FALSE leaves the capitalization and punctuation as is
#' message_chk("there %r %n problem value%s", n = 2, tidy = FALSE)
message_chk <- function(..., n = NULL, tidy = TRUE) {
  string <- p0(..., collapse = "")
  if (!is.null(n)) {
    chk_number(n)
    string <- replace_types_chk(string, n)
  }
  if (vld_true(tidy)) {
    if (!grepl("([.]|[?]|[!])$", string)) {
      string <- p0(string, ".")
    }
    string <- p0(
      toupper(substr(string, 1, 1)),
      substr(string, 2, nchar(string))
    )
  }
  string
}

# a single left to right pass, so that a replacement is never rescanned
# this is what makes %% an escape and stops %es being consumed by %s
replace_types_chk <- function(string, n) {
  types <- c(
    "%%" = "%",
    "%r" = if (n == 1) "is" else "are",
    "%es" = if (n == 1) "" else "es",
    "%s" = if (n == 1) "" else "s",
    "%ies" = if (n == 1) "y" else "ies",
    "%y" = if (n == 1) "y" else "ie",
    "%n" = as.character(n)
  )
  matches <- gregexpr("%%|%es|%r|%s|%y|%ies|%n", string)
  found <- regmatches(string, matches)[[1]]
  if (!length(found)) {
    return(string)
  }
  if ("%y" %in% found) {
    user_env <- caller_user_env()
    deprecate_soft(
      "0.12.0",
      what = I("The `%y` type in `message_chk()`"),
      with = I("`%ies`"),
      id = "chk_message_chk_y",
      user_env = user_env
    )
  }
  regmatches(string, matches) <- list(unname(types[found]))
  string
}

# Find the first caller frame outside the chk namespace so deprecate_soft()
# distinguishes direct user calls (including via err/wrn/msg/abort_chk) from
# indirect calls inside another package.
caller_user_env <- function() {
  ns <- topenv(environment())
  i <- 1L
  repeat {
    env <- caller_env(i)
    if (
      !identical(topenv(env), ns) ||
        identical(env, globalenv()) ||
        identical(env, emptyenv())
    ) {
      return(env)
    }
    i <- i + 1L
  }
}

#' Stop, Warning and Message Messages
#'
#' The functions call [message_chk()] to process
#' the message and then
#' [rlang::abort()], [rlang::warn()] and
#'  [rlang::inform()], respectively.
#'
#'  The user can set the subclass.
#' @param .subclass A string of the class of the error message.
#' @inheritParams base::stop
#' @inheritParams rlang::abort
#' @inheritParams message_chk
#' @return `err()` throws an error. `wrn()` signals a warning and `msg()`
#' signals a message; both return `NULL` invisibly.
#' @name err
NULL

#' @describeIn err Error
#'
#' @export
#'
#' @examples
#'
#' # err
#' try(err("there %r %n problem value%s", n = 2))
err <- function(
  ...,
  n = NULL,
  tidy = TRUE,
  .subclass = NULL,
  class = NULL,
  call = rlang::caller_call(3)
) {
  if (!is.null(.subclass)) {
    deprecate_soft("0.8.1", "err(.subclass)", "err(class)")
    class <- .subclass
  }
  args <- list2(...)
  named <- (names2(args) != "")
  msg <- exec(p0, !!!args[!named], collapse = "")
  msg <- message_chk(msg, n = n, tidy = tidy)

  if (!is.null(args$y)) {
    msg <- paste0(
      msg,
      "\nUse `rlang::last_error()$y` to show the object compared to."
    )
  }

  rlang::abort(
    msg,
    class = class,
    !!!args[named],
    call = call
  )
}

#' @describeIn err Warning
#'
#' @export
#'
#' @examples
#'
#' # wrn
#' wrn("there %r %n problem value%s", n = 2)
wrn <- function(..., n = NULL, tidy = TRUE, .subclass = NULL, class = NULL) {
  if (!is.null(.subclass)) {
    deprecate_soft("0.8.1", "wrn(.subclass)", "wrn(class)")
    class <- .subclass
  }
  warn(message_chk(..., n = n, tidy = tidy), class = class)
}

#' @describeIn err Message
#'
#' @export
#'
#' @examples
#'
#' # msg
#' msg("there %r %n problem value%s", n = 2)
msg <- function(..., n = NULL, tidy = TRUE, .subclass = NULL, class = NULL) {
  if (!is.null(.subclass)) {
    deprecate_soft("0.8.1", "msg(.subclass)", "msg(class)")
    class <- .subclass
  }
  inform(message_chk(..., n = n, tidy = tidy), class = class)
}
