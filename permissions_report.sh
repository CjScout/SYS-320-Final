#!/bin/bash

# Ask the user which directory to scan
read -p "Enter directory to scan: " TARGET

# Print report header
echo "Permissions Report - $TARGET"
echo "Date: $(date)"
echo ""

# Find files that anyone on the system can write to 
echo "--- World-Writable Files ---"
find "$TARGET" -type f -perm 777

echo ""
# Find files that run as the file owner, most often root, which is security risk

echo "--- SUID Files ---"
find "$TARGET" -type f -perm -4000

echo ""
# Find files that others (non-owners) can execute
echo "--- Files executable by Others ---"
find "$TARGET" -type f -perm -o+x

echo ""
# FIn directories that anyone on the system can write to
echo " --- World Writable directories ---"
find "$TARGET" -type d -perm -o+w
