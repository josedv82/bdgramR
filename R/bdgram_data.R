#' Coordinates for all body diagrams
#'
#' The outline of every shape in every diagram, one row per point. Labels are
#' consistent across diagrams: a muscle always belongs to the same `Group`, and
#' a group to the same `Part`.
#'
#' `Side` is the side of the person drawn, not of the image. In an anterior
#' (front) view the person's right is on the left of the image.
#'
#' @format A data frame with 9 columns:
#' \describe{
#'    \item{Model}{Factor. The body diagram. See [model_types()].}
#'    \item{Id}{Integer. Identifies each shape within a diagram.}
#'    \item{View}{Factor. `Anterior`, `Posterior`, `Left` or `Right`.}
#'    \item{Part}{Factor. `Upper_Body` or `Lower_Body`.}
#'    \item{Group}{Factor. The muscle group or body region.}
#'    \item{Muscle}{Factor. The muscle or joint. Simpler diagrams use regions, such as `Quadriceps`.}
#'    \item{Side}{Factor. `Left`, `Right`, or `None` for shapes that cross the midline.}
#'    \item{x, y}{Integer. Coordinates of the point. `y` increases downwards.}
#' }
#' @examples
#' head(bdgram_data)
"bdgram_data"
