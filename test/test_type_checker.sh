#!/bin/bash

normalize() {
  awk '
    /https:\/\/github\.com\/sorbet\/sorbet\/tree\/[0-9a-f]+\/rbi\/[^#]+#L[0-9]+: Defined here/ {
      sub(/tree\/[0-9a-f]+\/rbi\//, "tree/<sha>/rbi/")
      sub(/#L[0-9]+: Defined here$/, "#L<line>: Defined here")
      in_sorbet_rbi = 2
      print
      next
    }
    in_sorbet_rbi == 2 {
      sub(/^[[:space:]]*[0-9]+ \|/, "    <line> |")
      in_sorbet_rbi = 1
      print
      next
    }
    in_sorbet_rbi == 1 {
      sub(/^[[:space:]]+\^/, "             ^")
      in_sorbet_rbi = 0
      print
      next
    }
    /^[[:space:]]*\.\/lib\/typed\/[a-z_]+\.rb:[0-9]+:/ {
      sub(/\.rb:[0-9]+:/, ".rb:<line>:")
      in_lib = 2
      print
      next
    }
    in_lib == 2 {
      match($0, /^[[:space:]]*[0-9]+ \|/)
      prefix_length = RLENGTH
      sub(/^[[:space:]]*[0-9]+ \|/, "    <line> |")
      in_lib = 1
      print
      next
    }
    in_lib == 1 {
      match($0, /^[[:space:]]*\^/)
      column = RLENGTH - 1 - prefix_length
      sub(/^[[:space:]]*\^/, sprintf("%*s^", 12 + column, ""))
      in_lib = 0
      print
      next
    }
    { print }
  '
}

set -euo pipefail
fail=0
temporary_directory=$(mktemp -d)
trap 'rm -rf "$temporary_directory"' EXIT

for file in test/test_data/*.rb; do
  filename=$(basename "$file" .rb)
  expected="test/test_data/$filename.out"
  if [[ ! -r "$expected" ]]; then
    printf 'Missing or unreadable snapshot: %s\n' "$expected" >&2
    exit 1
  fi

  raw_output="$temporary_directory/$filename.raw"
  actual_output="$temporary_directory/$filename.actual"
  expected_output="$temporary_directory/$filename.expected"
  if ! bundle exec srb tc --no-error-count --file "$file" >"$raw_output" 2>&1; then
    :
  fi
  normalize < "$raw_output" > "$actual_output"
  normalize < "$expected" > "$expected_output"
  if ! diff -u "$actual_output" "$expected_output"; then
    fail=1
  fi
done

exit "$fail"
