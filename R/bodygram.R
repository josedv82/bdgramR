#' Get the coordinates of a body diagram
#'
#' @param model The name of a diagram, as listed by [model_types()].
#' @param data Optional. A data frame with the same columns as [bdgram_data],
#'   to use instead of it.
#' @param view,side Optional. Keep only these views (such as `"Anterior"`) or
#'   sides (such as `"Left"`).
#'
#' @return A data frame with one row per point and the columns of
#'   [bdgram_data], except `Model`.
#'
#' @seealso [plot_bdgram()] to colour a diagram by your own data.
#' @export
#' @examples
#' head(bdgramr("original_male"))
#'
#' front <- bdgramr("original_male", view = "Anterior")
bdgramr <- function(model = "futuristic_male", data = NULL, view = NULL,
                    side = NULL) {
  args <- resolve_args(model, data, default = "futuristic_male")
  data <- args$data
  model <- args$model
  if (length(model) != 1) {
    stop("`model` must be a single name.", call. = FALSE)
  }
  model <- check_values(model, data$Model, "model")

  out <- data[data$Model == model, setdiff(names(data), "Model"), drop = FALSE]
  if (!is.null(view)) {
    view <- check_values(view, out$View, "view")
  }
  if (!is.null(side)) {
    side <- check_values(side, out$Side, "side")
  }
  if (!is.null(view)) out <- out[out$View %in% view, , drop = FALSE]
  if (!is.null(side)) out <- out[out$Side %in% side, , drop = FALSE]

  rownames(out) <- NULL
  droplevels(out)
}
