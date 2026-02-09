#!/bin/bash

# Setting up directories

REF_DIR="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Refs/Mitogenomes" # Setting directory structure to the home directory for the mitogenomes to be downloaded into
SCRIPT_DIR="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Scripts" # Setting a directory structure to store all the scripts
mkdir -p $REF_DIR # Creating the home directory. Defining Entrez Search parameters for mitogenome download

QUERY="(Thunnus[Organism] OR thunnus[All Fields]) AND mitochondrion[All Fields] AND complete[All Fields] AND 15000:18000[SLEN]"
# This query searches for:
#   - records where the organism is *Thunnus* ("Thunnus[Organism]").
#   - OR anywhere the word "thunnus" appears ("thunnus[All Fields]").
#   - must include the term "mitochondrion" somewhere ("mitochondrion[All Fields]").
#   - must include the word "complete" in any field ("complete[All Fields]").
#   - and sequence length between 15,000 and 18,000 bp ("15000:18000[SLEN]")
 
echo "Searching and downloading mitogenomes from NCBI..." # Print a message to the screen so the user knows the script is doing something.

# Run an Entrez search against the 'nucleotide' database. `esearch` sends the query to NCBI's Nucleotide database and returns a list of matching Accession Numbers.
esearch -db nucleotide -query "$QUERY" \
    # Pass the resulting Accession Numbers to `efetch` to download full GenBank files for all accession numbers. This will be one concatenated file containing the genbank files for all matching accession numbers. Hence, this needs to be split by accession numbers and sorted into their individual species.  
    | efetch -format gb \
    # Redirect output into a GenBank file in your reference directory.
    > $REF_DIR/tuna_mitogenomes.gb


# Sort by species and accession numbers

if [[ ! -s "$REF_DIR/tuna_mitogenomes.gb" ]]; then
    echo "No mitogenomes found for the specified query."
    exit 1
fi 

echo "Sorting mitogenomes by species and accession numbers..."

awk ' BEGIN {record=""; species=""; acc=""} # BEGIN block runs once before reading any input genbank lines.
    
    BEGIN { record=""; species=""; acc="" } # Initialize variables for the current record.
    
# A new GenBank record starts whenever we see a LOCUS line.
         /^LOCUS/ { 
        if (record != "") {
            filename = "'$REF_DIR'/" species "_" acc ".gb"
# Build the output filename: <REF_DIR>/<Genus_species>_<ACCESSION>.gb
    
            print record > filename
            close(filename)
        }
        record = $0 "\n"; acc=""; species=""
    }
    
    /^ACCESSION/ { acc=$2 }
# Grab the accession identifier.

    /^  ORGANISM/ { species=$2"_"$3; gsub(" ", "_", species) }  
# Grab the genus and species from the ORGANISM line. This assumes the format "  ORGANISM  Genus species" in the Genbank file. Then replaces any spaces (if present) with underscores.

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

# This code chunk looks through the newly defined filenames for the .gb files (Genus_species_Accession), creates a new directory for each species, and moves the file into the respective species folder 
for file in $REF_DIR/*.gb; do
    if [[ -f "$file" ]]; then
        basefile=$(basename "$file" .gb)
        species=$(echo "$basefile" | cut -d'_' -f1-2)
        species_dir="$REF_DIR/$species"
        mkdir -p "$species_dir"
        mv "$file" "$species_dir/"
    fi
done

# Removing the concatenated mitogenome file
rm -f "$REF_DIR/tuna_mitogenomes.gb"

echo "Mitogenome download and organization complete."
