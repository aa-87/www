#!/usr/bin/env bash
set -Eeuo pipefail
trap 'echo "FAIL: utility smoke line $LINENO: $BASH_COMMAND" >&2' ERR
base="${1:-http://127.0.0.1:9080}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl() { sleep 0.08; printf 'Checking %s\n' "${@: -1}" >&2; command curl "$@"; }
curl -fsS --max-time 10 "$base/" > "$tmp/home"
# Standalone utility library and terminal transcripts.
grep -Fq '</html>' "$tmp/home"
grep -Fq 'id="standalone-utilities"' "$tmp/home"
grep -Fq 'class="nav-utilities" href="/utilities">Utilities' "$tmp/home"
curl -fsS --max-time 10 "$base/utilities" > "$tmp/utilities"
grep -Fq '</html>' "$tmp/utilities"
grep -Fq 'id="utility-setup"' "$tmp/utilities"
for slug in miotpl miotpl-advanced json sha256 sha1 base64url forms helpers; do
  grep -Fq "href=\"/utilities/$slug\"" "$tmp/utilities"
  curl -fsS --max-time 10 "$base/utilities/$slug" > "$tmp/page"
  grep -Fq '</html>' "$tmp/page"
  grep -Fq 'id="dependencies"' "$tmp/page"
  grep -Fq 'id="signature"' "$tmp/page"
  grep -Fq 'id="limitations"' "$tmp/page"
  grep -Fq 'Expected output' "$tmp/page"
  grep -Fq "rel=\"canonical\" href=\"https://mumps.io/utilities/$slug\"" "$tmp/page"
done
curl -fsS --max-time 10 "$base/utilities/sha256" > "$tmp/page"
grep -Fq 'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad' "$tmp/page"
curl -fsS --max-time 10 "$base/utilities/miotpl" > "$tmp/page"
grep -Fq '&#123;&#123;name&#125;&#125;' "$tmp/page"
status=$(curl -sS --max-time 10 -o "$tmp/body" -w '%{http_code}' "$base/utilities/unknown")
test "$status" = 404
grep -Fxq 'Utility page not found' "$tmp/body"
echo 'Standalone utility HTTP checks passed'
