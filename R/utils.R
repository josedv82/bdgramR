utils::globalVariables(c("Model", "Id", "x", "y", ".value", ".label"))

data_columns <- c("Model", "Id", "View", "Part", "Group", "Muscle", "Side",
                  "x", "y")

# Up to version 0.1.0 the dataset was called `data` and had to be passed to
# every function. That dataset is gone, so `data` in an old call now finds the
# function utils::data().
resolve_data <- function(data) {
  if (is.function(data)) {
    warning("The `data` dataset is now called `bdgram_data` and is used by ",
            "default. Please remove `data` from this call.", call. = FALSE)
    data <- NULL
  }
  if (is.null(data)) {
    return(bdgramR::bdgram_data)
  }
  if (!is.data.frame(data)) {
    stop("`data` must be a data frame like `bdgram_data`.", call. = FALSE)
  }
  absent <- setdiff(data_columns, names(data))
  if (length(absent)) {
    stop("`data` must have the same columns as `bdgram_data`. Missing: ",
         paste(absent, collapse = ", "), ".", call. = FALSE)
  }
  data
}

# `data` used to be the first argument, so bdgramr(data, "original_male") now
# arrives with the two the wrong way round.
resolve_args <- function(model, data, default) {
  if (is.function(model) || is.data.frame(model)) {
    old <- model
    model <- if (is.null(data)) default else data
    data <- old
  }
  list(model = model, data = resolve_data(data))
}

# Stop unless every one of `values` is in `choices`.
check_values <- function(values, choices, arg) {
  choices <- as.character(unique(choices))
  bad <- setdiff(as.character(values), choices)
  if (length(bad) || !length(values)) {
    found <- if (length(bad)) paste0(", not ", paste0('"', bad, '"', collapse = ", "))
    stop("`", arg, "` must be one of ",
         paste0('"', choices, '"', collapse = ", "), found, ".", call. = FALSE)
  }
  as.character(values)
}
