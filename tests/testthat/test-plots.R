library(ggplot2)

body_plot <- function() ggplot(bdgramr("original_male"), aes(x, y, group = Id))
colours <- function(p, layer = 1) unique(layer_data(p, layer)$fill)

test_that("geom_bdgramr() understands alpha and linewidth", {
  expect_silent(p <- body_plot() + geom_bdgramr(alpha = 0.2, linewidth = 3))
  drawn <- layer_data(p)
  expect_equal(unique(drawn$alpha), 0.2)
  expect_equal(unique(drawn$linewidth), 3)
  polygon <- layer_grob(p)[[1]]
  expect_equal(unique(polygon$gp$fill), alpha("orange", 0.2))
})

test_that("geom_bdgramr() can be added more than once", {
  expect_silent(p <- body_plot() + geom_bdgramr() + geom_bdgramr(fill = "red"))
  expect_length(p$layers, 2)
  expect_length(p$scales$scales, 1)
})

test_that("geom_bdgramr() keeps the scale, coord and theme of the plot", {
  p <- body_plot() + scale_y_continuous() + coord_flip() + theme_bw() + geom_bdgramr()
  expect_length(p$scales$scales, 1)
  expect_s3_class(p$coordinates, "CoordFlip")
  expect_equal(p$theme$panel.background, theme_bw()$panel.background)
})

test_that("the body is upright, in proportion, and gives way to later choices", {
  p <- body_plot() + geom_bdgramr()
  expect_lte(max(layer_data(p)$y), 0)
  expect_lt(min(layer_data(p)$y), 0)
  expect_equal(p$coordinates$ratio, 1)
  expect_silent(p + coord_cartesian())
  # Free scales can't be used with coord_fixed()
  expect_silent(ggplotGrob(p + facet_wrap(~View, scales = "free")))
})

test_that("plot_bdgram() gives each muscle its own value", {
  scores <- data.frame(Muscle = c("Biceps_Femoris", "Soleus"), score = c(1, 9))
  p <- plot_bdgram(scores, score, model = "original_male")
  filled <- p$layers[[2]]$data
  expect_equal(unique(as.character(filled$Muscle)), c("Soleus", "Biceps_Femoris"))
  expect_true(all(filled$.value == ifelse(filled$Muscle == "Soleus", 9, 1)))
  expect_equal(nrow(filled) + nrow(p$layers[[1]]$data), nrow(bdgramr("original_male")))
  expect_equal(colours(p, 1), "grey92")
  expect_equal(p$labels$fill, "score")
  expect_silent(ggplotGrob(p + scale_fill_viridis_c()))
})

test_that("plot_bdgram() keeps the points in order", {
  scores <- data.frame(Muscle = "Soleus", score = 1)
  p <- plot_bdgram(scores, score, model = "original_male")
  d <- bdgramr("original_male")
  expect_equal(p$layers[[2]]$data$x, d$x[d$Muscle == "Soleus"])
})

test_that("plot_bdgram() can match on several, renamed columns", {
  scores <- data.frame(m = "Soleus", s = c("Left", "Right"), score = c(1, 2))
  p <- plot_bdgram(scores, score, by = c(Muscle = "m", Side = "s"), model = "original_male")
  filled <- p$layers[[2]]$data
  expect_true(all(filled$.value == ifelse(filled$Side == "Left", 1, 2)))
})

test_that("plot_bdgram() reports names that don't match", {
  scores <- data.frame(Muscle = c("Soleus", "Solius"), score = 1:2)
  expect_warning(plot_bdgram(scores, score, model = "original_male"), "Solius")
  expect_error(plot_bdgram(scores[2, ], score, model = "original_male"), "Solius")
  # Left out by `view`, not misspelled
  expect_silent(plot_bdgram(scores[1, ], score, model = "original_male", view = "Anterior"))
})

test_that("plot_bdgram() rejects input it can't use", {
  twice <- data.frame(Muscle = "Soleus", score = 1:2)
  expect_error(plot_bdgram(twice, score, model = "original_male"), "Repeated: Soleus")
  expect_error(plot_bdgram(twice, model = "original_male"), "`fill`")
  expect_error(plot_bdgram(twice, score, by = "Side"), "no column `Side`")
  expect_error(plot_bdgram(twice, score, by = "x"), "`by` must be one of")
})

sides <- function(left, right, muscle = "Soleus") {
  data.frame(Muscle = muscle, Side = c("Left", "Right"), v = c(left, right))
}
built_fill <- function(p, layer) layer_data(p, layer)$fill
luminance <- function(colour) colSums(grDevices::col2rgb(colour) * c(0.299, 0.587, 0.114))

test_that("higher values are darker, and another scale can replace the default", {
  p <- plot_bdgram(sides(1, 9), v, by = c("Muscle", "Side"))
  shapes <- p$layers[[2]]$data
  fills <- tapply(built_fill(p, 2), shapes$.value, unique)
  expect_gt(luminance(fills[["1"]]), luminance(fills[["9"]]))
  expect_silent(q <- p + scale_fill_gradient(low = "white", high = "red"))
  expect_true("#FF0000" %in% built_fill(q, 2))
})

test_that("limits are used by the default scale", {
  p <- plot_bdgram(data.frame(Muscle = "Soleus", v = 0), v, limits = c(0, 10))
  expect_equal(unique(built_fill(p, 2)), "#9DC8F7")
})

test_that("text can be the fill", {
  p <- plot_bdgram(data.frame(Muscle = "Soleus", v = "sore"), v, values = TRUE)
  expect_silent(ggplotGrob(p))
})

test_that("facet draws one body for each value, in order", {
  days <- rbind(cbind(sides(1, 2), day = "Mon"), cbind(sides(3, 4), day = "Fri"))
  p <- plot_bdgram(days, v, by = c("Muscle", "Side"), facet = day, values = TRUE)
  expect_equal(levels(p$layers[[2]]$data$.facet), c("Mon", "Fri"))
  expect_equal(nrow(ggplot_build(p)$layout$layout), 2)
  d <- p$layers[[2]]$data
  expect_equal(unique(d$.value[d$.facet == "Fri" & d$Side == "Right"]), 4)
  expect_error(plot_bdgram(days, v, by = c("Muscle", "Side")), "use `facet`")
  expect_error(plot_bdgram(rbind(days, days), v, by = c("Muscle", "Side"), facet = day),
               "for each body")
})

test_that("each muscle has one label, inside the muscle", {
  p <- plot_bdgram(sides(1, 2, "Rectus_Abdominis"), v, by = c("Muscle", "Side"),
                   values = TRUE, orientation = FALSE)
  expect_equal(sort(p$layers[[3]]$data$.label), c("1", "2"))
  # The middle of this C shape is outside of it
  at <- roomiest_point(c(0, 10, 10, 2, 2, 10, 10, 0), c(0, 0, 2, 2, 8, 8, 10, 10))
  expect_true(at[1] < 2 || at[2] < 2 || at[2] > 8)
})

test_that("orientation marks the sides that are drawn", {
  marks <- function(...) {
    p <- plot_bdgram(sides(1, 2), v, by = c("Muscle", "Side"), ...)
    p$layers[[length(p$layers)]]$data
  }
  front <- marks(view = "Anterior")
  expect_equal(front$.label[order(front$x)], c("R", "Front", "L"))
  back <- marks(view = "Posterior")
  expect_equal(back$.label[order(back$x)], c("L", "Back", "R"))
  expect_equal(marks(view = "Posterior", side = "Left")$.label, c("Back", "L"))
})

test_that("plot_asymmetry() colours the higher side", {
  value <- function(p, side) {
    d <- p$layers[[2]]$data
    unique(d$.value[d$Side == side])
  }
  p <- plot_asymmetry(sides(100, 80), v)
  expect_equal(value(p, "Left"), 20)
  expect_equal(value(p, "Right"), 0)
  p <- plot_asymmetry(sides(2, 5), v, type = "difference", values = TRUE)
  expect_equal(value(p, "Right"), -3)
  expect_equal(value(p, "Left"), 0)
  expect_equal(unique(p$layers[[3]]$data$.label), "3")
  expect_equal(value(plot_asymmetry(sides(100, 80), v, threshold = 25), "Left"), 0)
  expect_equal(value(plot_asymmetry(sides(0, 0), v), "Left"), 0)
  expect_silent(ggplotGrob(p))
})

test_that("plot_asymmetry() compares within each body", {
  days <- rbind(cbind(sides(10, 5), day = "Mon"), cbind(sides(10, 10), day = "Fri"))
  d <- plot_asymmetry(days, v, facet = day)$layers[[2]]$data
  expect_equal(unique(d$.value[d$.facet == "Mon" & d$Side == "Left"]), 50)
  expect_equal(unique(d$.value[d$.facet == "Fri" & d$Side == "Left"]), 0)
})

test_that("plot_asymmetry() reports what it can't compare", {
  expect_warning(plot_asymmetry(rbind(sides(1, 2), sides(1, NA, "Shin")), v), "Shin / Left")
  expect_error(plot_asymmetry(sides(-1, 2), v), "difference")
  expect_error(plot_asymmetry(sides(1, 2), v, by = "Side"), "`by`")
  expect_error(plot_asymmetry(sides("a", "b"), v), "numbers")
})
