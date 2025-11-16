#!/bin/bash
# build_tuna_tree.sh
#
# Runs IQ-TREE2 on your concatenated Tuna mitogenome alignments,
# using ModelFinder + greedy partition merging, Ultrafast Bootstrap,
# and SH-like aLRT. Output treefile: Tuna_Tree.treefile

# ─── PATHS ──────────────────────────────────────────────────────────────────
ALIGN_FILE="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Aligns/PCGs/Concatenated_Alignment_Cleaned_Per_Taxon.fasta"
TREE_BASE="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Trees"
IQTREE_IMG="/fast/tmp/containers/iqtree-2.2.2.2.sif"

# ─── SETTINGS ────────────────────────────────────────────────────────────────
PREFIX="PCGs"          # output prefix → creates Tuna_Tree.treefile
OUTDIR="$TREE_BASE/$PREFIX"  # e.g. …/Tuna_Tree/Tuna_Tree

# ─── PREPARE OUTPUT ───────────────────────────────────────────────────────────
mkdir -p "$OUTDIR"
cd "$OUTDIR"

echo "🏗 Building tree with prefix '$PREFIX' from:"
echo "   $ALIGN_FILE"

# ─── IQ-TREE2 COMMAND ─────────────────────────────────────────────────────────
singularity exec "$IQTREE_IMG" iqtree2 \
  --prefix "$PREFIX" \
  -s "$ALIGN_FILE" \
  -m MFP+MERGE \
  -o Euthynnus_affinis \
  --rcluster 10 \
  -B 1000 \
  --boot-trees \
  --alrt 1000 \
  -T AUTO

# ─── SUMMARY ─────────────────────────────────────────────────────────────────
echo "✅ Done. Key outputs in $OUTDIR:"
echo "   • Tree file:        $PREFIX.treefile"
echo "   • IQ-TREE report:   $PREFIX.iqtree"
echo "   • UFBoot trees:     $PREFIX.ufboot"
echo "   • SH-aLRT supports: $PREFIX.alrt"
