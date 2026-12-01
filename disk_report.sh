#!/bin/bash

#Asks the user which directory to scan
read -p "Enter directory to scan " TARGET

#Print report header

echo "Disk Usage Report - $TARGET"
echo "Date: $(date)"
echo ""

#Shows disk space usage for all mounted filesystems in human readable format
echo "--- Disk Health ---"
df -h

echo ""
#Shows disk usage of subdirectoies, sorts largest files, show top 10

du -h "$TARGET" | sort -rh | head -10

echo ""
# Find all files, sorts them, shows top 10
echo "--- Top 10 largest files ---"
find "$TARGET" -type f | sort | head -10

echo ""
#Show total size of the target directory in human-readable format
echo "--- Total Size ---"
du -sh "$TARGET"
