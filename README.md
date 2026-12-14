# MUMPS.IO — developer portal

Milestone 0.5. A native MIOWS SSR website for intermediate and advanced M developers. Maintained by Ahmed Abdelrazek.

## Run locally

Use a dedicated, disposable YottaDB database and private network. Install YottaDB first. Do not expose port 9080 publicly: the listener binds by port, not interface.

```bash
git clone https://github.com/aa-87/www.git
cd www
mkdir -p vendor tmp
git clone https://github.com/aa-87/MIOWS.git vendor/MIOWS
git -C vendor/MIOWS checkout 89eddb3a664b3e3e8f6f957beb4a71d4b0511555
source /opt/yottadb/current/ydb_env_set
export ydb_routines="$PWD/routines $PWD/vendor/MIOWS/routines $ydb_routines"
yottadb -run serve^MIOWEB
```

Open http://127.0.0.1:9080/. Keep the working directory at the website root. The server dependency is pinned to the inspected upstream commit. No changes to MIOWS are required.

From another terminal with the same database, working directory and routine path, run `yottadb -run stop^MIO` to signal listener shutdown. Verify child processes exit under your supervisor.

## Tests

With the server running: `bash scripts/smoke.sh`. With it stopped, in a disposable database: `yottadb -run MIOWEBT`. Check for FAIL messages and the completion marker; do not run native tests against production. Manually verify mobile navigation at 320px and 390px, desktop layout, keyboard navigation, theme persistence and no-JavaScript rendering. Tests have been supplied but not executed in the authoring environment.

## Architecture

MIOWEB registers sixteen GET routes (plus optional laboratory WebSocket) via the trusted application hook. MIOTPL renders pages with shared head and footer partials. The static mount is /public, rooted in public. Search input is bounded and never inserted into template contexts; no visitor code execution, accounts, or third-party assets. Theme preference is local to the browser. The guide serves 16 local SSR documentation pages from the pinned upstream source. Original Markdown and MIT license are preserved in content/upstream. Generated templates encode literal Mustache braces as HTML entities; native search uses a bounded case-insensitive phrase scan of a generated M catalog. No external search service or runtime is needed. The documentation is a curated snapshot; update the Markdown, templates and catalog together when changing the upstream pin.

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

Native and HTTP regression tests cover all walkthroughs, fixed data, invalid inputs, route matching, static archive byte equality and optional unzip integrity. The two related project pages link to inspected pinned source, not hosted applications. The MIOOS project has separate server history; no shared runtime compatibility is implied.

## Next milestone

0.6: structured intermediate and advanced developer academy.
