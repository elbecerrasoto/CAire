# Run the pipeline
run:
    Rscript -e "targets::tar_make()"

# View the pipeline graph (shows what is up-to-date vs outdated)
vis:
    Rscript -e "targets::tar_visnetwork()"

# Check for warnings/errors from the last run
meta:
    Rscript -e "targets::tar_meta(fields = warnings)"

# Destroy the targets cache to force a totally clean run
clean:
    Rscript -e "targets::tar_destroy()"
    rm -rf results/