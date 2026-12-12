#!/usr/bin/env bash
set -euo pipefail
base="${1:-http://127.0.0.1:9080}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for route in / /start /guide /examples /about; do
  curl --fail --silent --show-error --max-time 10 "$base$route" > "$tmp/page"
  grep -Fq 'MUMPS.IO' "$tmp/page"
  grep -Fq 'id="main"' "$tmp/page"
  grep -Fq '</html>' "$tmp/page"
  if grep -Fq '{{> head}}' "$tmp/page"; then exit 1; fi
done
for asset in site.css theme.js mark.svg architecture.svg; do
  curl --fail --silent --show-error --max-time 10 "$base/public/$asset" > "$tmp/asset"
  test -s "$tmp/asset"
done
for path in /not-a-portal-route /public/../routines/MIOWEB.m; do
  status=$(curl --path-as-is --silent --show-error --max-time 10 -o "$tmp/body" -w '%{http_code}' "$base$path")
  case "$status" in 400|403|404) ;; *) echo "Unexpected $status for $path"; exit 1;; esac
done
echo 'Portal HTTP smoke checks passed'
