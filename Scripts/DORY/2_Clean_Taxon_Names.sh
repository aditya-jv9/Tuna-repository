#!/bin/bash

# ─── PATHS ───────────────────────────────────────────────────────────────
CONCAT_FILE="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Aligns/DORY/Concatenated_Alignment.fasta"
CLEAN_FILE="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Aligns/DORY/Concatenated_Alignment_Cleaned.fasta"
FINAL_FILE="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Aligns/DORY/Concatenated_Alignment_Cleaned_Per_Taxon.fasta"

# ─── 1️⃣ STRIP HEADERS TO ACCESSION + GENUS + SPECIES ───────────────────────
awk '
  /^>/ {
    header=$0
    gsub(/^>/, "", header)    # remove ">"

    # split into tokens by spaces
    split(header, f, " ")

    # full accession is the first token (e.g. NC_014061_-_16S_rRNA)
    accblock=f[1]
    split(accblock, arr, "_")
    acc=arr[1]
    if (arr[2] ~ /^[0-9]+$/) {
      acc=arr[1] "_" arr[2]   # keep NC_014061 together
    }

    genus=f[2]
    species=f[3]

    print ">" acc "_" genus "_" species
    next
  }
  { print $0 }
' "$CONCAT_FILE" > "$CLEAN_FILE"

# ─── 2️⃣ MERGE SEQUENCES PER ACCESSION ─────────────────────────────────────
awk '
  /^>/ {
    name = substr($0,2)
    if (!(name in seq)) { order[++n] = name }
    next
  }
  {
    seq[name] = seq[name] $0
  }
  END {
    for (i=1; i<=n; i++) {
      nm = order[i]
      print ">" nm
      print seq[nm]
    }
  }
' "$CLEAN_FILE" > "$FINAL_FILE"

rm "$CLEAN_FILE"

echo "✅ Cleaned and concatenated alignment ready: $FINAL_FILE"
