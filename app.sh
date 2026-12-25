#!/usr/bin/env bash
set -euo pipefail
filter=0
if [[ $# -eq 2 && $1 == --conflicts ]]; then
  filter=1
  shift
fi
if [[ $# -ne 1 || ! -f $1 || ! -r $1 ]]; then
  printf '%s\n' 'Usage: bash app.sh readable-parts.tsv' >&2
  exit 2
fi

LC_ALL=C awk -v filter="$filter" -F '\t' '
  function reject(message) {
    printf "Row %d: %s\n", NR, message > "/dev/stderr"
    invalid = 1
    exit 2
  }
  function clean(word) {
    sub(/^ +/, "", word)
    sub(/ +$/, "", word)
    gsub(/ +/, " ", word)
    return tolower(word)
  }
  function dimension(value) {
    return value ~ /^[0-9]+([.][0-9][0-9]?[0-9]?)?$/ && value+0 > 0 && value+0 <= 10000
  }
  { sub(/\r$/, "") }
  NR == 1 {
    if ($0 != "part\ttype\tfinish\tdiameter_mm\tlength_mm") reject("expected the hardware TSV header")
    next
  }
  {
    if (NF != 5 || $1 !~ /^[A-Za-z0-9][A-Za-z0-9_-]*$/ || length($1) > 40 ||
        clean($2) !~ /^[a-z0-9][a-z0-9 _-]*$/ || clean($3) !~ /^[a-z0-9][a-z0-9 _-]*$/ ||
        !dimension($4) || !dimension($5)) reject("invalid part number, descriptor, or dimensions")
    id = toupper($1)
    kind = clean($2)
    finish = clean($3)
    diameter = sprintf("%.3f", $4+0)
    length_mm = sprintf("%.3f", $5+0)
    key = id SUBSEP kind SUBSEP finish SUBSEP diameter SUBSEP length_mm
    if (!(key in copies)) {
      order[++rows] = key
      variants[id]++
      ids[key] = id
      details[key] = kind "\t" finish "\t" diameter "\t" length_mm
    }
    copies[key]++
  }
  END {
    if (invalid) exit 2
    if (!NR) reject("missing TSV header")
    print "part\ttype\tfinish\tdiameter_mm\tlength_mm\trecords\tstatus"
    for (i = 1; i <= rows; i++) {
      key = order[i]
      id = ids[key]
      status = variants[id] > 1 ? "conflicting-part" : copies[key] > 1 ? "merged-repeat" : "unique"
      if (filter && variants[id] < 2) continue
      printf "%s\t%s\t%d\t%s\n", id, details[key], copies[key], status
    }
  }
' < "$1"
