default:
    @just --list

format:
    Rscript -e 'styler::style_dir(".")'

# Run the pipeline
run: uncompress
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
    rm -rf data/

# Compress the data directory into a zstd-compressed tarball
compress:
    @echo "Compressing data/ -> data.tar.zst..."
    tar -I 'zstd -19 --long' -cf data.tar.zst data/
    @ls -lh data.tar.zst

# Decompress data.tar.zst back into data/
uncompress:
    @echo "Decompressing data.tar.zst -> data/..."
    tar -I zstd -xf data.tar.zst
    @ls -la data/
