#!/usr/bin/env bash
# Checks that every page of the site loads the GoatCounter visit counter
# exactly once, inside <body>, pointed at this site's GoatCounter account.
# Run from anywhere: bash tests/check-goatcounter.sh
set -u
cd "$(dirname "$0")/.."

endpoint='data-goatcounter="https://sonicjoy-solutions.goatcounter.com/count"'
loader='src="//gc.zgo.at/count.js"'
fail=0

pages=$(git ls-files '*.html')
[ -n "$pages" ] || { echo "FAIL: no pages found"; exit 1; }

for page in $pages; do
  n_endpoint=$(grep -o -F "$endpoint" "$page" | wc -l)
  n_loader=$(grep -o -F "$loader" "$page" | wc -l)
  n_any=$(grep -o -i 'goatcounter\.com' "$page" | wc -l)

  if [ "$n_endpoint" -ne 1 ] || [ "$n_loader" -ne 1 ]; then
    echo "FAIL: $page: expected one counter tag, found endpoint x$n_endpoint, loader x$n_loader"
    fail=1
    continue
  fi
  if [ "$n_any" -ne 1 ]; then
    echo "FAIL: $page: $n_any GoatCounter addresses, expected only this site's"
    fail=1
  fi

  tag_line=$(grep -n -F "$endpoint" "$page" | cut -d: -f1)
  if ! grep -n -F "$endpoint" "$page" | grep -q -F "$loader"; then
    echo "FAIL: $page: endpoint and loader are not on the same tag"
    fail=1
  fi
  body_open=$(grep -n -i '<body' "$page" | head -1 | cut -d: -f1)
  body_close=$(grep -n -i '</body>' "$page" | head -1 | cut -d: -f1)
  if [ "$tag_line" -le "$body_open" ] || [ "$tag_line" -ge "$body_close" ]; then
    echo "FAIL: $page: counter tag on line $tag_line is outside <body> (lines $body_open-$body_close)"
    fail=1
  fi
done

[ "$fail" -eq 0 ] && echo "PASS: counter tag present once in: $(echo $pages)"
exit "$fail"
