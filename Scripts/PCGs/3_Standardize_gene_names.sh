#!/bin/bash

# Directory containing .gb files
DIR="/home/jc944626/CowmanLab/bioinfomaniacs/Tuna/Refs/Mitogenomes/Whole/All"

cd "$DIR" || exit

for file in *.gb; do
    echo "Standardizing gene names in: $file"

    # Use sed to replace all variants with standardized names
    sed -i \
        -e 's/ATPase[ ]*8/ATP8/gI' \
        -e 's/ATPase[ ]*6/ATP6/gI' \
        -e 's/\<COI\>/COX1/g' \
        -e 's/\<COII\>/COX2/g' \
        -e 's/\<COIII\>/COX3/g' \
        -e 's/[Cc]ytochrome[ ]*b/CYTB/g' \
        -e 's/\<cytb\>/CYTB/g' \
        -e 's/\<nd4L\>/ND4L/g' \
        -e 's/\<nd4\>/ND4/g' \
        -e 's/\<nd5\>/ND5/g' \
        -e 's/\<nd6\>/ND6/g' \
        -e 's/\<nd3\>/ND3/g' \
        "$file"
done
