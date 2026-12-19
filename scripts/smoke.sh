#!/usr/bin/env bash
set -Eeuo pipefail
trap 'echo "FAIL: smoke line $LINENO: $BASH_COMMAND" >&2' ERR
base="${1:-http://127.0.0.1:9080}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Pace sequential integration checks under the default listener rate limit.
curl() { sleep 0.08; printf 'Checking %s\n' "${@: -1}" >&2; command curl "$@"; }
for route in / /developers /learn /miows /playground /start /guide /examples /about /docs/getting-started /docs/api /docs/routing /docs/request /docs/response /docs/miotpl /docs/template-context /docs/architecture /docs/compatibility /docs/testing /docs/deployment /docs/api-stability /docs/recipes /docs/llm-guide /docs/prompts /docs/mioauth-key-model; do
  curl --fail --silent --show-error --max-time 10 "$base$route" > "$tmp/page"
  grep -Fq 'MUMPS.IO' "$tmp/page"
  grep -Fq 'id="main"' "$tmp/page"
  grep -Fq '</html>' "$tmp/page"
  if grep -Fq '{{> head}}' "$tmp/page"; then exit 1; fi
done
curl -fsS --max-time 10 "$base/" > "$tmp/home"
grep -Fq 'class="nav-learn" href="/learn">Learn MUMPS' "$tmp/home"
grep -Fq 'class="nav-developers" href="/developers">For Developers' "$tmp/home"
grep -Fq 'id="mumps-developers"' "$tmp/home"
grep -Fq 'id="miows-web-server"' "$tmp/home"
grep -Fq 'href="/miows">Explore MIOWS' "$tmp/home"
curl -fsS --max-time 10 "$base/miows" > "$tmp/miows"
grep -Fq '<h1>MIOWS: the native M web server.</h1>' "$tmp/miows"
grep -Fq 'href="https://mumps.io/miows"' "$tmp/miows"
grep -Fq 'href="https://github.com/aa-87/MIOWS"' "$tmp/miows"
if grep -Fq 'class="nav-build"' "$tmp/home"; then exit 1; fi
curl -fsS --max-time 10 "$base/developers" > "$tmp/developers"
grep -Fq 'id="intermediate-title"' "$tmp/developers"
grep -Fq 'id="advanced-title"' "$tmp/developers"
for slug in miows start guide academy lab examples reference; do
  grep -Fq "href=\"/$slug\"" "$tmp/developers"
done
for asset in site.css theme.js docs.js shell.js mark.svg architecture.svg; do
  curl --fail --silent --show-error --max-time 10 "$base/public/$asset" > "$tmp/asset"
  test -s "$tmp/asset"
done
# The header revision must be served through both cached and fresh asset URLs.
for asset in site.css shell.js docs.js; do
  curl -fsS --max-time 10 "$base/public/$asset" > "$tmp/asset-original"
  revision=playground-2
  curl -fsS --max-time 10 "$base/public/$asset?v=$revision" > "$tmp/asset-versioned"
  cmp "$tmp/asset-original" "$tmp/asset-versioned"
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
curl -fsS --max-time 10 "$base/lab/run?demo=ws&case=status" | grep -Exq "enabled|disabled"
for pair in ok:200 missing:404 invalid:400; do
  status=$(curl -sS --max-time 10 -o "$tmp/body" -w '%{http_code}' "$base/lab/run?demo=http&case=${pair%:*}")
  test "$status" = "${pair#*:}"
done
status=$(curl -sS --max-time 10 --get --data-urlencode 'demo=template' --data-urlencode 'case=$UNTRUSTED^BAD' -o "$tmp/body" -w '%{http_code}' "$base/lab/run")
test "$status" = 400
grep -Fxq 'Unknown laboratory case' "$tmp/body"
grep -Fq 'id="application-showcase"' "$tmp/home"
curl -fsS --max-time 10 "$base/examples" > "$tmp/showcase"
grep -Fq '/public/downloads/miows-starter.zip' "$tmp/showcase"
for slug in hello rest blog contacts realtime secure starter mioos pocket-transfer; do
  curl -fsS --max-time 10 "$base/examples/$slug" > "$tmp/page"
  grep -Fq 'id="main"' "$tmp/page"
done
curl -fsS --max-time 10 "$base/examples/live/hello" | grep -F 'Hello from MUMPS!' >/dev/null
curl -fsS --max-time 10 "$base/examples/live/rest" | grep -F 'Notebook' >/dev/null
curl -fsS --max-time 10 "$base/examples/live/blog" > "$tmp/blog"
grep -Fq 'MUMPS on the web' "$tmp/blog"
grep -Fq 'Templates and business logic' "$tmp/blog"
curl -fsS --max-time 10 "$base/examples/live/blog?post=2" | grep -F 'A trusted context array' >/dev/null
curl -fsS --max-time 10 "$base/examples/live/contacts?team=engineering" > "$tmp/contacts"
grep -Fq 'Alex Rowan' "$tmp/contacts"
if grep -Fq 'Sam Vale' "$tmp/contacts"; then exit 1; fi
curl -fsS --max-time 10 "$base/examples/live/contacts?page=2" | grep -F 'Taylor Ash' >/dev/null
for pair in 'examples/unknown:404' 'examples/live/secure:404' 'examples/live/blog?post=3:404' 'examples/live/contacts?team=unknown:400'; do
  status=$(curl -sS --max-time 10 -o "$tmp/body" -w '%{http_code}' "$base/${pair%:*}")
  test "$status" = "${pair##*:}"
done
# A real ZIP contains non-UTF-8 bytes; test the original archive and metadata,
# not a text fixture, and retain the same 10-second network deadline.
starter="$base/public/downloads/miows-starter.zip"
curl -fsS --max-time 10 -D "$tmp/zip.headers" "$starter" > "$tmp/starter.zip"
cmp "$tmp/starter.zip" public/downloads/miows-starter.zip
if command -v unzip >/dev/null 2>&1; then unzip -tq "$tmp/starter.zip"; fi
size=$(wc -c < public/downloads/miows-starter.zip | tr -d '[:space:]')
tr -d '\r' < "$tmp/zip.headers" > "$tmp/zip.headers.txt"
grep -Eix 'Content-Type: application/zip' "$tmp/zip.headers.txt"
grep -Eix "Content-Length: $size" "$tmp/zip.headers.txt"
etag=$(sed -n 's/^[Ee][Tt][Aa][Gg]: //p' "$tmp/zip.headers.txt")
test -n "$etag"
curl -fsSI --max-time 10 "$starter" | tr -d '\r' > "$tmp/zip.head"
grep -Eix "Content-Length: $size" "$tmp/zip.head"
status=$(curl -fsS --max-time 10 -H 'Range: bytes=0-31' -D "$tmp/zip.range.headers" -o "$tmp/zip.range" -w '%{http_code}' "$starter")
test "$status" = 206
tr -d '\r' < "$tmp/zip.range.headers" | grep -Eix "Content-Range: bytes 0-31/$size"
head -c 32 public/downloads/miows-starter.zip | cmp - "$tmp/zip.range"
status=$(curl -fsS --max-time 10 -H "If-None-Match: $etag" -o "$tmp/zip.304" -w '%{http_code}' "$starter")
test "$status" = 304
test ! -s "$tmp/zip.304"
grep -Fq 'id="developer-academy"' "$tmp/home"
curl -fsS --max-time 10 "$base/academy" > "$tmp/academy"
test "$(grep -o 'data-lesson-link=' "$tmp/academy" | wc -l)" -eq 50
for module in foundations http-routing ssr data-apps realtime security internals production; do
  grep -Fq "id=\"module-$module\"" "$tmp/academy"
done
for slug in install startup configuration registration handler methods parameters precedence query headers body responses render interpolation escaping sections lists partials inheritance cache tree json forms crud pagination redirects upgrade message persistent counter limits client trust api-keys rbac jwt origins template-safety resource-limits error-disclosure lifecycle init trie streaming regression proxy static operations release capstone; do
  curl -fsS --max-time 10 "$base/academy/$slug" > "$tmp/lesson"
  grep -Fq "data-lesson=\"$slug\"" "$tmp/lesson"
  grep -Fq 'id="code"' "$tmp/lesson"
  grep -Fq 'id="exercise"' "$tmp/lesson"
  grep -Fq 'id="knowledge-check"' "$tmp/lesson"
  grep -Fq 'id="academy-complete"' "$tmp/lesson"
done
curl -fsS --max-time 10 "$base/public/academy.js" > "$tmp/academy-js"
test -s "$tmp/academy-js"
status=$(curl -sS --max-time 10 -o "$tmp/body" -w '%{http_code}' "$base/academy/not-a-lesson")
test "$status" = 404
grep -Fxq 'Lesson not found' "$tmp/body"
# Direct Playground discovery and versioned console.
grep -Fq 'class="nav-utilities" href="/utilities">Utilities</a><a class="nav-playground" href="/playground">Playground</a><a class="nav-engineering"' "$tmp/home"
curl -fsS --max-time 10 "$base/public/playground.js?v=2" > "$tmp/playground-js"
test -s "$tmp/playground-js"
# Engineering discovery: highlighted nav, hero and all eight resource shortcuts.
grep -Fq 'class="nav-engineering" href="/engineering">Engineering' "$tmp/home"
grep -Fq 'class="primary" href="/engineering">Engineering Center' "$tmp/home"
grep -Fq 'class="reference-feature engineering-feature" id="engineering-center"' "$tmp/home"
grep -Fq 'id="engineering-heading"' "$tmp/home"
grep -Fq 'href="https://github.com/aa-87/MIOWS/actions/runs/46293890534"' "$tmp/home"
for slug in tests compatibility performance security architecture releases llm readiness; do
  grep -Fq "href=\"/engineering/$slug\"" "$tmp/home"
done
# Ensure the feature occurs ahead of the academy and laboratory, once only.
test "$(grep -o 'id="engineering-center"' "$tmp/home" | wc -l)" -eq 1
eng_line=$(grep -nF 'id="engineering-center"' "$tmp/home" | cut -d: -f1)
academy_line=$(grep -nF 'id="developer-academy"' "$tmp/home" | cut -d: -f1)
test "$eng_line" -lt "$academy_line"
curl -fsS --max-time 10 "$base/engineering" > "$tmp/eng"
grep -Fq '46293890534' "$tmp/eng"
for slug in tests compatibility performance security architecture releases llm readiness; do
  curl -fsS --max-time 10 "$base/engineering/$slug" > "$tmp/page"
  grep -Fq '89eddb3' "$tmp/page"
  grep -Fq 'id="main"' "$tmp/page"
done
curl -fsS --max-time 10 "$base/engineering/tests" > "$tmp/eng-tests"
grep -Fq '141443385861' "$tmp/eng-tests"
grep -Fq '29 aggregate native suites' "$tmp/eng-tests"
curl -fsS --max-time 10 "$base/engineering/readiness" > "$tmp/checks"
test "$(grep -o 'data-readiness=' "$tmp/checks" | wc -l)" -eq 12
curl -fsS --max-time 10 "$base/public/engineering.js" > "$tmp/eng-js"
test -s "$tmp/eng-js"
status=$(curl -sS --max-time 10 -o "$tmp/body" -w '%{http_code}' "$base/engineering/unknown")
test "$status" = 404
grep -Fxq 'Engineering page not found' "$tmp/body"
grep -Fq 'rel="canonical" href="https://mumps.io/"' "$tmp/home"
grep -Fq 'property="og:title"' "$tmp/home"
grep -Fq 'Developer portal / 1.0' "$tmp/home"
curl -fsS --max-time 10 "$base/sitemap.xml" > "$tmp/sitemap"
test "$(grep -o '<loc>' "$tmp/sitemap" | wc -l)" -eq 192
curl -fsS --max-time 10 "$base/robots.txt" | grep -F 'Sitemap: https://mumps.io/sitemap.xml' >/dev/null
curl -fsS --max-time 10 "$base/llms.txt" | grep -F 'Website version: 1.0' >/dev/null
curl -fsS --max-time 10 "$base/llms-full.txt" | grep -F '/academy/capstone' >/dev/null
curl -fsS --max-time 10 "$base/privacy" | grep -F 'Privacy and local preferences' >/dev/null
if [[ "${MIO_UTILITIES_CHECKED:-0}" != 1 ]]; then bash scripts/smoke-utilities.sh "$base"; fi
echo 'Portal HTTP smoke checks passed'
