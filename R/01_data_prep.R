load_and_pivot <- function(filepath) {
  city_name <- tools::file_path_sans_ext(basename(filepath))

  arrow::read_parquet(filepath) |>
    mutate(city = city_name) |>
    pivot_longer(
      cols = -c(date, city),
      names_to = "pollutant",
      values_to = "value"
    )
}
