#' List the muscles in a body diagram
#'
#' Look up the names to use in your own data before plotting it with
#' [plot_bdgram()].
#'
#' @inheritParams bdgramr
#'
#' @return A data frame with one row per shape and the columns `Id`, `View`,
#'   `Part`, `Group`, `Muscle` and `Side`.
#'
#' @export
#' @examples
#' bdgram_muscles("basic_male", view = "Anterior")
#'
#' unique(bdgram_muscles("original_male")$Muscle)
bdgram_muscles <- function(model = "futuristic_male", view = NULL, side = NULL) {
  shapes <- bdgramr(model, view = view, side = side)
  out <- unique(shapes[c("Id", "View", "Part", "Group", "Muscle", "Side")])
  rownames(out) <- NULL
  out
}
