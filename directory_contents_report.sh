#!/bin/bash
directory_contents_report() {
    # Directory contents report that uses find to sort the files in a chosen directory by type and list the hidden, no extension, and executable files in a clear human readable format
    read -rp "Enter a directory path: " dir

    if [[ -d "$dir" ]]; then
        # Has an extension: there is a dot somewhere after the first character
        has_ext='.*/[^/]+\.[^/]*'
        # No extension: no dot after the first character
        no_ext='.*/[^/][^/.]*'

        echo ""
        echo "============================="
        echo "  Directory Contents Report"
        echo "============================="
        date
        echo "Directory: $dir"

        echo ""
        echo "--- Summary ---"
        echo "Total files:       $(find "$dir" -type f | wc -l)"
        echo "Total directories: $(find "$dir" -mindepth 1 -type d | wc -l)"
        echo "Total size:        $(du -sh "$dir" | cut -f1)"

        echo ""
        echo "--- Files by Type (extension) ---"
        find "$dir" -type f -regex "$has_ext" | grep -o '\.[^.]*$' | sort | uniq -c | sort -rn
        echo "      $(find "$dir" -type f -regex "$no_ext" | wc -l) (no extension)"

        echo ""
        echo "--- Hidden Files ---"
        find "$dir" -type f -name ".*"
        echo "Count: $(find "$dir" -type f -name ".*" | wc -l)"

        echo ""
        echo "--- Files With No Extension ---"
        find "$dir" -type f -regex "$no_ext"
        echo "Count: $(find "$dir" -type f -regex "$no_ext" | wc -l)"

        echo ""
        echo "--- Executable Files ---"
        find "$dir" -type f -executable
        echo "Count: $(find "$dir" -type f -executable | wc -l)"
    else
        echo "Error: '$dir' is not a directory."
    fi
}
