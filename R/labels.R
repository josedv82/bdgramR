format_number <- function(x) {
  if (!is.numeric(x)) return(as.character(x))
  vapply(x, function(v) format(signif(v, 3), scientific = FALSE), "")
}

value_labels <- function(shapes, format_value) {
  # One label per muscle: some have several shapes, such as the abdominals
  body <- if (is.null(shapes$.facet)) "" else shapes$.facet
  muscle <- paste(body, shapes$View, shapes$Side, shapes$Muscle)
  labels <- lapply(split(shapes, muscle), function(s) {
    parts <- split(s, s$Id, drop = TRUE)
    size <- vapply(parts, function(p) diff(range(p$x)) * diff(range(p$y)), 0)
    p <- parts[[which.max(size)]]
    at <- roomiest_point(p$x, p$y)
    p <- p[1, ]
    p$x <- at[1]
    p$y <- at[2]
    p
  })
  labels <- do.call(rbind, labels)
  labels$.label <- format_value(labels$.value)
  labels <- labels[labels$.label != "", ]
  # The argument for the width of the border was renamed
  border <- if (utils::packageVersion("ggplot2") >= "3.5.2") list(linewidth = 0) else
    list(label.size = 0)
  do.call(ggplot2::geom_label, c(border, list(
    ggplot2::aes(x = x, y = y, label = .label), data = labels, inherit.aes = FALSE,
    size = 2.6, fill = "white", colour = "grey10",
    label.padding = ggplot2::unit(1.2, "pt")
  )))
}

# The point of a grid over a polygon that is furthest from its edges. The
# middle of a curved muscle can be outside of it.
roomiest_point <- function(px, py, n = 20) {
  grid <- expand.grid(
    x = seq(min(px), max(px), length.out = n + 2)[-c(1, n + 2)],
    y = seq(min(py), max(py), length.out = n + 2)[-c(1, n + 2)]
  )
  qx <- c(px[-1], px[1])
  qy <- c(py[-1], py[1])
  room <- mapply(function(x, y) {
    crosses <- (py > y) != (qy > y) & x < (qx - px) * (y - py) / (qy - py) + px
    if (sum(crosses, na.rm = TRUE) %% 2 == 0) return(-1)
    len2 <- (qx - px)^2 + (qy - py)^2
    t <- ifelse(len2 == 0, 0, ((x - px) * (qx - px) + (y - py) * (qy - py)) / len2)
    t <- pmin(1, pmax(0, t))
    min((px + t * (qx - px) - x)^2 + (py + t * (qy - py) - y)^2)
  }, grid$x, grid$y)
  as.numeric(grid[which.max(room), ])
}

# "Front" and "Back" above the bodies, and L and R at the sides of the head
orientation_labels <- function(model, shapes) {
  names <- c(Anterior = "Front", Posterior = "Back", Left = "Left side",
             Right = "Right side")
  # Placed by the whole body, even if only one side of it is drawn
  body <- bdgramr(model)
  height <- diff(range(body$y))
  views <- split(body, body$View, drop = TRUE)
  views <- views[names(views) %in% shapes$View]

  rows <- lapply(names(views), function(v) {
    p <- views[[v]]
    middle <- mean(range(p$x))
    title <- data.frame(x = middle, y = -0.05 * height, .label = names[[v]])
    if (!v %in% c("Anterior", "Posterior")) return(title)
    sides <- if (v == "Anterior") c("R", "L") else c("L", "R")
    marks <- data.frame(x = middle + c(-1, 1) * 0.13 * height, y = 0.08 * height,
                        .label = sides)
    drawn <- substr(unique(as.character(shapes$Side[shapes$View == v])), 1, 1)
    rbind(title, marks[marks$.label %in% drawn, ])
  })
  rows <- do.call(rbind, rows)
  ggplot2::geom_text(ggplot2::aes(x = x, y = y, label = .label), data = rows,
                     size = 3.2, colour = "grey40", inherit.aes = FALSE)
}
