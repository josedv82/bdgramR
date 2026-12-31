#' Draw a body diagram in a ggplot
#'
#' A polygon layer for the coordinates returned by [bdgramr()]. Map `group` to
#' `Id`, or all the shapes are joined into one.
#'
#' The first time it is added to a plot it also puts the body the right way up
#' ([ggplot2::scale_y_reverse()]), keeps its proportions and removes the axes
#' and background ([ggplot2::theme_void()]). It leaves alone any y scale,
#' coordinate system or theme that the plot already has, and you can add your
#' own afterwards.
#'
#' @param mapping Aesthetics, created with [ggplot2::aes()]. The layer
#'   understands `x`, `y`, `group`, `fill`, `colour`, `alpha`, `linewidth` and
#'   `linetype`.
#' @param data A data frame, usually from [bdgramr()]. By default, the data of
#'   the plot.
#' @param position,stat,na.rm,show.legend,inherit.aes See [ggplot2::layer()].
#' @param ... Fixed aesthetics, such as `colour = "white"`, and other arguments
#'   for [ggplot2::layer()].
#'
#' @return An object to add to a ggplot with `+`.
#'
#' @seealso [plot_bdgram()] to colour a diagram by your own data.
#' @export
#' @examples
#' library(ggplot2)
#'
#' ggplot(bdgramr("futuristic_male"), aes(x, y, group = Id)) +
#'   geom_bdgramr(aes(fill = Group), colour = "white")
geom_bdgramr <- function(mapping = NULL, data = NULL, position = "identity",
                         stat = "identity", na.rm = FALSE, show.legend = NA,
                         inherit.aes = TRUE, ...) {
  layer <- ggplot2::layer(
    geom = GeomBdgramr, mapping = mapping, data = data, stat = stat,
    position = position, show.legend = show.legend, inherit.aes = inherit.aes,
    params = list(na.rm = na.rm, ...)
  )
  structure(list(layer = layer), class = "bdgramr_layer")
}

GeomBdgramr <- ggplot2::ggproto(
  "GeomBdgramr", ggplot2::GeomPolygon,
  default_aes = ggplot2::aes(colour = "black", fill = "orange", alpha = NA,
                             linewidth = 0.35, linetype = 1)
)

#' @importFrom ggplot2 ggplot_add
#' @export
ggplot_add.bdgramr_layer <- function(object, plot, ...) {
  if (!plot$scales$has_scale("y")) {
    plot <- plot + ggplot2::scale_y_reverse()
  }
  if (isTRUE(plot$coordinates$default)) {
    plot <- plot + coord_body()
  }
  if (length(plot$theme) == 0) {
    plot <- plot + ggplot2::theme_void()
  }
  plot + object$layer
}

# coord_fixed(), except that it gives way without a message if another coord is
# added, and allows facets with free scales (which then set their own shape).
coord_body <- function() {
  ggplot2::ggproto(NULL, ggplot2::coord_fixed(),
                   default = TRUE,
                   is_free = function(self) TRUE)
}
