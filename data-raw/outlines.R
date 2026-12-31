# Helpers for the outlines of the shapes. Used by data-raw/bdgram_data.R.

by_shape <- function(d, f, ...) {
  key <- paste(d$Model, d$Id)
  parts <- lapply(split(d, factor(key, unique(key))), f, ...)
  out <- do.call(rbind, parts)
  rownames(out) <- NULL
  out
}

with_outline <- function(s, x, y) {
  s <- s[rep(1, length(x)), ]
  s$x <- x
  s$y <- y
  s
}

# Douglas-Peucker: indices of the points needed to stay within `tolerance`
needed <- function(x, y, tolerance) {
  keep <- c(1, length(x))
  stack <- list(keep)
  while (length(stack)) {
    ends <- stack[[length(stack)]]
    stack[[length(stack)]] <- NULL
    if (ends[2] - ends[1] < 2) next
    i <- (ends[1] + 1):(ends[2] - 1)
    dx <- x[ends[2]] - x[ends[1]]
    dy <- y[ends[2]] - y[ends[1]]
    len <- sqrt(dx^2 + dy^2)
    dist <- if (len == 0) sqrt((x[i] - x[ends[1]])^2 + (y[i] - y[ends[1]])^2) else
      abs(dy * (x[i] - x[ends[1]]) - dx * (y[i] - y[ends[1]])) / len
    if (max(dist) > tolerance) {
      far <- i[which.max(dist)]
      keep <- c(keep, far)
      stack <- c(stack, list(c(ends[1], far), c(far, ends[2])))
    }
  }
  sort(unique(keep))
}

simplify_shape <- function(s, tolerance) {
  # Start at the point furthest from the centre, which is a real corner
  n <- nrow(s)
  first <- which.max((s$x - mean(s$x))^2 + (s$y - mean(s$y))^2)
  o <- (seq_len(n) + first - 2) %% n + 1
  x <- c(s$x[o], s$x[first])
  y <- c(s$y[o], s$y[first])
  i <- needed(x, y, tolerance)
  i <- i[-length(i)]
  with_outline(s, x[i], y[i])
}

# The originals were traced from pixels, which left steps of height `pixel`
# along their edges. The middle of each step is on the real edge, so go through
# those, then round what is left. Taubin's method alternates shrinking and
# growing, so that thin shapes keep their size.
smooth_shape <- function(s, pixel = 1, step = 1.5, times = 12) {
  s <- simplify_shape(s, tolerance = 0.01)
  x2 <- c(s$x[-1], s$x[1])
  y2 <- c(s$y[-1], s$y[1])
  short <- sqrt((x2 - s$x)^2 + (y2 - s$y)^2) <= 6 * pixel
  mid <- lapply(seq_len(nrow(s)), function(i) {
    if (short[i]) cbind((s$x[i] + x2[i]) / 2, (s$y[i] + y2[i]) / 2) else
      cbind(c(s$x[i], x2[i]), c(s$y[i], y2[i]))
  })
  mid <- do.call(rbind, mid)
  s <- simplify_shape(with_outline(s, mid[, 1], mid[, 2]), tolerance = 0.7 * pixel)
  x <- c(s$x, s$x[1])
  y <- c(s$y, s$y[1])
  along <- c(0, cumsum(sqrt(diff(x)^2 + diff(y)^2)))
  use <- !duplicated(along)
  n <- max(12, round(max(along) / step))
  at <- seq(0, max(along), length.out = n + 1)[-(n + 1)]
  x <- stats::approx(along[use], x[use], at)$y
  y <- stats::approx(along[use], y[use], at)$y
  before <- c(2:n, 1)
  after <- c(n, 1:(n - 1))
  for (weight in rep(c(0.5, -0.52), times)) {
    x <- x + weight * ((x[before] + x[after]) / 2 - x)
    y <- y + weight * ((y[before] + y[after]) / 2 - y)
  }
  simplify_shape(with_outline(s, x, y), tolerance = 0.08)
}

# Put the views of each model side by side, with the same space between them in
# every model.
space_views <- function(d, gap = 0.12) {
  for (model in unique(d$Model)) {
    in_model <- d$Model == model
    left <- tapply(d$x[in_model], d$View[in_model], min)
    edge <- 0
    space <- gap * diff(range(d$y[in_model]))
    for (view in names(sort(left))) {
      i <- in_model & d$View == view
      d$x[i] <- d$x[i] - min(d$x[i]) + edge
      edge <- max(d$x[i]) + space
    }
    d$y[in_model] <- d$y[in_model] - min(d$y[in_model])
  }
  d
}
