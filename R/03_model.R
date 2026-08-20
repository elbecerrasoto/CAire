mock_model_fit <- function(data_subset) {
  city_name <- data_subset$city[1]
  pol_name <- data_subset$pollutant[1]

  out_dir <- file.path("results", city_name)
  dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

  rds_path <- file.path(out_dir, glue("{pol_name}_model.rds"))
  cv_path <- file.path(out_dir, glue("{pol_name}_cv.usv"))
  hp_path <- file.path(out_dir, glue("{pol_name}_hparams.usv"))

  # 1. Write mock RDS using tidyverse readr::write_rds
  write_rds(list(mock = TRUE, city = city_name, pollutant = pol_name), rds_path)

  # 2. Write mock metrics USV
  cv_mock <- tibble(metric = c("rmse", "mae"), value = c(12.3, 8.2))
  write_delim(cv_mock, cv_path, delim = "\037")

  # 3. Write mock hyperparameter run details USV
  hp_mock <- tibble(
    timestamp = as.character(Sys.time()),
    cp_n = 42,
    seas_mode = "additive"
  )
  write_delim(hp_mock, hp_path, delim = "\037")

  return(c(rds_path, cv_path, hp_path))
}
