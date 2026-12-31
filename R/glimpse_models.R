#' Plot the available body diagrams side by side
#'
#' @param models The names of the diagrams to show. All of them by default.
#' @param data Optional. A data frame with the same columns as [bdgram_data],
#'   to use instead of it.
#' @param color,fill The outline and fill colours of the shapes.
#'
#' @return A ggplot object.
#'
#' @export
#' @examples
#' glimpse_models()
#' glimpse_models(c("basic_female", "basic_male"), fill = "orange")
glimpse_models <- function(models = NULL, data = NULL, color = "dodgerblue",
                           fill = "lightblue") {
  args <- resolve_args(models, data, default = NULL)
  data <- args$data
  if (!is.null(args$model)) {
    models <- check_values(args$model, data$Model, "models")
    data <- data[data$Model %in% models, , drop = FALSE]
  }

  # Diagrams are drawn at different sizes, so scale them all to the same height
  # and centre them.
  middle <- function(v) mean(range(v))
  size <- function(v) diff(range(v))
  model <- as.character(data$Model)
  height <- tapply(data$y, model, size)[model]
  data$x <- as.vector((data$x - tapply(data$x, model, middle)[model]) / height)
  data$y <- as.vector((data$y - tapply(data$y, model, middle)[model]) / height)

  ggplot2::ggplot(data, ggplot2::aes(x = x, y = y, group = Id)) +
    ggplot2::geom_polygon(color = color, fill = fill, linewidth = 0.2) +
    ggplot2::scale_y_reverse() +
    ggplot2::coord_fixed() +
    ggplot2::facet_wrap(~Model) +
    ggplot2::ggtitle("Available Body Diagrams \n") +
    ggplot2::theme_void() +
    ggplot2::theme(
      panel.background = ggplot2::element_rect(fill = "lightgray", color = "transparent"),
      strip.background = ggplot2::element_rect(fill = "black"),
      strip.text = ggplot2::element_text(color = "white", size = 12)
    )
}
