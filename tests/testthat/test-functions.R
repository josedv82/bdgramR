test_that("functions work without passing the dataset", {
  expect_equal(nrow(model_types()), 11)
  expect_s3_class(bdgramr(), "data.frame")
  expect_s3_class(glimpse_models(), "ggplot")
  expect_equal(bdgramr(), bdgramr("futuristic_male"))
})

test_that("an unknown model is an error that lists the valid ones", {
  expect_error(bdgramr("orignal_male"), "original_male.*not \"orignal_male\"")
  expect_error(glimpse_models("nope"), "must be one of")
  expect_error(bdgramr(c("basic_male", "basic_female")), "single")
})

test_that("view and side filter the diagram", {
  d <- bdgramr("original_male", view = "Anterior", side = "Left")
  expect_equal(levels(d$View), "Anterior")
  expect_equal(levels(d$Side), "Left")
  expect_error(bdgramr("original_male", view = "Left"), "Anterior")
  expect_equal(levels(bdgramr("multi_view_male", view = "Left")$View), "Left")
})

test_that("bdgram_muscles() has one row per shape", {
  m <- bdgram_muscles("original_male")
  expect_false(anyDuplicated(m$Id) > 0)
  expect_equal(nrow(m), 58)
})

test_that("calls written for 0.1.0 still work, with a warning", {
  old <- utils::data
  expect_warning(res <- bdgramr(data = old, model = "basic_male"), "bdgram_data")
  expect_equal(res, bdgramr("basic_male"))
  expect_warning(res <- bdgramr(old, "basic_male"), "bdgram_data")
  expect_equal(res, bdgramr("basic_male"))
  expect_warning(res <- model_types(old), "bdgram_data")
  expect_equal(res, model_types())
  expect_warning(glimpse_models(old, "basic_male"), "bdgram_data")
  expect_warning(glimpse_models(data = old), "bdgram_data")
})

test_that("your own coordinates can be used", {
  mine <- bdgram_data[bdgram_data$Model == "basic_male", ]
  expect_equal(nrow(model_types(mine)), 1)
  expect_equal(bdgramr("basic_male", data = mine), bdgramr("basic_male"))
  expect_error(bdgramr("basic_male", data = mine["x"]), "Missing: Model")
  expect_error(bdgramr("basic_male", data = 1), "data frame")
})
