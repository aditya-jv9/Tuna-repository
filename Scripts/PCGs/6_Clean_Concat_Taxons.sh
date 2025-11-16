# Paths
CONCAT_FILE="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Aligns/PCGs/Concatenated_Alignment.fasta"
CLEAN_FILE="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Aligns/PCGs/Concatenated_Alignment_Cleaned.fasta"
FINAL_FILE="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Aligns/PCGs/Concatenated_Alignment_Cleaned_Per_Taxon.fasta"

# 1️⃣ Strip gene names from headers (remove everything before @ or |)
awk 'BEGIN {FS=">"; OFS=">";} 
     /^>/ { 
       split($2, arr, "[@|]"); 
       print ">" arr[2]; 
       next; 
     } 
     { print $0; }' "$CONCAT_FILE" > "$CLEAN_FILE"

# 2️⃣ Concatenate sequences per species (same species will be merged into one)
awk '
  /^>/ {
    name = substr($0,2)
    if (!(name in seq)) { order[++n] = name }
    next
  }
  {
    seq[name] = seq[name] $0
  }
  END {
    for (i=1; i<=n; i++) {
      nm = order[i]
      print ">" nm
      print seq[nm]
    }
  }
' "$CLEAN_FILE" > "$FINAL_FILE"

rm "$CLEAN_FILE"

echo "✅ Cleaned and concatenated alignment ready: $FINAL_FILE"
