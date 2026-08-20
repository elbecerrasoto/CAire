plot_time_series <- function(data_subset) {
  city_name <- data_subset$city[1]
  pol_name <- data_subset$pollutant[1]

  out_dir <- file.path("results", city_name)
  dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

  p <- ggplot(data_subset, aes(x = date, y = value)) +
    geom_line(color = "#2C3E50", alpha = 0.8) +
    labs(
      title = glue("{pol_name} Concentration in {city_name}"),
      x = "Date", y = "Value"
    ) +
    theme_minimal()

  out_path <- file.path(out_dir, glue("{pol_name}_ts.svg"))
  ggsave(out_path, plot = p, width = 8, height = 4)

  return(out_path)
}
