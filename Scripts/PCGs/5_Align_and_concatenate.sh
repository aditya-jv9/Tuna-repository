#!/bin/bash

# Directories
mafft_container="/fast/tmp/containers/mafft-7.505.sif"
alias_command="singularity run $mafft_container mafft"
GENE_DIR="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Refs/Mitogenomes/PCGs"
ALIGN_DIR="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Aligns/PCGs"
CONCAT_FILE="$ALIGN_DIR/Concatenated_Alignment.fasta"

mkdir -p "$ALIGN_DIR"
> "$CONCAT_FILE"

# Loop through each gene folder
for gene_folder in "$GENE_DIR"/*; do
    [ -d "$gene_folder" ] || continue
    gene_name=$(basename "$gene_folder")
    concat_file="$ALIGN_DIR/${gene_name}_Concat.fasta"
    aligned_file="$ALIGN_DIR/${gene_name}_Alignment.fasta"

    # Collect FASTA files
    fasta_files=("$gene_folder"/*.fasta)
    if [ ! -e "${fasta_files[0]}" ]; then
        echo "No FASTA files found in $gene_name, skipping..."
        continue
    fi

    # Concatenate all FASTA files in this gene folder
    cat "${fasta_files[@]}" > "$concat_file"
    echo "Concatenated ${#fasta_files[@]} FASTA files for $gene_name into $concat_file"

    # Align concatenated file with MAFFT
    $alias_command --auto --adjustdirection --thread 8 "$concat_file" > "$aligned_file"
    echo "Saved alignment: $aligned_file"

    # Append aligned sequences to final concatenated alignment
    cat "$aligned_file" >> "$CONCAT_FILE"
done

echo "All genes aligned and concatenated into $CONCAT_FILE"
echo "✅ Alignment and concatenation complete."
