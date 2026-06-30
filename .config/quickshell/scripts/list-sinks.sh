#!/usr/bin/env bash
# Output: id|name|default  (one line per audio sink)
wpctl status 2>/dev/null | awk '
    /Sinks:/ { in_sinks=1; next }
    in_sinks && /Sources:/ { exit }
    in_sinks && /[0-9]+\./ {
        is_default = ($0 ~ /\*/) ? "true" : "false"
        match($0, /[0-9]+\./)
        id = substr($0, RSTART, RLENGTH-1)
        sub(/.*[0-9]+\. /, "")
        sub(/[ \t]*\[vol:.*$/, "")
        gsub(/^[ \t]+|[ \t]+$/, "")
        print id "|" $0 "|" is_default
    }
'
