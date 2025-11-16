#!/bin/bash

INPUT="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Repo/Refs/Partials/Tonggol_partials.fasta"
OUTPUT="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Repo/Refs/Partials/Tonggol_partials_cleaned.fasta"

awk '
  /^>/ {
    header = substr($0, 2)

    # Extract accession: first token (e.g. MW839134 or NC_004901)
    split(header, parts, /[[:space:]]+/)
    accession = parts[1]

    # Extract genus and species (capitalized Genus + lowercase species)
    match(header, /([A-Z][a-z]+)[[:space:]]+([a-z]+)/, taxon)
    genus = taxon[1]
    species = taxon[2]

    # Construct clean header
    if (genus != "" && species != "")
      print ">" genus "_" species "_" accession
    else
      print ">" accession   # fallback if no match found

    next
  }
  { print }
' "$INPUT" > "$OUTPUT"

echo "✅ Cleaned FASTA written to: $OUTPUT"
