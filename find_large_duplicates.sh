#!/usr/bin/env bash

# Display help message
show_help() {
    cat << EOF
Usage: find_large_duplicates.sh [OPTIONS] [SEARCH_DIR] [MIN_SIZE]

Find and display duplicate files above a specified size threshold.

Options:
  -h, --help    Display this help message and exit
  -c, --checksum Include MD5 checksums in output (slower for large files)

Arguments:
  SEARCH_DIR    Directory to search in (default: current directory)
  MIN_SIZE      Minimum file size to consider in find format (default: +10G)
                Examples: +10G, +5G, +1G, +500M, +100M, +1M

Examples:
  find_large_duplicates.sh
  find_large_duplicates.sh /mnt/data +5G
  find_large_duplicates.sh ~ +1G
  find_large_duplicates.sh -c /var +100M
  find_large_duplicates.sh --checksum /mnt/data

EOF
}

# Parse options
CALCULATE_CHECKSUM=false

while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            exit 0
            ;;
        -c|--checksum)
            CALCULATE_CHECKSUM=true
            shift
            ;;
        *)
            break
            ;;
    esac
done

SEARCH_DIR="${1:-.}"
MIN_SIZE="${2:-+10G}"
TOP_N=5

find "$SEARCH_DIR" -type f -size "$MIN_SIZE" -printf "%s|%f|%p\n" 2>/dev/null \
| sort -t'|' -k1,1nr \
| while IFS='|' read -r size name path; do
    if [[ "$CALCULATE_CHECKSUM" == true ]]; then
        md5=$(md5sum "$path" 2>/dev/null | awk '{print $1}')
    else
        md5=""
    fi
    echo "$size|$name|$md5|$path"
done \
| awk -F'|' -v calc_checksum="$CALCULATE_CHECKSUM" '
{
    key = $1 "|" $2
    if (calc_checksum == "true") {
        paths[key] = paths[key] "\n    " $4 " [MD5: " $3 "]"
    } else {
        paths[key] = paths[key] "\n    " $4
    }
    count[key]++
    size[key] = $1
    name[key] = $2
}
END {
    n = 0
    for (k in count) {
        if (count[k] > 1) {
            keys[++n] = k
        }
    }

    # sort keys by size (simple selection sort, small N)
    for (i = 1; i <= n && i <= '"$TOP_N"'; i++) {
        max = i
        for (j = i + 1; j <= n; j++) {
            if (size[keys[j]] > size[keys[max]]) {
                max = j
            }
        }
        tmp = keys[i]; keys[i] = keys[max]; keys[max] = tmp
    }

    for (i = 1; i <= n && i <= '"$TOP_N"'; i++) {
        k = keys[i]
        printf "\n=== Duplicate File ===\n"
        printf "Size: %.2f GB\n", size[k]/1024/1024/1024
        printf "Filename: %s\n", name[k]
        printf "Paths:%s\n", paths[k]
    }
}'
