library(targets)
library(tarchetypes)

tar_source("R")

tar_option_set(
  packages = c("tidyverse", "arrow", "skimr", "glue", "readr", "ggplot2"),
  format = "rds"
)

list(
  # 1. Use tar_files to dynamically branch over each file in data/
  tar_files(
    city_files,
    list.files("data", pattern = "\\.parquet$", full.names = TRUE)
  ),

  # 2. EDA outputs per city file branch
  tar_target(
    eda_files,
    generate_eda(city_files),
    pattern = map(city_files),
    format = "file"
  ),

  # 3. Clean each file independently and auto-bind rows
  tar_target(
    clean_data,
    load_and_pivot(city_files),
    pattern = map(city_files)
  ),

  # 4. Group data by city x pollutant
  tar_target(
    grouped_data,
    clean_data |> group_by(city, pollutant) |> tar_group(),
    iteration = "group"
  ),

  # 5. Mock model fitting
  tar_target(
    mock_model_files,
    mock_model_fit(grouped_data),
    pattern = map(grouped_data),
    format = "file"
  ),

  # 6. Generate time series line plots per combination
  tar_target(
    ts_plots,
    plot_time_series(grouped_data),
    pattern = map(grouped_data),
    format = "file"
  )
)