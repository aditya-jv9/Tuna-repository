#!/usr/bin/env python3
import os
from Bio import SeqIO

# ─── CONFIG ────────────────────────────────────────────────────────────────
GB_FOLDER   = "/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Refs/Mitogenomes/Whole/All"
BASE_OUTDIR = "/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Refs/Mitogenomes/PCGs"

# target protein-coding mitochondrial genes
TARGET_GENES = [
    "ATP6", "ATP8", "COX1", "COX2", "COX3",
    "CYTB", "ND1", "ND2", "ND3", "ND4", "ND4L", "ND5", "ND6"
]

# mapping possible /product names to standardized gene names
PRODUCT_MAP = {
    "NADH DEHYDROGENASE SUBUNIT 1": "ND1",
    "NADH DEHYDROGENASE SUBUNIT 2": "ND2",
    "NADH DEHYDROGENASE SUBUNIT 3": "ND3",
    "NADH DEHYDROGENASE SUBUNIT 4": "ND4",
    "NADH DEHYDROGENASE SUBUNIT 4L": "ND4L",
    "NADH DEHYDROGENASE SUBUNIT 5": "ND5",
    "NADH DEHYDROGENASE SUBUNIT 6": "ND6",
    "CYTB": "CYTB",
    "CYTOCHROME C OXIDASE SUBUNIT I": "COX1",
    "CYTOCHROME OXIDASE SUBUNIT I": "COX1",
    "CYTOCHROME C OXIDASE SUBUNIT II": "COX2",
    "CYTOCHROME OXIDASE SUBUNIT II": "COX2",
    "CYTOCHROME C OXIDASE SUBUNIT III": "COX3",
    "CYTOCHROME OXIDASE SUBUNIT III": "COX3",
    "ATP SYNTHASE F0 SUBUNIT 6": "ATP6",
    "ATP SYNTHASE F0 SUBUNIT 8": "ATP8",
}

# make gene folders if they don't exist
for g in TARGET_GENES:
    os.makedirs(os.path.join(BASE_OUTDIR, g), exist_ok=True)

def get_gene_name(feat):
    """Return the standardized gene name from /gene or /product."""
    gene = feat.qualifiers.get("gene", [""])[0].upper().replace(" ", "")
    if gene in TARGET_GENES:
        return gene

    product = feat.qualifiers.get("product", [""])[0].upper().replace(" ", "")
    for key, val in PRODUCT_MAP.items():
        key_norm = key.upper().replace(" ", "")
        if product == key_norm:
            return val
    return None

def extract(gb_path):
    """Extract CDS sequences from a GenBank file into gene-specific FASTA files."""
    # species + accession from filename (Species-Accession.gb)
    root = os.path.splitext(os.path.basename(gb_path))[0]
    if "-" in root:
        organism, accession = root.rsplit("-", 1)
    else:
        organism, accession = root, ""
    organism, accession = organism.strip(), accession.strip()

    rec = SeqIO.read(gb_path, "genbank")
    for feat in rec.features:
        if feat.type != "CDS":
            continue

        std_gene = get_gene_name(feat)
        if not std_gene or std_gene not in TARGET_GENES:
            continue

        seq = feat.extract(rec.seq)
        if feat.strand == -1:
            seq = seq.reverse_complement()

        fname   = f"{std_gene}_{organism}_{accession}.fasta"
        header  = f">{std_gene}|{organism}|{accession}"
        outdir  = os.path.join(BASE_OUTDIR, std_gene)
        with open(os.path.join(outdir, fname), "w") as fh:
            fh.write(header + "\n" + str(seq) + "\n")

if __name__ == "__main__":
    for fn in os.listdir(GB_FOLDER):
        if fn.lower().endswith(".gb"):
            extract(os.path.join(GB_FOLDER, fn))
