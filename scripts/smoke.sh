#!/usr/bin/env bash
set -euo pipefail
base="${1:-http://127.0.0.1:9080}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
for route in / /start /guide /examples /about /docs/getting-started /docs/api /docs/routing /docs/request /docs/response /docs/miotpl /docs/template-context /docs/architecture /docs/compatibility /docs/testing /docs/deployment /docs/api-stability /docs/recipes /docs/llm-guide /docs/prompts /docs/mioauth-key-model; do
  curl --fail --silent --show-error --max-time 10 "$base$route" > "$tmp/page"
  grep -Fq 'MUMPS.IO' "$tmp/page"
  grep -Fq 'id="main"' "$tmp/page"
  grep -Fq '</html>' "$tmp/page"
  if grep -Fq '{{> head}}' "$tmp/page"; then exit 1; fi
done
for asset in site.css theme.js docs.js mark.svg architecture.svg; do
  curl --fail --silent --show-error --max-time 10 "$base/public/$asset" > "$tmp/asset"
  test -s "$tmp/asset"
done
for path in /not-a-portal-route /public/../routines/MIOWEB.m; do
  status=$(curl --path-as-is --silent --show-error --max-time 10 -o "$tmp/body" -w '%{http_code}' "$base$path")
  case "$status" in 400|403|404) ;; *) echo "Unexpected $status for $path"; exit 1;; esac
done
curl -fsS --max-time 10 "$base/search?q=MIOTPL" > "$tmp/search"
grep -Fq 'Matching documents' "$tmp/search"
grep -Fq '/docs/miotpl' "$tmp/search"
curl -fsS --max-time 10 "$base/search?q=zzzznomatch987654" | grep -F 'No matching documents.' >/dev/null
status=$(curl -sS --max-time 10 -o "$tmp/body" -w '%{http_code}' "$base/docs/not-a-doc")
test "$status" = 404
echo 'Portal HTTP smoke checks passed'
