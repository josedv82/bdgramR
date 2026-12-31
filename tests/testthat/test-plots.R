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
  expect_lt(max(layer_data(p)$y), 0)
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
  expect_equal(colours(p, 1), "grey90")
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
