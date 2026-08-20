# Air Pollution Forecasting in Mexican Cities

## Overview

This project implements a reproducible, automated pipeline for time-series
analysis and forecasting of air pollutants in major Mexican cities
Guadalajara, Monterrey, Valle de México). Inspired by research using the
rophet Forecasting Model (PFM), the pipeline tracks, models, and projects
ix pollutants: **CO**, **NO2**, **O3**, **PM10**, **PM2.5**, and **SO2**.

The workflow is built on the R `targets` package, which uses a Directed
cyclic Graph (DAG) to dynamically manage dependencies, parallelize branches
cross cities and pollutants, and cache intermediate results so that only
utdated steps are recomputed.

## Prerequisites

- **R** (version 4.3 or newer)
- **just** (a command runner)

## Setup

### 1. Install R dependencies

Run the dependency installer script to install all required packages
`targets`, `tarchetypes`, `tidyverse`, `arrow`, `prophet`, `skimr`,
yardstick`, etc.):

```bash
Rscript R/00_install_dependencies.R
```

If you prefer to install packages manually, execute the following in an R
onsole:

```r
required_packages <- c(
  "targets", "tarchetypes", "tidyverse", "arrow",
  "skimr", "prophet", "future", "furrr",
  "yardstick", "rio", "glue", "svglite", "optparse"
)
install.packages(required_packages)
```

### 2. Add input data

Place your `.parquet` files in the `data/` directory. The expected schema
or each file is:

```
date, co, no2, o3, pm10, pm2_5, so2
```

The pipeline will automatically discover any `.parquet` file placed in
data/`:

```
data/
├── Guadalajara.parquet
├── Monterrey.parquet
└── VMexico.parquet
```

## Run the pipeline

All commands are exposed through the `justfile`.

| Command | Description |
| --- | --- |
| `just run` | Execute the full pipeline. Only outdated steps or modified
ode/data will be rerun. |
| `just vis` | Open an interactive DAG visualization in your browser. |
| `just meta` | Show warnings, errors, or metadata from the last run. |
| `just clean` | Remove the `results/` folder and delete the `targets` cache
`_targets/`) to force a clean rerun. |

Example:

```bash
just run
```

If you do not use `just`, you can invoke `targets` directly from R:

```r
targets::tar_make()
```

## Pipeline architecture

The `_targets.R` file defines the DAG. Source scripts live in the `R/`
older:

```
R/
├── 00_install_dependencies.R   # Package installation helper
├── 01_data_prep.R              # Read parquet files and pivot to long
ormat
├── 02_eda.R                    # Generate summary tables (.usv)
├── 03_model.R                  # Fit models and export
etrics/hyperparameters
└── 04_plots.R                  # Create time-series plots (.svg)
```

### Stages

1. **Data preparation** (`01_data_prep.R`)
   Reads each parquet file, extracts the city name from the filename, and
ivots the wide data into tidy long format: `city`, `date`, `pollutant`,
value`.

2. **Exploratory analysis** (`02_eda.R`)
   Uses `skimr` to generate descriptive statistics for each city. Results
re saved as Unit Separator Value (`.usv`) files under `results/<city>/`.

3. **Model fitting** (`03_model.R`)
   Branches dynamically over each city × pollutant combination. Currently
ontains a mock model that writes a placeholder `.rds` model object plus
.usv` files for validation metrics and hyperparameter run details. In later
terations, this script will be replaced with the full Prophet fitting and
valuation workflow.

4. **Visualization** (`04_plots.R`)
   Produces a simple line plot for each city × pollutant time series.
utputs an SVG file under `results/<city>/`.

## Outputs

All generated artifacts are stored in `results/`, grouped by city:

```
results/
├── Guadalajara/
│   ├── Guadalajara_eda.usv
│   ├── co_model.rds
│   ├── co_cv.usv
│   ├── co_hparams.usv
│   ├── co_ts.svg
│   └── ...
├── Monterrey/
└── VMexico/
```

## Data storage

- Pipeline caches use native R serialization (`format = "rds"`).
- Summary metrics and hyperparameters are stored as `.usv` files using the
nit Separator Value delimiter (`\037`, octal 037). This guarantees a
elimiter that will not appear in ordinary text values.

## License

See the `LICENSE` file for details.
