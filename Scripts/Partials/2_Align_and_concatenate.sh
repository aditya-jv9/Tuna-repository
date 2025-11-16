#!/bin/bash

# ─── PATHS ───────────────────────────────────────────────────────────────
mafft_container="/fast/tmp/containers/mafft-7.505.sif"
alias_command="singularity run $mafft_container mafft"
GENE_DIR="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Repo/Refs/Partials"
ALIGN_DIR="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Repo/Aligns/Partials"
CONCAT_FILE="$ALIGN_DIR/Concatenated_Alignment.fasta"
TMP_CONCAT="$ALIGN_DIR/Temp_Concat.fasta"

# ─── SETUP ───────────────────────────────────────────────────────────────
mkdir -p "$ALIGN_DIR"
> "$TMP_CONCAT"
> "$CONCAT_FILE"

# ─── CONCATENATE ALL FASTA FILES ─────────────────────────────────────────
fasta_files=("$GENE_DIR"/*.fasta)
if [ ! -e "${fasta_files[0]}" ]; then
    echo "No FASTA files found in $GENE_DIR"
    exit 1
fi

# Concatenate all FASTA files
cat "${fasta_files[@]}" > "$TMP_CONCAT"
echo "🔹 Concatenated ${#fasta_files[@]} FASTA files into $TMP_CONCAT"

# ─── ALIGN CONCATENATED FILE ─────────────────────────────────────────────
aligned_file="$ALIGN_DIR/Partials_Aligned.fasta"
echo "🔹 Aligning concatenated file..."
$alias_command --auto --adjustdirection --thread 8 "$TMP_CONCAT" > "$aligned_file"
echo "   Saved alignment: $aligned_file"

# ─── MOVE TO FINAL CONCATENATED FILE ─────────────────────────────────────
mv "$aligned_file" "$CONCAT_FILE"
rm "$TMP_CONCAT"

# ─── FINISH ──────────────────────────────────────────────────────────────
echo "✅ All FASTA files concatenated and aligned."
echo "📂 Final concatenated alignment: $CONCAT_FILE"
