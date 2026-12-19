# MUMPS.IO — developer portal

Version 1.0 (release implementation). A native MIOWS SSR website with a general M language curriculum, intermediate and advanced M resources, and a distinct product presence for the open-source MIOWS web server. Maintained by Ahmed Abdelrazek.

## Run locally

Use a dedicated, disposable YottaDB database and private network. Install YottaDB first. Do not expose port 9080 publicly: the listener binds by port, not interface.

```bash
git clone https://github.com/aa-87/www.git
cd www
mkdir -p vendor tmp
git clone https://github.com/aa-87/MIOWS.git vendor/MIOWS
git -C vendor/MIOWS checkout e2f3fb5900972ecb3b4fa38ae25ecac4933c0bdf
source /opt/yottadb/current/ydb_env_set
export ydb_routines="$PWD/routines $PWD/vendor/MIOWS/routines $ydb_routines"
yottadb -run serve^MIOWEB
```

Open http://127.0.0.1:9080/. Keep the working directory at the website root. The server dependency is pinned to the inspected upstream commit, which includes the binary-safe static download fix. Use that exact runtime revision; the reference and engineering documentation retain their original source/evidence pins.

From another terminal with the same database, working directory and routine path, run `yottadb -run stop^MIO` to signal listener shutdown. Verify child processes exit under your supervisor.

## Tests

With the server running: `bash scripts/smoke.sh`. With it stopped, in a disposable database: `yottadb -run MIOWEBT`. Check for FAIL messages and the completion marker; do not run native tests against production. Manually verify mobile navigation at 320px and 390px, desktop layout, keyboard navigation, theme persistence and no-JavaScript rendering. Tests have been supplied but not executed in the authoring environment.

## Architecture

MIOWEB registers fixed GET routes (plus optional laboratory WebSocket) via the trusted application hook. MIOTPL renders pages with shared head and footer partials. The static mount is /public, rooted in public. Search input is bounded and never inserted into template contexts; no visitor code execution, accounts, or third-party assets. Theme preference is local to the browser. The guide serves 16 local SSR documentation pages from the pinned upstream source. Original Markdown and MIT license are preserved in content/upstream. Generated templates encode literal Mustache braces and non-ASCII typography as HTML entities; this preserves browser output in both M and UTF-8 character modes with the pinned MIOTPL reader and HTTP byte-length behavior; native search uses a bounded case-insensitive phrase scan of a generated M catalog. No external search service or runtime is needed. The documentation is a curated snapshot; update the Markdown, templates and catalog together when refreshing the documentation snapshot. The runtime dependency may receive narrowly scoped verified fixes without changing historical source references.

For deployment, use a dedicated unprivileged account/database, firewall the native port and terminate TLS at a trusted reverse proxy. Review [upstream deployment guidance](https://github.com/aa-87/MIOWS/blob/main/docs/DEPLOYMENT.md). This foundation is not a production security audit.

## API reference (0.3)

Visit /reference for 35 individually documented entry points (23 MIO convenience API entries and 12 selected advanced helpers). Search by routine, label or capability, or browse /reference/contracts. The public-facing namespace deliberately avoids /api/ because MIOWS protects that prefix by default. Existing /docs/api remains the upstream guide.

MIOWEBA owns a fixed catalog and resolves only known slugs; search is a bounded, case-insensitive phrase scan and never sends the query into MIOTPL. Static entry templates preserve literal M examples, including Mustache braces, without evaluating visitor text. Each entry links to the exact pinned routine and source line. content/api-reference.json preserves the curated metadata used to build the pages and catalog. Update metadata, templates, tests and M catalog together on an upstream revision change. These are reviewed examples, not standalone executable tests. Advanced helper documentation does not imply a new stability promise.

Native tests render each entry and check catalog, lookup, search and route registration; HTTP smoke tests cover all reference URLs and basic negative cases. Clear only the website's MIOTPL cache after stopping the dedicated instance if old templates remain.

## Interactive laboratory (0.4)

Open /lab. Five native experiments call /lab/run using allowlisted demo and case identifiers: MIOTPL renders trusted preset templates, MIOROUTE matches fixed registered fixtures, HTTP returns real 200/400/404 responses, the tree inspector uses local synthetic arrays, and JSON uses the actual MIO response encoder. The seventh panel is a conceptual request lifecycle walkthrough. The sixth panel is an optional WebSocket one-shot test. Browser code displays output as text, not HTML. No arbitrary code, visitor templates, visitor-selected global names, external URLs or production data are accepted.

### Optional WebSocket

Disabled by default. For a private local test only, start with `MIO_LAB_WS_ORIGIN=http://127.0.0.1:9080 yottadb -run serve^MIOWEB` and open that exact origin. The server accepts only a fixed text command ping and returns a fixed response then closes. Enabling it sets the instance WebSocket idle timeout to 5 seconds, max frame/message bytes to 1024. Do not enable publicly without a TLS reverse proxy that rejects unauthorized Origin headers before upgrade, restricts connections and applies timeouts/rate limits; the native message-time check is not a handshake defense. These instance-wide limits may affect other WebSocket apps. No persistent user state is stored.

### Testing

Existing native and HTTP suites now exercise the lab. The optional WebSocket round trip requires a manual browser check with the explicitly enabled local instance. Inspect the seven panels on mobile and desktop. Stop the server and invalidate the dedicated MIOTPL cache when upgrading. Do not run tests on production data.

## Application showcase (0.5)

Visit /examples for six upstream walkthroughs, a starter and two related project showcases (MIOOS and Pocket Transfer). Four public read-only adaptations at /examples/live/:slug use fixed synthetic data: plain text, JSON, SSR blog and category/pagination contact views. No global records, uploads, credentials or public CRUD actions. Local-only upstream examples retain their original run/test instructions. Full source downloads point to the pinned upstream archive; the compact SSR starter ZIP is served from public/downloads and includes source, templates, tests, license, notices and an independent setup guide. Unpacked archive sources live in downloads/starter. The server is not bundled in that compact archive.

Native and HTTP regression tests cover all walkthroughs, fixed data, invalid inputs, route matching, static archive byte equality, Content-Length, byte ranges, conditional GET and optional unzip integrity. The two related project pages link to inspected pinned source, not hosted applications. The MIOOS project has separate server history; no shared runtime compatibility is implied.

## MIOWS Developer Academy (0.6)

Open /academy for 50 lessons across eight modules: foundations (5), HTTP and routing (7), SSR (8), data applications (6), real-time (6), authentication and security (8), internals (5), production deployment (5). The material targets existing M developers. Each lesson includes a focused explanation, annotated code fragment, practical exercise, self-check with revealed explanation, two companion links and previous/next navigation.

All lesson content is native MIOTPL SSR with fixed slugs resolved by MIOWEBE. No visitor input is passed to the lesson context or used to select arbitrary files. content/academy.json preserves the curriculum metadata. Keep it, the fixed M catalog, static lesson templates, client manifest and tests synchronized when editing the curriculum. The source examples are illustrative, not certified standalone programs.

Optional JavaScript records completion in localStorage (key mio-academy-progress-v1), with an explicit reset, module counts, next incomplete lesson and cross-tab refresh. No account, telemetry, server-side progress, certification, or arbitrary code execution. All lessons, exercises and answer explanations remain accessible without JavaScript. Storage failures fall back to page-local progress; switching browsers or clearing site data loses progress.

The native suite renders every lesson and verifies the catalog and routes. HTTP smoke tests visit all 50 lessons and check index, section markers and the 404 case. Manually check completion/undo, refresh, reset, cross-tab behavior, unavailable storage, keyboard navigation and mobile layout.

## Engineering center (0.7)

Open /engineering for eight sections: test evidence, compatibility, performance, security, architecture, releases, LLM development and production readiness. The evidence snapshot in content/engineering-evidence.json records the exact upstream revision and verified GitHub Actions run 46293890534 (seven successful jobs, November 29, 2026). The upstream job metadata was checked, not the individual logs replayed; this is not live website verification. The template gate requires the eight exact fixture counts (184 total). No broader protocol, platform or security certification is claimed.

The readiness checklist is a local, self-reported assessment (localStorage key mio-readiness-v1); no server-side state or certification. The benchmark client is development-only, Python standard library, fixed loopback and fixed fixtures. It validates responses and reports failures, wall time, successful throughput and p50/p95/p99 latency; it does not publish results automatically. There is no recorded public benchmark baseline. Use only on an isolated private instance, not a public deployment.

```bash
python3 scripts/benchmark.py --workload text --requests 100 --workers 1
python3 scripts/benchmark.py --workload ssr --requests 100 --workers 4
python3 scripts/benchmark.py --workload json --requests 100 --workers 4
# Optional private lab instance with exact configured origin:
python3 scripts/benchmark.py --workload websocket --requests 30 --workers 1
```

The WebSocket workload measures fresh upgrade, one fixed message and normal close, not persistent-session throughput. The HTTP workloads use new connections and one untimed preflight. Record server runtime, hardware, cache state, revision and configuration alongside results. Native and HTTP tests cover all eight engineering routes and readiness markers; manually check browser storage, reset, copy and mobile layout.

## Standalone utilities (1.0)

Visit /utilities. Eight guides cover MIOTPL rendering, compilation and reference output; MIOJSON/MIOJSON1/MIOJSON2; MIOSHA256; legacy MIOSHA1; MIOSJWT Base64URL; MIOFNC form decoding; and MIOUTIL helpers. They describe the pinned routines' dependencies, signatures, mutation and error contracts, byte/character-mode limitations and copyable M examples with expected pseudo-terminal output. No visitor code, template, secret or global reference is accepted. The page is SSR and the transcripts remain readable without JavaScript.

The examples do not require MIO initialization or a listener. In a disposable YottaDB environment with the same routine path and website root, run:

```bash
yottadb -run MIOWEBUT
```

The native test exercises 37 fixed examples and verifies their results, plus layout rendering and token reuse. Route/render checks run in MIOWEBT; run `bash scripts/smoke-utilities.sh` against the private listener for focused HTTP checks. The fixed examples and guide templates share a development-only generator: edit scripts/build-utilities.py, run it to regenerate, then run it with --check. Documented raw byte operations are intended for M character mode; confirm the runtime before using non-ASCII data. No upstream routine modification is required.

## Version 1.0 release

The native release catalog enumerates 192 canonical HTML pages. /sitemap.xml, /robots.txt, /llms.txt, /llms-full.txt and /privacy are served by M routines. Search results and synthetic live HTML views are noindex. The canonical origin is fixed to https://mumps.io rather than derived from request headers. The full LLM file is a portal index, not a complete source bundle.

Run `python3 scripts/audit.py` for source checks and `python3 scripts/audit.py --live` against the private loopback instance. The isolated CI runner compiles, checks native assertions and completion markers, exercises HTTP routes and validates rendered metadata. Python and Node are development tools only. Inspect actual workflow results before accepting the release; implementation alone is not a successful run.

See [release checklist](docs/RELEASE-1.0.md), [changelog](CHANGELOG.md) and [draft launch material](docs/LAUNCH.md). No production deployment or marketing submission is automated.

## Learn MUMPS: language foundations

Start at /learn; 50 language foundations lessons welcome newcomers, developers learning M from another language and people refreshing their knowledge. These lessons have individually addressable SSR pages at /learn/lesson/01 through /learn/lesson/50. Five modules progress from instructions and variables to hierarchical data, routines, strings and a persistent journal. The material is adapted from Ahmed Abdelrazek's [original Learn MUMPS course](https://github.com/aa-87/efuhair.com/tree/67bec502b1a5bfb9d578601f555ad209388f1dbf/public/space-security/academy). The guided terminal and variable snapshots are prerecorded examples, not a live interpreter. Local practice requires a disposable YottaDB environment, not MIOWS. The downloadable journal corrects the original single-dollar calls to user-defined functions (extrinsic $$save, $$read and $$remove). The existing /academy remains the separate MIOWS developer course. The /miows page introduces the MIT-licensed web server, its capabilities, source repository, installation, examples and engineering evidence; the homepage promotes language learning and MIOWS as separate paths. The /developers center organizes intermediate M refreshers, advanced standalone utilities and native web development, with direct links to Getting Started, Developer Academy, Developer Guide, Laboratory and Applications. The shared navigation keeps Learn MUMPS, For Developers, API Reference, Utilities, Playground and Engineering on one compact line. The first two links retain stronger visual emphasis. On desktop, the brand, all six links and theme control share one header row; on narrow screens the navigation row scrolls horizontally without scrolling the entire page. There is no Build menu or hover-dependent reveal. On an enhanced navigation the new SSR content is focused and scrolled into view immediately, without waiting for optional page scripts. Repeated taps on the pending destination do not restart navigation.

Progress uses the separate localStorage key `mio-learn-progress-v1`. Every lesson and answer is readable without JavaScript. The browser enhances internal HTML links with same-origin SSR fetches, keeps the header and theme in place, updates title, canonical and social metadata, supports browser history and falls back to ordinary navigation. API calls, downloads, external links and form submissions are not intercepted. No new production dependencies or community sign-up.

Maintain the curriculum in `content/learn-curriculum.json` and regenerate with `python3 scripts/build-learn.py`. The generated native M route uses only a fixed lesson ID allowlist. Update `content/site-pages.json` and the native release catalog if adding pages. Generate the trusted per-page descriptions with `python3 scripts/build-seo.py`. Run both scripts with `--check`, `python3 scripts/audit.py` and the native CI suite. For optional browser testing with Python Playwright and Chromium installed, run `python3 scripts/test-browser.py` against its static SSR fixture, or `python3 scripts/test-browser.py --live` against the isolated running portal.

## Live playground

Visit /playground for an editable MIOTPL template and JSON context, JSON-to-M
array decoding and native encoding, an editable WebSocket connection and multi-message echo console,
and public-key demonstration HS256 JWT signing and time-claim verification.
The page adopts the existing SSR shell, with a direct Playground link between
Utilities and Engineering. It adapts the MIOOS MIOPLGD workflow and examples but omits
its shared mutable library and unsafe-by-default public features.
See [the live playground guide](docs/LIVE-PLAYGROUND.md) for limits, API,
source attribution, and deployment requirements. WebSocket access is opt-in
after the reverse proxy is configured to enforce a trusted Origin, connection
limits and TLS. Custom endpoints connect directly from the browser, never
through a server-side relay; only use trusted servers. HTTP operations need appropriate rate limits. Do not enter
production secrets, JWTs or other sensitive data.
