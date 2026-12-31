#' Show the difference between the left and right sides
#'
#' Compares the two sides of each muscle and colours the side with the higher
#' value: red for the left and blue for the right, stronger the larger the
#' difference. The other side is grey, as are both when they are equal or
#' closer than `threshold`. Muscles without a value for both sides are light
#' grey.
#'
#' @inheritParams plot_bdgram
#' @param metrics A data frame with one row per muscle and side.
#' @param value The column of `metrics` with the values to compare, unquoted.
#' @param by The columns with the muscle and the side. Use `c("Group", "Side")`
#'   for whole regions. If the columns have other names in `metrics`, use
#'   `c(Muscle = "my_column", Side = "my_side")`.
#' @param type How to measure the difference:
#'   * `"percent"`: `100 * (higher - lower) / higher`. It suits measures such as
#'     strength or power, and needs values of zero or more.
#'   * `"difference"`: `higher - lower`, in the units of the data. It suits
#'     ratings such as soreness, where 1 against 2 would be 50 percent.
#' @param threshold Differences below this are grey. It has the units of `type`,
#'   and is 0 by default: which difference matters depends on the test.
#' @param view Optional. Draw only these views, such as `"Posterior"`.
#' @param limits Optional. The difference with the strongest colour, a single
#'   number. Set it to compare separate plots.
#'
#' @return A ggplot object.
#'
#' @export
#' @examples
#' strength <- data.frame(
#'   Muscle = rep(c("Biceps_Femoris", "Rectus_Femoris"), each = 2),
#'   Side = c("Left", "Right"),
#'   newtons = c(310, 370, 520, 505)
#' )
#' plot_asymmetry(strength, newtons, threshold = 10, values = TRUE)
plot_asymmetry <- function(metrics, value, by = c("Muscle", "Side"),
                           type = c("percent", "difference"), threshold = 0,
                           model = "realistic_male", facet = NULL, ncol = NULL,
                           view = NULL, limits = NULL, values = FALSE,
                           orientation = TRUE, color = "white",
                           na_fill = "grey92") {
  type <- match.arg(type)
  if (missing(value)) {
    stop("`value` must be a column of `metrics`.", call. = FALSE)
  }
  metrics <- read_metrics(metrics, rlang::enquo(value), by, rlang::enquo(facet),
                          model, "value")
  shape_cols <- setdiff(names(metrics), c(".value", ".facet"))
  if (!"Side" %in% shape_cols || length(shape_cols) < 2) {
    stop("`by` must have \"Side\" and what to compare, such as c(\"Muscle\", \"Side\").",
         call. = FALSE)
  }
  if (!is.numeric(metrics$.value)) {
    stop("`value` must be a column of numbers.", call. = FALSE)
  }
  if (type == "percent" && any(metrics$.value < 0, na.rm = TRUE)) {
    stop("`value` has negative numbers, so use type = \"difference\".", call. = FALSE)
  }

  # The value of the same muscle on the other side
  pair_cols <- c(setdiff(shape_cols, "Side"), if (!is.null(metrics$.facet)) ".facet")
  pair <- shape_key(metrics, pair_cols)
  opposite <- c(Left = "Right", Right = "Left")[metrics$Side]
  other <- metrics$.value[match(paste(pair, opposite), paste(pair, metrics$Side))]
  alone <- unique(shape_key(metrics, shape_cols)[is.na(other) | is.na(metrics$.value)])
  if (length(alone)) {
    warning("No value for both sides, so not compared: ",
            paste(alone, collapse = ", "), ".", call. = FALSE)
  }

  gap <- metrics$.value - other
  if (type == "percent") {
    higher <- pmax(metrics$.value, other)
    gap <- ifelse(higher == 0, 0, 100 * gap / higher)
  }
  # Positive for the left, negative for the right, and 0 on the lower side
  gap <- ifelse(gap <= 0 | gap < threshold, 0, gap)
  metrics$.value <- ifelse(metrics$Side == "Left", gap, -gap)

  most <- if (is.null(limits)) max(abs(metrics$.value), 0, na.rm = TRUE) else max(abs(limits))
  if (most == 0) most <- 1
  unit <- if (type == "percent") "%" else ""
  size <- function(v) {
    paste0(format_number(if (type == "percent") round(abs(v)) else abs(v)), unit)
  }

  draw_body(metrics, model = model, ncol = ncol, view = view, side = NULL,
            values = values, orientation = orientation, color = color,
            na_fill = na_fill,
            scale = function(...) {
              ggplot2::scale_fill_gradient2(
                ..., low = "#257de0", mid = "grey75", high = "#ec4647",
                limits = c(-most, most), oob = function(x, range, ...) {
                  pmin(range[2], pmax(range[1], x))
                },
                labels = function(v) {
                  ifelse(is.na(v), NA, ifelse(v == 0, "Equal", paste(
                    ifelse(v > 0, "Left", "Right"), paste0("+", size(v)))))
                }
              )
            },
            format_value = function(v) ifelse(v == 0, "", size(v))) +
    ggplot2::labs(fill = "Higher side")
}
