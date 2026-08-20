write_usv <- function(tb, path) {
  write_delim(tb, path, delim = "\037")
}

generate_eda <- function(filepath) {
  city_name <- tools::file_path_sans_ext(basename(filepath))
  df <- arrow::read_parquet(filepath)

  skim_res <- skimr::skim(df)

  out_dir <- file.path("results", city_name)
  dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

  out_path <- file.path(out_dir, glue("{city_name}_eda.usv"))
  write_usv(skim_res, out_path)

  return(out_path)
}
