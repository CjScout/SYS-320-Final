#!/bin/bash


TARGET="$1"

echo "-------------"
echo "Permissions Report - $TARGET"
echo "Date: $(date)"
echo""

echo "--- World-Writable Files ---"

echo ""
find "$TARGET" -type f -perm -o+w

echo ""
echo "--- Files with 777 Permissions ---"
find "$TARGET" -type f -perm 777

echo ""
echo "--- SUID Files ---"
find "$TARGET" -type f -perm -4000

echo ""
echo "--- SGID Files ---"
find "$TARGET" -type f -perm -2000

echo ""
echo "--- Files executable by others ---"
find "$TARGET" -type f -perm -o+x

echo ""
echo "--- World-Writable Directories ---"
find "$TARGET" -type d -perm -o+w
