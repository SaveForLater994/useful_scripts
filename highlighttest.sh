#!/bin/bash
file="$1"

mapfile -t lines < <(grep -n '//TEST' "$file" | cut -d: -f1)

for ((i=0; i<${#lines[@]}; i+=2)); do
    start=${lines[i]}
    end=${lines[i+1]}
    sed -i "${start},${end}s/\$/\/\//" "$file"
done

for ((i=0; i<${#lines[@]}; i+=2)); do
    start=${lines[i]}
    end=${lines[i+1]}
    [[ -z "$end" ]] && break

    awk -v s="$start" -v e="$end" '
        NR > s && NR < e {
            n = 100 - length($0)
            if (n > 0) {
                line = $0
                for (k = 0; k < n; k++) line = line "#"
                print line
                next
            }
        }
        { print }
    ' "$file" > "$file.tmp" && mv "$file.tmp" "$file"
done
