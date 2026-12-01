#!/bin/bash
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
