#!/bin/bash

# Master Report Generator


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


resource_usage_report() {
#resource usage report that takes info from uptime, free, and ps to give the user system information in a clear human readable format
    echo ""
    echo "============================="
    echo "    Resource Usage Report"
    echo "============================="
    date

    echo ""
    echo "--- System Uptime and Load ---"
    uptime

    echo ""
    echo "--- Memory Usage ---"
    free -h

    echo ""
    echo "--- Top 5 CPU Processes ---"
    ps -eo pid,user,%cpu,comm --sort=-%cpu | head -n 6

    echo ""
    echo "--- Top 5 Memory Processes ---"
    ps -eo pid,user,%mem,comm --sort=-%mem | head -n 6

    echo ""
    echo "--- Total Processes ---"
    ps -e --no-headers | wc -l

    echo ""
    echo "--- Processes per User ---"
    ps -eo user --no-headers | sort | uniq -c | sort -rn
}


script_inventory_report() {
    read -rp "Directory to scan: " dir

    if [[ ! -d "$dir" ]]; then
        echo "Not a valid directory: $dir"
        return 1
    fi

    echo ""
    echo "============================="
    echo "    Script Inventory"
    echo "    $dir  |  $(date)"
    echo "============================="
    echo ""

    total=0
    runnable=0
    not_runnable=0

    for f in $(find "$dir" -type f -name "*.sh"); do
        ((total++))
        lines=$(wc -l < "$f")
        desc=$(head -5 "$f" | grep "^#[^!]" | head -1)

        if [[ -x "$f" ]]; then
            ((runnable++))
            status="[OK]"
        else
            ((not_runnable++))
            status="[--]"
        fi

        echo "  $status $f | $lines lines"
        [[ -n "$desc" ]] && echo "       $desc"
    done

    echo ""
    echo "  Total: $total | Runnable: $runnable | Not executable: $not_runnable"
}


user_activity_report() {   
    echo ""
    echo "============================="
    echo "    User Activity Report"
    echo "    $(date)"
    echo "============================="
    echo ""

    echo "--- Currently Logged In ---"
    w
    echo ""

    echo "--- Local User Accounts ---"
    while IFS= read -r line; do
        uid=$(echo "$line" | cut -d: -f3)
        if [[ $uid -ge 1000 ]]; then
            name=$(echo "$line" | cut -d: -f1)
            home=$(echo "$line" | cut -d: -f6)
            if [[ -d "$home" ]]; then
                status="home exists"
            else
                status="home MISSING"
            fi
            echo "  $name | UID: $uid | $home | $status"
        fi
    done < /etc/passwd
    echo ""

    echo "--- Failed Login Attempts (last 10) ---"
    if [[ -r /var/log/auth.log ]]; then
        grep "Failed password" /var/log/auth.log | tail -10
        echo ""
        echo "  Total failed attempts: $(grep -c "Failed password" /var/log/auth.log)"
    else
        echo "  Cannot read /var/log/auth.log (try running with sudo)"
    fi
}




main_menu() {
    while true; do
        echo ""
        echo "============================="
        echo "    Master Report Picker"
        echo "============================="
        echo "  1) Directory Contents Report"
        echo "  2) Disk Usage Report"
        echo "  3) Permissions Report"
        echo "  4) Resource Usage Report"
        echo "  5) Script Inventory Report"
        echo "  6) User Activity Report"
        echo "  7) Exit"
        echo "============================="
        read -rp "Select a report [1-7]: " choice

        case $choice in
            1) directory_contents_report ;;
            2) disk_usage_report ;;
            3) permissions_report ;;
            4) resource_usage_report ;;
            5) script_inventory_report ;;
            6) user_activity_report ;;
            7) echo "Goodbye."; break ;;
            *) echo "Invalid option. Please enter a number 1-7." ;;
        esac
    done
}

main_menu
