#' List the available body diagrams
#'
#' @param data Optional. A data frame with the same columns as [bdgram_data],
#'   to use instead of it.
#'
#' @return A data frame with one column, `Model`, and one row per diagram.
#'
#' @export
#' @examples
#' model_types()
model_types <- function(data = NULL) {
  data <- resolve_data(data)
  data.frame(Model = unique(data$Model))
}
