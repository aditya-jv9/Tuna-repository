#!/bin/bash

GB_FILE="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Repo/Refs/Partials/Obesus_LC.gb"
OUT_CSV="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Repo/CSVs/GenBank_Authors.csv"

# Initialize CSV
echo "Accession,Authors" > "$OUT_CSV"

# Variables
accession=""
authors=""

# Read file line by line
while IFS= read -r line; do
    # New entry detected
    if [[ $line == LOCUS* ]]; then
        # Save previous entry
        if [[ -n $accession ]]; then
            echo "$accession,\"$authors\"" >> "$OUT_CSV"
        fi
        accession=""
        authors=""
    elif [[ $line == ACCESSION* ]]; then
        accession=$(echo "$line" | awk '{print $2}')
    elif [[ $line == AUTHORS* ]]; then
        # Concatenate multiple AUTHORS lines if present
        author_line=$(echo "$line" | sed 's/AUTHORS\s*//')
        if [[ -z $authors ]]; then
            authors="$author_line"
        else
            authors="$authors; $author_line"
        fi
    fi
done < "$GB_FILE"

# Save last entry
if [[ -n $accession ]]; then
    echo "$accession,\"$authors\"" >> "$OUT_CSV"
fi

echo "✅ Author list saved to $OUT_CSV"
