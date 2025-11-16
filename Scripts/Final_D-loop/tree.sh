#!/bin/bash
# build_tuna_tree.sh
#
# Runs IQ-TREE2 on your concatenated Tuna mitogenome alignments,
# using ModelFinder + greedy partition merging, Ultrafast Bootstrap,
# and SH-like aLRT. Output treefile: Tuna_Tree.treefile

# ─── PATHS ──────────────────────────────────────────────────────────────────
ALIGN_FILE="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Repo/Aligns/Final_D-loop/D-loop-Final.fasta"
TREE_BASE="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Repo/Trees"
IQTREE_IMG="/fast/tmp/containers/iqtree-2.2.2.2.sif"

# ─── SETTINGS ────────────────────────────────────────────────────────────────
PREFIX="Final_D-loop"          # output prefix → creates Tuna_Tree.treefile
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
  -m GTR+G \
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
