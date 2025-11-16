#!/bin/bash

INPUT="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Aligns/D-loop/Concatenated_Alignment.fasta"
OUTPUT="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Aligns/D-loop/Concatenated_Alignment_Cleaned.fasta"

awk '
  /^>/ {
    header = substr($0, 2)          # remove ">"
    
    # Grab accession (first token)
    split(header, first, " ");      
    accession = first[1]

    # Find genus + species (word "Thunnus" and next word)
    genus = ""; species = ""
    for(i=1; i<=NF; i++){
        if($i == "Thunnus"){
            genus = $i
            species = $(i+1)
            break
        }
    }

    print ">" genus "_" species "_" accession
    next
  }
  { print $0 }  # sequence lines
' "$INPUT" > "$OUTPUT"

echo "✅ Reformatted fasta saved to $OUTPUT"
