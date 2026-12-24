#' Check Type
#'
#' @description
#' Checks inherits from S3 class using
#'
#' `inherits(x, class) && !isS4(x) && !inherits(x, "R6")`
#'
#' @section Class systems:
#' The class checkers assign each object to a single class system as follows.
#'
#' \describe{
#'   \item{S4}{Objects for which [isS4()] is `TRUE`.
#'   This includes R5 (reference class) objects.}
#'   \item{R6}{Objects which inherit from the class `'R6'`.}
#'   \item{S7}{Objects which inherit from the class `'S7_object'`.}
#'   \item{S3}{All other objects.
#'   This includes [base objects](https://adv-r.hadley.nz/base-types.html),
#'   such as a numeric vector, which have no class attribute.}
#' }
#'
#' Each class checker accepts objects from the following class systems.
#'
#' \describe{
#'   \item{[chk_s3_class()]}{S3 and S7 (and therefore base objects).}
#'   \item{[chk_s3_class_strict()]}{S3 objects with a class attribute
#'   (not base objects).}
#'   \item{[chk_s4_class()]}{S4 (and therefore R5).}
#'   \item{[chk_r6_class()]}{R6.}
#'   \item{[chk_s7_class()]}{S7.}
#'   \item{[chk_is()] and [chk_class()]}{All.}
#' }
#'
#' @inheritParams params
#' @inherit params return
#'
#' @family id_checkers
#'
#' @seealso [inherits()]
#' @seealso [typeof()]
#' @seealso For more details about the use of this function,
#' please read the article
#' `vignette("chk-families")`.
#'
#' @examples
#' # chk_s3_class
#' chk_s3_class(1, "numeric")
#' chk_s3_class(factor(1), "factor")
#' try(chk_s3_class(getClass("MethodDefinition"), "classRepresentation"))
#' @export
chk_s3_class <- function(x, class, x_name = NULL) {
  if (vld_s3_class(x, class)) {
    return(invisible(x))
  }
  if (is.null(x_name)) {
    x_name <- deparse_backtick_chk(substitute(x))
  }
  class <- class_names(class)
  .class <- cc(class, conj = " or ", chk = FALSE)
  abort_chk(
    x_name,
    " must inherit from S3 class",
    if (length(class) == 1) " " else "es ",
    .class,
    ", not ",
    object_type(x),
    " class",
    if (length(class(x)) == 1) " " else "es ",
    cc(class(x), conj = " and "),
    ".",
    x = x,
    .class = .class
  )
}

#' @describeIn chk_s3_class Validate Inherits from S3 Class
#'
#' @examples
#' # vld_s3_class
#' vld_s3_class(numeric(0), "numeric")
#' vld_s3_class(getClass("MethodDefinition"), "classRepresentation")
#' @export
vld_s3_class <- function(x, class) {
  inherits(x, class) && # base objects and S7 classes count as S3
    !isS4(x) && # R5 classes count as S4
    !inherits(x, "R6")
}
