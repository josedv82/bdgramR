#' Colour a body diagram by your own data
#'
#' Matches a data frame of measurements, such as soreness scores, to the shapes
#' of a body diagram and plots it.
#'
#' @param metrics A data frame with one row per muscle (or per whatever `by`
#'   identifies). With `facet`, one row per muscle for each body.
#' @param fill The column of `metrics` to colour by, unquoted.
#' @param by The columns that identify the shapes: one or more of `"Muscle"`,
#'   `"Group"`, `"Side"`, `"View"`, `"Part"` and `"Id"`. For example,
#'   `c("Muscle", "Side")` if you have a value for each side. If a column has
#'   another name in `metrics`, use `c(Muscle = "my_column")`.
#' @param model The name of a diagram, as listed by [model_types()]. Use
#'   [bdgram_muscles()] to see the names of its muscles.
#' @param facet Optional. A column of `metrics`, unquoted, to draw one body for
#'   each of its values, such as a day or an athlete. Bodies are in the order of
#'   the factor levels, or else in the order of the data.
#' @param ncol The number of columns of bodies when using `facet`.
#' @param view,side Optional. Draw only these views (such as `"Anterior"`) or
#'   sides (such as `"Left"`).
#' @param limits Optional. The lowest and highest value of the colour scale,
#'   such as `c(0, 10)`. Set it to compare separate plots.
#' @param values Write the value on each muscle?
#' @param orientation Mark the front and back, and the left (L) and right (R)
#'   of the person?
#' @param color The outline colour of the shapes.
#' @param na_fill The fill of the shapes that have no value.
#'
#' @return A ggplot object. Add scales, titles or themes to it as usual. Unless
#'   you add a fill scale, higher numbers are darker.
#'
#' @details
#' Rows of `metrics` that match nothing in the diagram give a warning, so that
#' a misspelled muscle is not lost silently.
#'
#' @seealso [plot_asymmetry()] to compare the left and right sides.
#' @export
#' @examples
#' soreness <- data.frame(
#'   Muscle = c("Biceps_Femoris", "Rectus_Femoris", "Gluteus_Maximus"),
#'   score = c(7, 3, 5)
#' )
#' plot_bdgram(soreness, fill = score, limits = c(0, 10), values = TRUE)
#'
#' # A value for each side, with your own colours
#' by_side <- data.frame(
#'   Muscle = "Biceps_Femoris", Side = c("Left", "Right"), score = c(8, 2)
#' )
#' plot_bdgram(by_side, fill = score, by = c("Muscle", "Side"),
#'             model = "original_male", view = "Posterior") +
#'   ggplot2::scale_fill_gradient(low = "khaki", high = "firebrick")
#'
#' # One body per day
#' days <- data.frame(
#'   Muscle = "Biceps_Femoris", day = c("Monday", "Tuesday"), score = c(8, 4)
#' )
#' plot_bdgram(days, fill = score, facet = day, view = "Posterior")
plot_bdgram <- function(metrics, fill, by = "Muscle", model = "realistic_male",
                        facet = NULL, ncol = NULL, view = NULL, side = NULL,
                        limits = NULL, values = FALSE, orientation = TRUE,
                        color = "white", na_fill = "grey92") {
  if (missing(fill)) {
    stop("`fill` must be a column of `metrics`.", call. = FALSE)
  }
  fill <- rlang::enquo(fill)
  metrics <- read_metrics(metrics, fill, by, rlang::enquo(facet), model, "fill")

  draw_body(metrics, model = model, ncol = ncol, view = view, side = side,
            values = values, orientation = orientation, color = color,
            na_fill = na_fill, scale = function(...) {
              ggplot2::scale_fill_gradientn(..., colours = blues, limits = limits)
            }) +
    ggplot2::labs(fill = rlang::as_label(fill))
}

# Light to dark, starting dark enough to stand out from shapes with no value
blues <- c("#9dc8f7", "#519ced", "#257de0", "#1757ac", "#0e3d7e")

# Check the user's data and reduce it to the columns that identify the shapes,
# plus `.value` and `.facet`.
read_metrics <- function(metrics, value, by, facet, model, arg) {
  if (!is.data.frame(metrics)) {
    stop("`metrics` must be a data frame.", call. = FALSE)
  }
  shape_cols <- if (is.null(names(by))) by else ifelse(names(by) == "", by, names(by))
  check_values(shape_cols, c("Muscle", "Group", "Side", "View", "Part", "Id"), "by")
  absent <- setdiff(by, names(metrics))
  if (length(absent)) {
    stop("`metrics` has no column ", paste0("`", absent, "`", collapse = ", "),
         ".", call. = FALSE)
  }
  column <- function(quo, arg) {
    out <- rlang::eval_tidy(quo, metrics)
    if (!length(out) %in% c(1, nrow(metrics))) {
      stop("`", arg, "` must be a column of `metrics`.", call. = FALSE)
    }
    rep_len(out, nrow(metrics))
  }

  out <- lapply(stats::setNames(by, shape_cols), function(col) as.character(metrics[[col]]))
  out <- data.frame(out, stringsAsFactors = FALSE)
  out$.value <- column(value, arg)
  if (!rlang::quo_is_null(facet)) {
    bodies <- column(facet, "facet")
    if (anyNA(bodies)) stop("`facet` has missing values.", call. = FALSE)
    out$.facet <- if (is.factor(bodies)) droplevels(bodies) else factor(bodies, unique(bodies))
  }

  keys <- shape_key(out, shape_cols)
  id <- if (is.null(out$.facet)) keys else paste(keys, out$.facet, sep = " / ")
  repeated <- unique(id[duplicated(id)])
  if (length(repeated)) {
    stop("`metrics` must have one row per ", paste(shape_cols, collapse = " and "),
         if (!is.null(out$.facet)) " for each body",
         ". Repeated: ", paste(repeated, collapse = ", "), ".",
         if (is.null(out$.facet)) " To draw several bodies, use `facet`.", call. = FALSE)
  }

  # Match against the whole diagram, so that `view` and `side` don't cause
  # warnings about the shapes they leave out.
  unmatched <- setdiff(keys, shape_key(bdgramr(model), shape_cols))
  if (length(unmatched)) {
    text <- paste0("Not in the \"", model, "\" diagram: ",
                   paste(unmatched, collapse = ", "),
                   ". See bdgram_muscles(\"", model, "\") for the names to use.")
    if (all(keys %in% unmatched)) stop(text, call. = FALSE)
    warning(text, call. = FALSE)
  }
  out
}

shape_key <- function(df, cols) {
  do.call(paste, c(lapply(cols, function(col) as.character(df[[col]])), sep = " / "))
}

draw_body <- function(metrics, model, ncol, view, side, values, orientation,
                      color, na_fill, scale, format_value = format_number) {
  shapes <- bdgramr(model, view = view, side = side)
  shape_cols <- setdiff(names(metrics), c(".value", ".facet"))
  keys <- shape_key(shapes, shape_cols)
  bodies <- if (is.null(metrics$.facet)) list(metrics) else split(metrics, metrics$.facet)
  shapes <- do.call(rbind, lapply(bodies, function(m) {
    shapes$.value <- m$.value[match(keys, shape_key(m, shape_cols))]
    if (!is.null(m$.facet)) shapes$.facet <- m$.facet[1]
    shapes
  }))
  rownames(shapes) <- NULL
  empty <- is.na(shapes$.value)

  # ggplot2 looks for its default scale in the environment of the plot. This
  # way, unlike with a scale that is already in the plot, the user can add
  # another without a message.
  env <- rlang::env(rlang::caller_env(), scale_fill_continuous = scale)
  plot <- ggplot2::ggplot(shapes, ggplot2::aes(x = x, y = y, group = Id),
                          environment = env)

  # Shapes without a value are a layer of their own, so that `na_fill` stays
  # when the user adds a fill scale.
  if (any(empty)) {
    plot <- plot +
      geom_bdgramr(data = shapes[empty, ], fill = na_fill, colour = color)
  }
  if (!all(empty)) {
    plot <- plot +
      geom_bdgramr(ggplot2::aes(fill = .value), data = shapes[!empty, ],
                   colour = color)
  }
  if (values && !all(empty)) {
    plot <- plot + value_labels(shapes[!empty, ], format_value)
  }
  if (orientation) {
    plot <- plot + orientation_labels(model, shapes)
  }
  if (!is.null(metrics$.facet)) {
    plot <- plot + ggplot2::facet_wrap(~.facet, ncol = ncol)
  }
  plot + ggplot2::theme(
    plot.title = ggplot2::element_text(face = "bold", margin = ggplot2::margin(b = 4)),
    plot.subtitle = ggplot2::element_text(colour = "grey40", margin = ggplot2::margin(b = 8)),
    strip.text = ggplot2::element_text(face = "bold", margin = ggplot2::margin(4, 0, 6, 0)),
    legend.title = ggplot2::element_text(colour = "grey30", size = 10),
    legend.text = ggplot2::element_text(colour = "grey40", size = 9),
    legend.key.width = ggplot2::unit(0.3, "cm"),
    plot.margin = ggplot2::margin(8, 8, 8, 8)
  )
}
