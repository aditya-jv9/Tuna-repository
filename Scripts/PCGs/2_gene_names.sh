#!/bin/bash

GB_DIR="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Refs/Mitogenomes/Whole/All"
OUT_CSV="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/CSVs/gene_names.csv"

# Initialize the output CSV file with header
echo "File,Gene" > "$OUT_CSV"

# Loop through each GenBank file in the directory
for gb in "$GB_DIR"/*.gb; do
    # Extract the base filename without path and extension
    fname=$(basename "$gb" .gb)
    # Extract all the /gene="..." entries
    grep '/gene="' "$gb" | sed -E 's/.*\/gene="([^"]+)".*/\1/' | while read -r gene; do
        # Append the filename and gene name to the CSV
        echo "$fname,$gene" >> "$OUT_CSV"
    done
done

echo "Gene names extracted to $OUT_CSV"