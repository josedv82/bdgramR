#' Colour a body diagram by your own data
#'
#' Matches a data frame of measurements, such as soreness scores, to the shapes
#' of a body diagram and plots it.
#'
#' @param metrics A data frame with one row per muscle (or per whatever `by`
#'   identifies).
#' @param fill The column of `metrics` to colour by, unquoted.
#' @param by The columns that identify the shapes: one or more of `"Muscle"`,
#'   `"Group"`, `"Side"`, `"View"`, `"Part"` and `"Id"`. For example,
#'   `c("Muscle", "Side")` if you have a value for each side. If a column has
#'   another name in `metrics`, use `c(Muscle = "my_column")`.
#' @param model The name of a diagram, as listed by [model_types()]. Use
#'   [bdgram_muscles()] to see the names of its muscles.
#' @param view,side Optional. Draw only these views (such as `"Anterior"`) or
#'   sides (such as `"Left"`).
#' @param color The outline colour of the shapes.
#' @param na_fill The fill of the shapes that have no value.
#'
#' @return A ggplot object. Add scales, titles or themes to it as usual.
#'
#' @details
#' Rows of `metrics` that match nothing in the diagram give a warning, so that
#' a misspelled muscle is not lost silently.
#'
#' @export
#' @examples
#' soreness <- data.frame(
#'   Muscle = c("Biceps_Femoris", "Rectus_Femoris", "Gluteus_Maximus"),
#'   score = c(7, 3, 5)
#' )
#' plot_bdgram(soreness, fill = score, model = "original_male")
#'
#' # A value for each side, with your own colours
#' by_side <- data.frame(
#'   Muscle = "Biceps_Femoris", Side = c("Left", "Right"), score = c(8, 2)
#' )
#' plot_bdgram(by_side, fill = score, by = c("Muscle", "Side"),
#'             model = "original_male", view = "Posterior") +
#'   ggplot2::scale_fill_gradient(low = "khaki", high = "firebrick")
plot_bdgram <- function(metrics, fill, by = "Muscle", model = "futuristic_male",
                        view = NULL, side = NULL, color = "grey30",
                        na_fill = "grey90") {
  if (!is.data.frame(metrics)) {
    stop("`metrics` must be a data frame.", call. = FALSE)
  }
  if (missing(fill)) {
    stop("`fill` must be a column of `metrics`.", call. = FALSE)
  }
  fill <- rlang::enquo(fill)

  shape_cols <- if (is.null(names(by))) by else ifelse(names(by) == "", by, names(by))
  check_values(shape_cols, c("Muscle", "Group", "Side", "View", "Part", "Id"), "by")
  absent <- setdiff(by, names(metrics))
  if (length(absent)) {
    stop("`metrics` has no column ", paste0("`", absent, "`", collapse = ", "),
         ".", call. = FALSE)
  }

  key <- function(df, cols) {
    do.call(paste, c(lapply(unname(cols), function(col) as.character(df[[col]])),
                     sep = " / "))
  }
  metric_key <- key(metrics, by)
  repeated <- unique(metric_key[duplicated(metric_key)])
  if (length(repeated)) {
    stop("`metrics` must have one row per ", paste(shape_cols, collapse = " and "),
         ". Repeated: ", paste(repeated, collapse = ", "), ".", call. = FALSE)
  }

  # Match against the whole diagram, so that `view` and `side` don't cause
  # warnings about the shapes they leave out.
  unmatched <- setdiff(metric_key, key(bdgramr(model), shape_cols))
  if (length(unmatched)) {
    text <- paste0("Not in the \"", model, "\" diagram: ",
                   paste(unmatched, collapse = ", "),
                   ". See bdgram_muscles(\"", model, "\") for the names to use.")
    if (length(unmatched) == length(metric_key)) stop(text, call. = FALSE)
    warning(text, call. = FALSE)
  }

  values <- rlang::eval_tidy(fill, metrics)
  if (!length(values) %in% c(1, nrow(metrics))) {
    stop("`fill` must be a column of `metrics`.", call. = FALSE)
  }
  values <- rep_len(values, nrow(metrics))

  shapes <- bdgramr(model, view = view, side = side)
  shapes$.value <- values[match(key(shapes, shape_cols), metric_key)]
  empty <- is.na(shapes$.value)

  # Shapes without a value are a layer of their own, so that `na_fill` stays
  # when the user adds a fill scale.
  plot <- ggplot2::ggplot(shapes, ggplot2::aes(x = x, y = y, group = Id))
  if (any(empty)) {
    plot <- plot +
      geom_bdgramr(data = shapes[empty, ], fill = na_fill, colour = color)
  }
  if (!all(empty)) {
    plot <- plot +
      geom_bdgramr(ggplot2::aes(fill = .value), data = shapes[!empty, ],
                   colour = color)
  }
  plot + ggplot2::labs(fill = rlang::as_label(fill))
}
