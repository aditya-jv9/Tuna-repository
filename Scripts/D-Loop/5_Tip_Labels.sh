#!/bin/bash

# Input and output files
TREEFILE="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Trees/D-loop-All-Repo/D-loop-All-Repo.treefile"
OUTCSV="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/CSVs/tree_tips.csv"

# Collapse file to one line and prepend '(' so the first tip matches
tree="$(tr -d '\n' < "$TREEFILE")"
tree="($tree"

# Extract only tip labels (before first colon, after ( or ,)
printf "%s\n" "$tree" \
  | grep -oP '(?<=\(|,)[^():,;]+(?=:)' \
  > "$OUTCSV"

echo "Wrote $(wc -l < "$OUTCSV") tip labels to $OUTCSV"
