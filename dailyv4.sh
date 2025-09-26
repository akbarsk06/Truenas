#!/bin/bash

# Fetch ZFS storage usage details
total_used=$(zfs list -Hp -o used Datacenter)
total_avail=$(zfs list -Hp -o available Datacenter)

# Convert bytes to human-readable format
human() {
    if [ "$1" -ge 1099511627776 ]; then printf "%.2fT" "$(bc -l <<< "$1/1099511627776")"
    elif [ "$1" -ge 1073741824 ]; then printf "%.2fG" "$(bc -l <<< "$1/1073741824")"
    elif [ "$1" -ge 1048576 ]; then printf "%.2fM" "$(bc -l <<< "$1/1048576")"
    elif [ "$1" -ge 1024 ]; then printf "%.2fK" "$(bc -l <<< "$1/1024")"
    else printf "%dB" "$1"
    fi
}

# Compute percentage usage
total_percent=$(bc -l <<< "scale=2; ($total_used / ($total_used + $total_avail)) * 100")

# Format the summary line
summary="Storage is currently utilizing $(human "$total_used") of storage, with only $(human "$total_avail") available, making it $total_percent% full."
report="Please find the attached file for detail report"  

# Construct the email body
email_body="Dear Team,

Below is the latest storage utilization report for 192.168.0.36:

$summary

$report

Regards,
System Admin"

# Send the email with formatting
echo -e "$email_body" | mutt -s "192.168.0.36 - Storage Report" \
    -e "set from='MUM STORAGE REPORT <storage.alert@1point1.in>'" \
    -a /root/zfs/$(ifconfig | awk '/inet / && $2 ~ /^192\.168\./ {print $2; exit}' | tr -d '\n')-$(date +%Y-%m-%d).csv \
    -c "dialer.tech@1point1.com" \
    -- "wasim.ansari@1point1.com, sunil.nachare@1point1.com, systemadmin@1point1.com, zakir.shaikh@1point1.com"

