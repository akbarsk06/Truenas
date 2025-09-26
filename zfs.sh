zfs list -Hp | awk -F'\t' '
    function human(x) {  # Move function to the top
        if (x > 1099511627776) return sprintf("%.2fT", x/1099511627776);
        else if (x > 1073741824) return sprintf("%.2fG", x/1073741824);
        else if (x > 1048576) return sprintf("%.2fM", x/1048576);
        else if (x > 1024) return sprintf("%.2fK", x/1024);
        else return sprintf("%dB", x);
    }

    BEGIN { print "NAME,USED,AVAIL,%USED" }

    # Exclude datasets containing ".system" OR any dataset under "boot-pool"
    $1 !~ /\.system/ && $1 !~ /^boot-pool/ {
        name = $1;               # Start with the first field as the dataset name
        used = $(NF-3) + 0;      # Used space (always 3rd last field)
        avail = $(NF-2) + 0;     # Available space (always 2nd last field)
        total = used + avail;

        # Handle division by zero
        percent = (total > 0) ? (used / total) * 100 : 0;

        # Print with dataset name enclosed in double quotes
        printf "\"%s\",\"%s\",\"%s\",\"%.2f%%\"\n", name, human(used), human(avail), percent;
    }
' > /root/zfs/$(ifconfig | awk '/inet / && $2 ~ /^192\.168\./ {print $2; exit}' | tr -d '\n')-$(date +%Y-%m-%d).csv
