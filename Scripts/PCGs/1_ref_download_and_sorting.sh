#!/bin/bash

# Setting up directories
REF_DIR="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Refs/Mitogenomes"
SCRIPT_DIR="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Scripts"
mkdir -p $REF_DIR

# Defining Entrez Search parameters for mitogenome download

QUERY="(Thunnus[Organism] OR thunnus[All Fields]) AND mitochondrion[All Fields] AND complete[All Fields] AND 15000:18000[SLEN]"
echo "Searching and downloading mitogenomes from NCBI..."
esearch -db nucleotide -query "$QUERY" | efetch -format gb > $REF_DIR/tuna_mitogenomes.gb

# Sort by species and accession numbers

if [[ ! -s "$REF_DIR/tuna_mitogenomes.gb" ]]; then
    echo "No mitogenomes found for the specified query."
    exit 1
fi

echo "Sorting mitogenomes by species and accession numbers..."
awk ' BEGIN {record=""; species=""; acc=""}
         /^LOCUS/ { 
        if (record != "") {
            # save the previous record to a file named species_accession.gb
            filename = "'$REF_DIR'/" species "_" acc ".gb"
            print record > filename
            close(filename)
        }
        record = $0 "\n"; acc=""; species=""
    }
    /^ACCESSION/ { acc=$2 }
    /^  ORGANISM/ { species=$2"_"$3; gsub(" ", "_", species) }
    { if (NR>1) record = record $0 "\n" }
    END {
        if (record != "") {
            filename = "'$r'/" species "_" acc ".gb"
            print record > filename
        }
    }
' $REF_DIR/tuna_mitogenomes.gb

# Creating directories and moving files

echo "Organizing files into species-specific directories..."
for file in $REF_DIR/*.gb; do
    if [[ -f "$file" ]]; then
        basefile=$(basename "$file" .gb)
        species=$(echo "$basefile" | cut -d'_' -f1-2)
        species_dir="$REF_DIR/$species"
        mkdir -p "$species_dir"
        mv "$file" "$species_dir/"
    fi
done

# Removing the combined file

rm -f "$REF_DIR/tuna_mitogenomes.gb"

echo "Mitogenome download and organization complete."