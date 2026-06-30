#!/usr/bin/env bash
# Output: ssid|signal|security|in_use  (deduplicated, sorted by signal desc)
nmcli -t -f SSID,SIGNAL,SECURITY,IN-USE device wifi list 2>/dev/null \
    | awk -F: '
        $1 != "" && !seen[$1]++ {
            inuse = ($4 == "*") ? "true" : "false"
            sec   = ($3 != "") ? $3 : "Open"
            printf "%s|%s|%s|%s\n", $1, $2, sec, inuse
        }
    ' \
    | sort -t'|' -k2 -rn
