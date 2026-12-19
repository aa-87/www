#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
root=$PWD
pin=89eddb3a664b3e3e8f6f957beb4a71d4b0511555
mkdir -p test-results
python3 scripts/audit.py | tee test-results/audit.log
python3 scripts/build-utilities.py --check
python3 scripts/build-learn.py --check
python3 scripts/build-seo.py --check
bash -n scripts/smoke.sh scripts/smoke-utilities.sh
python3 -m py_compile scripts/audit.py scripts/benchmark.py
for js in public/*.js; do node --check "$js"; done
work=$(mktemp -d "${TMPDIR:-/tmp}/mioweb-ci.XXXXXXXX")
pid=
cleanup() {
  if [[ -n "$pid" ]]; then
    yottadb -run stop^MIO >>"$root/test-results/server.log" 2>&1 || true
    kill "$pid" 2>/dev/null || true
    wait "$pid" 2>/dev/null || true
  fi
  rm -rf -- "$work"
}
trap cleanup EXIT
git clone --quiet https://github.com/aa-87/MIOWS.git "$work/upstream"
git -C "$work/upstream" checkout --quiet "$pin"
mkdir -p "$work/site/routines" "$work/site/tmp"
cp "$root"/routines/*.m "$work/site/routines/"
cp "$work"/upstream/routines/*.m "$work/site/routines/"
cp -R "$root"/templates "$root"/public "$root"/content "$root"/scripts "$root"/llms.txt "$root"/llms-full.txt "$work/site/"
cd "$work/site"
set +u
unset ydb_gbldir gtmgbldir ydb_routines gtmroutines ydb_tmp gtm_tmp MIO_API_KEY MIO_LAB_WS_ORIGIN MIO_PLAYGROUND_WS_ORIGIN MWS_CONF
export ydb_dir="$work/ydb"
source "${YDB_ENV_SET:-/opt/yottadb/current/ydb_env_set}"
set -u
[[ "${ydb_gbldir:-}" == "$work/"* ]] || { echo "Refusing non-isolated database"; exit 2; }
export ydb_routines="$work/site/routines ${ydb_routines:-}"
export gtmroutines="$ydb_routines"
MIO_LEARNING_DATABASE=YES node "$root/scripts/test-learn-native.cjs" | tee "$root/test-results/learn-native.log"
yottadb -version
printf 'Character mode: %s\n' "${ydb_chset:-M}"
: > "$root/test-results/compile.log"
for src in "$work/site/routines/"*.m; do
  (cd "$work/site/routines" && "$ydb_dist/mumps" "$src") >>"$root/test-results/compile.log" 2>&1 || { cat "$root/test-results/compile.log"; exit 1; }
done
if grep -E '%(YDB|GTM)-[EF]-' "$root/test-results/compile.log"; then exit 1; fi
# Validate examples directly before initialization or starting any listener.
yottadb -run MIOWEBUT >"$root/test-results/utilities.log" 2>&1 || { cat "$root/test-results/utilities.log"; exit 1; }
cat "$root/test-results/utilities.log"
if grep -Ei 'FAIL:|%(YDB|GTM)-[EF]-|MUMPS error' "$root/test-results/utilities.log"; then exit 1; fi
grep -Fxq 'MIOWEBUT complete' "$root/test-results/utilities.log"
yottadb -run MIOWEBT >"$root/test-results/native.log" 2>&1 || { cat "$root/test-results/native.log"; exit 1; }
cat "$root/test-results/native.log"
if grep -Ei 'FAIL:|%(YDB|GTM)-[EF]-|MUMPS error' "$root/test-results/native.log"; then exit 1; fi
grep -Fxq 'MIOWEBT complete' "$root/test-results/native.log"
export MIO_PLAYGROUND_WS_ORIGIN=http://127.0.0.1:9080
yottadb -run serve^MIOWEB >"$root/test-results/server.log" 2>&1 &
pid=$!
for attempt in $(seq 1 30); do
  if curl -fsS --max-time 2 http://127.0.0.1:9080/ >/dev/null; then break; fi
  kill -0 "$pid" || { cat "$root/test-results/server.log"; exit 1; }
  sleep 1
done
curl -fsS --max-time 5 http://127.0.0.1:9080/ >/dev/null
python3 scripts/test-playground.py | tee "$root/test-results/playground-http.log"
# Rate limits are part of the server; pace full-site checks with a conservative pause.
bash scripts/smoke-utilities.sh 2>&1 | tee "$root/test-results/utilities-http.log"
python3 scripts/audit.py --live | tee "$root/test-results/live-audit.log"
MIO_UTILITIES_CHECKED=1 bash scripts/smoke.sh 2>&1 | tee "$root/test-results/smoke.log"
echo "PASS: portal release checks"
