shapes <- unique(bdgram_data[c("Model", "Id", "View", "Part", "Group", "Muscle", "Side")])

test_that("there are no missing values", {
  expect_false(anyNA(bdgram_data))
})

test_that("each shape has a single set of labels", {
  expect_equal(nrow(shapes), nrow(unique(bdgram_data[c("Model", "Id")])))
})

test_that("each muscle is in one group and each group in one part", {
  muscles <- unique(shapes[c("Muscle", "Group")])
  expect_false(anyDuplicated(muscles$Muscle) > 0)
  groups <- unique(shapes[c("Group", "Part")])
  expect_false(anyDuplicated(groups$Group) > 0)
})

test_that("labels have no leftovers from the drawing software", {
  labels <- c(levels(bdgram_data$Muscle), levels(bdgram_data$Group))
  expect_match(labels, "^[A-Z][a-z]+(_[A-Z][a-z]+)*$")
})

test_that("left and right are the sides of the person, not of the image", {
  fb <- bdgram_data[bdgram_data$View %in% c("Anterior", "Posterior"), ]
  view <- paste(fb$Model, fb$View)
  middle <- tapply(fb$x, view, function(x) mean(range(x)))
  id <- paste(view, fb$Id)
  centre <- tapply(fb$x, id, function(x) mean(range(x)))
  one <- fb[!duplicated(id) & fb$Side != "None", ]
  one_view <- paste(one$Model, one$View)
  on_image_left <- centre[paste(one_view, one$Id)] < middle[one_view]
  expected <- ifelse(on_image_left == (one$View == "Anterior"), "Right", "Left")
  expect_equal(as.character(one$Side), as.vector(expected))
})

test_that("front and back views have the same muscles on both sides", {
  fb <- shapes[shapes$View %in% c("Anterior", "Posterior"), ]
  key <- paste(fb$Model, fb$View, fb$Muscle)
  expect_setequal(key[fb$Side == "Left"], key[fb$Side == "Right"])
})

test_that("every model has the same space between its views", {
  for (d in split(bdgram_data, bdgram_data$Model)) {
    ends <- do.call(rbind, lapply(split(d$x, d$View, drop = TRUE), range))
    ends <- ends[order(ends[, 1]), ]
    gaps <- ends[-1, 1] - ends[-nrow(ends), 2]
    expect_equal(as.vector(gaps) / diff(range(d$y)), rep(0.12, nrow(ends) - 1),
                 tolerance = 0.01)
  }
})
