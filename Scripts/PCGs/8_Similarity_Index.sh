#!/usr/bin/env python3
from Bio import SeqIO
import csv

ALIGN_FILE = "/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Aligns/Concatenated_Alignment_Cleaned_Per_Taxon.fasta"
OUT_CSV   = "/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/CSVs/Tuna_Percent_Match_Matrix.csv"

alignment = list(SeqIO.parse(ALIGN_FILE, "fasta"))
names = [rec.id for rec in alignment]
n = len(alignment)

matrix = []
for i in range(n):
    row = []
    seq1 = alignment[i].seq
    for j in range(n):
        seq2 = alignment[j].seq
        matches = sum(a == b for a, b in zip(seq1, seq2))
        row.append(round(matches / len(seq1) * 100, 2))
    matrix.append(row)

# Write CSV
with open(OUT_CSV, "w", newline="") as f:
    writer = csv.writer(f)
    writer.writerow([""] + names)  # header
    for name, row in zip(names, matrix):
        writer.writerow([name] + row)

print(f"✅ Percent match matrix saved to {OUT_CSV}")
