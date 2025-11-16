#!/bin/bash

# ─── PATHS ───────────────────────────────────────────────────────────────
mafft_container="/fast/tmp/containers/mafft-7.505.sif"
alias_command="singularity run $mafft_container mafft"
GENE_DIR="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Refs/Mitogenomes/DORY"
ALIGN_DIR="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Aligns/DORY"
CONCAT_FILE="$ALIGN_DIR/Concatenated_Alignment.fasta"

# ─── SETUP ───────────────────────────────────────────────────────────────
mkdir -p "$ALIGN_DIR"
> "$CONCAT_FILE"

# ─── LOOP THROUGH FASTA FILES ─────────────────────────────────────────────
for fasta_file in "$GENE_DIR"/*.fasta; do
    # Skip if no FASTA files exist
    [ -e "$fasta_file" ] || { echo "No FASTA files found in $GENE_DIR"; exit 1; }

    # Get filename without extension
    gene_name=$(basename "$fasta_file" .fasta)
    aligned_file="$ALIGN_DIR/${gene_name}_aligned.fasta"

    echo "🔹 Aligning $gene_name..."

    # Align with MAFFT
    $alias_command --auto --adjustdirection --thread 8 "$fasta_file" > "$aligned_file"

    echo "   Saved alignment: $aligned_file"

    # Add to concatenated file
    cat "$aligned_file" >> "$CONCAT_FILE"
done

# ─── FINISH ──────────────────────────────────────────────────────────────
echo "✅ All FASTA files aligned."
echo "📂 Final concatenated alignment: $CONCAT_FILE"
