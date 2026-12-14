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
curl -fsS --max-time 10 "$base/reference" > "$tmp/api"
test "$(grep -o 'class="ref-result"' "$tmp/api" | wc -l)" -eq 35
for slug in mio-entry mio-start mio-serve mio-stop mio-bootconf mio-initx mio-get mio-post mio-put mio-patch mio-delete mio-head mio-ws mio-route mio-param mio-query mio-header mio-body mio-text mio-html mio-json mio-redirect mio-render miotpl-render miotpl-renderany miotpl-renderpage miotpl-renderlayout miotpl-start miotpl-precompile miohttp-bodyopen miohttp-bodynext miohttp-bodylen mioroute-match miofnc-decodeform miows-sendtext; do
  curl -fsS --max-time 10 "$base/reference/$slug" > "$tmp/page"
  grep -Fq 'id="signature"' "$tmp/page"
  grep -Fq 'id="parameters"' "$tmp/page"
  grep -Fq 'id="returns"' "$tmp/page"
  grep -Fq 'id="example"' "$tmp/page"
  grep -Fq '89eddb3a664b3e3e8f6f957beb4a71d4b0511555' "$tmp/page"
done
curl -fsS --max-time 10 "$base/reference/contracts" > "$tmp/page"
grep -Fq 'id="arrays"' "$tmp/page"
curl -fsS --max-time 10 "$base/reference?q=render%5Emiotpl" > "$tmp/api"
grep -Fq 'class="ref-result" href="/reference/miotpl-render"' "$tmp/api"
curl -fsS --max-time 10 "$base/reference?q=zzzznomatch987654" | grep -F 'No matching entry points.' >/dev/null
curl -fsS --max-time 10 --get --data-urlencode 'q=$BOOM^BAD' "$base/reference" > "$tmp/api"
if grep -Fq 'BOOM^BAD' "$tmp/api"; then exit 1; fi
status=$(curl -sS --max-time 10 -o "$tmp/body" -w '%{http_code}' "$base/reference/not-a-label")
test "$status" = 404
# Homepage reference discovery: verify feature, hero and global navigation.
curl -fsS --max-time 10 "$base/" > "$tmp/home"
grep -Fq 'id="api-reference"' "$tmp/home"
grep -Fq 'class="primary" href="/reference">API reference' "$tmp/home"
grep -Fq 'class="nav-reference" href="/reference">API Reference' "$tmp/home"
grep -Fq 'action="/reference" method="get"' "$tmp/home"
grep -Fq 'id="home-api-q" name="q"' "$tmp/home"
grep -Fq 'href="/reference/mio-get"' "$tmp/home"
grep -Fq 'href="/reference/mio-render"' "$tmp/home"
grep -Fq 'href="/reference/miotpl-render"' "$tmp/home"
grep -Fq 'href="/reference/mio-body"' "$tmp/home"
grep -Fq 'href="/reference/mio-initx"' "$tmp/home"
grep -Fq 'href="/reference/miows-sendtext"' "$tmp/home"
grep -Fq 'href="/reference/contracts"' "$tmp/home"
grep -Fq 'href="/lab"' "$tmp/home"
curl -fsS --max-time 10 "$base/lab" > "$tmp/lab"
for panel in template route http tree json ws lifecycle; do
  grep -Fq "id=\"lab-$panel\"" "$tmp/lab"
done
curl -fsS --max-time 10 "$base/public/lab.js" > "$tmp/lab-js"
test -s "$tmp/lab-js"
curl -fsS --max-time 10 "$base/lab/run?demo=template&case=variable" | grep -F 'Hello, M Developer!' >/dev/null
curl -fsS --max-time 10 "$base/lab/run?demo=template&case=escape" | grep -F '&lt;b&gt;' >/dev/null
curl -fsS --max-time 10 "$base/lab/run?demo=route&case=literal" | grep -F 'Pattern: /lab/sample/users/me' >/dev/null
curl -fsS --max-time 10 "$base/lab/run?demo=route&case=wildcard" | grep -F 'Pattern: /lab/sample/*rest' >/dev/null
curl -fsS --max-time 10 "$base/lab/run?demo=tree&case=both" | grep -F ' = 11' >/dev/null
curl -fsS --max-time 10 "$base/lab/run?demo=json&case=nested" | grep -F 'Alex' >/dev/null
curl -fsS --max-time 10 "$base/lab/run?demo=ws&case=status" | grep -E '^(enabled|disabled)
 >/dev/null
for pair in ok:200 missing:404 invalid:400; do
  status=$(curl -sS --max-time 10 -o "$tmp/body" -w '%{http_code}' "$base/lab/run?demo=http&case=${pair%:*}")
  test "$status" = "${pair#*:}"
done
status=$(curl -sS --max-time 10 --get --data-urlencode 'demo=template' --data-urlencode 'case=$UNTRUSTED^BAD' -o "$tmp/body" -w '%{http_code}' "$base/lab/run")
test "$status" = 400
grep -Fxq 'Unknown laboratory case' "$tmp/body"
echo 'Portal HTTP smoke checks passed'
