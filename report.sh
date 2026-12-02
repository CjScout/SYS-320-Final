#!/bin/bash

# Master Report Generator
# Presents a menu of system reports (directory contents, disk usage,
# permissions, resource usage, script inventory, user activity) and
# runs the one the user picks.


directory_contents_report() {
    # Directory contents report that uses find to sort the files in a chosen directory by type and list the hidden, no extension, and executable files in a clear human readable format
    # Ask the user which directory to scan
    read -rp "Enter a directory path: " dir

    # Only run the report if the input is a real directory
    if [[ -d "$dir" ]]; then
        # Has an extension: there is a dot somewhere after the first character
        has_ext='.*/[^/]+\.[^/]*'
        # No extension: no dot after the first character
        no_ext='.*/[^/][^/.]*'

        # Print report header
        echo ""
        echo "============================="
        echo "    Directory Contents Report"
        echo "============================="
        echo "Date: $(date)"
        echo "Directory: $dir"
        echo ""

        # Count files and subdirectories, and show the total size
        echo "--- Summary ---"
        echo "Total files:       $(find "$dir" -type f | wc -l)"
        echo "Total directories: $(find "$dir" -mindepth 1 -type d | wc -l)"
        echo "Total size:        $(du -sh "$dir" | cut -f1)"

        echo ""
        # Pull the extension off each file name and count how many of each there are
        echo "--- Files by Type (extension) ---"
        find "$dir" -type f -regex "$has_ext" | grep -o '\.[^.]*$' | sort | uniq -c | sort -rn
        echo "      $(find "$dir" -type f -regex "$no_ext" | wc -l) (no extension)"

        echo ""
        # Hidden files are any whose name starts with a dot
        echo "--- Hidden Files ---"
        find "$dir" -type f -name ".*"
        echo "Count: $(find "$dir" -type f -name ".*" | wc -l)"

        echo ""
        # List files that matched the no extension pattern
        echo "--- Files With No Extension ---"
        find "$dir" -type f -regex "$no_ext"
        echo "Count: $(find "$dir" -type f -regex "$no_ext" | wc -l)"

        echo ""
        # List files the current user is allowed to run
        echo "--- Executable Files ---"
        find "$dir" -type f -executable
        echo "Count: $(find "$dir" -type f -executable | wc -l)"
    else
        echo "Error: '$dir' is not a directory."
    fi
}

disk_usage_report() {
        # Disk usage report that uses df, du, and find to show filesystem space,
        # the biggest subdirectories, and the total size of a chosen directory

        #Asks the user which directory to scan
        read -p "Enter directory to scan " TARGET

        #Print report header
        echo ""
        echo "============================="
        echo "    Disk Usage Report"
        echo "============================="
        echo "Date: $(date)"
        echo "Directory: $TARGET"
        echo ""

        #Shows disk space usage for all mounted filesystems in human readable format
        echo "--- Disk Health ---"
        df -h

        echo ""
        #Shows disk usage of subdirectories, sorts largest first, shows top 10

        du -h "$TARGET" | sort -rh | head -10

        echo ""
        # Find all files, sorts them, shows top 10
        echo "--- Top 10 largest files ---"
        find "$TARGET" -type f | sort | head -10

        echo ""
        #Show total size of the target directory in human-readable format
        echo "--- Total Size ---"
        du -sh "$TARGET"
}

permissions_report() {
    # Permissions report that uses find to flag files and directories with
    # risky permissions (world-writable, SUID, executable by others)

    # Ask the user which directory to scan
    read -p "Enter directory to scan: " TARGET

    # Print report header
    echo ""
    echo "============================="
    echo "    Permissions Report"
    echo "============================="
    echo "Date: $(date)"
    echo "Directory: $TARGET"
    echo ""

    # Find files that anyone on the system can write to 
    echo "--- World-Writable Files ---"
    find "$TARGET" -type f -perm -o+w

    echo ""
    # Find files that run as the file owner, most often root, which is security risk

    echo "--- SUID Files ---"
    find "$TARGET" -type f -perm -4000

    echo ""
    # Find files that others (non-owners) can execute
    echo "--- Files executable by Others ---"
    find "$TARGET" -type f -perm -o+x

    echo ""
    # Find directories that anyone on the system can write to
    echo "--- World Writable directories ---"
    find "$TARGET" -type d -perm -o+w
}

resource_usage_report() {
    #resource usage report that takes info from uptime, free, and ps to give the user system information in a clear human readable format

    # Print report header
    echo ""
    echo "============================="
    echo "    Resource Usage Report"
    echo "============================="
    echo "Date: $(date)"
    echo ""

    # How long the system has been up and the load averages
    echo "--- System Uptime and Load ---"
    uptime

    echo ""
    # RAM and swap usage in human readable sizes
    echo "--- Memory Usage ---"
    free -h

    echo ""
    # Sort processes by CPU use; head -n 6 keeps the header line plus the top 5
    echo "--- Top 5 CPU Processes ---"
    ps -eo pid,user,%cpu,comm --sort=-%cpu | head -n 6

    echo ""
    # Same as above, sorted by memory use instead
    echo "--- Top 5 Memory Processes ---"
    ps -eo pid,user,%mem,comm --sort=-%mem | head -n 6

    echo ""
    # Count every running process
    echo "--- Total Processes ---"
    ps -e --no-headers | wc -l

    echo ""
    # Count how many processes each user owns, most first
    echo "--- Processes per User ---"
    ps -eo user --no-headers | sort | uniq -c | sort -rn
}


script_inventory_report() {
    # Script inventory report that finds every .sh file in a chosen directory and
    # shows whether it is executable, its line count, and its description comment
    # Note: file names containing spaces are not supported

    # Ask the user which directory to scan
    read -rp "Directory to scan: " dir

    # Stop if the input is not a real directory
    if [[ ! -d "$dir" ]]; then
        echo "Not a valid directory: $dir"
        return 1
    fi

    # Print report header
    echo ""
    echo "============================="
    echo "    Script Inventory Report"
    echo "============================="
    echo "Date: $(date)"
    echo "Directory: $dir"
    echo ""

    # Counters for the summary line
    total=0
    runnable=0
    not_runnable=0

    # Loop over every .sh file found in the directory
    for f in $(find "$dir" -type f -name "*.sh"); do
        ((total++))
        # Number of lines in the script
        lines=$(wc -l < "$f")
        # First comment in the top 5 lines (skipping the #! shebang) is used as the description
        desc=$(head -5 "$f" | grep "^#[^!]" | head -1)

        # Mark the script [OK] if it can be run, [--] if it cannot
        if [[ -x "$f" ]]; then
            ((runnable++))
            status="[OK]"
        else
            ((not_runnable++))
            status="[--]"
        fi

        # Print the script's info, plus its description if it has one
        echo "  $status $f | $lines lines"
        [[ -n "$desc" ]] && echo "       $desc"
    done

    # Summary of all scripts found
    echo ""
    echo "  Total: $total | Runnable: $runnable | Not executable: $not_runnable"
}


user_activity_report() {
    # User activity report that shows who is logged in, lists the regular user
    # accounts from /etc/passwd, and shows recent failed login attempts

    # Print report header
    echo ""
    echo "============================="
    echo "    User Activity Report"
    echo "============================="
    echo "Date: $(date)"
    echo ""

    # w shows who is logged in and what they are running
    echo "--- Currently Logged In ---"
    w
    echo ""

    # Read /etc/passwd one line at a time (fields are separated by :)
    echo "--- Local User Accounts ---"
    while IFS= read -r line; do
        # Field 3 is the user ID; regular (non-system) users start at 1000
        uid=$(echo "$line" | cut -d: -f3)
        if [[ $uid -ge 1000 ]]; then
            # Field 1 is the username, field 6 is the home directory
            name=$(echo "$line" | cut -d: -f1)
            home=$(echo "$line" | cut -d: -f6)
            # Check that the user's home directory actually exists
            if [[ -d "$home" ]]; then
                status="home exists"
            else
                status="home MISSING"
            fi
            echo "  $name | UID: $uid | $home | $status"
        fi
    done < /etc/passwd
    echo ""

    # Search the auth log for failed password attempts (reading it usually needs sudo)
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
    # Main menu: shows the list of reports and runs the one the user picks.
    # Keeps looping until the user chooses Exit.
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

        # Run the function that matches the user's choice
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

# Start the program
main_menu
