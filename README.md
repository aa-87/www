# MUMPS.IO — developer portal

Milestone 0.1. A native MIOWS SSR website for intermediate and advanced M developers. Maintained by Ahmed Abdelrazek.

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

MIOWEB registers five fixed GET routes via the trusted application hook. MIOTPL renders pages with shared head and footer partials. The static mount is /public, rooted in public. No user input enters template contexts; no visitor code execution, accounts, or third-party assets. Theme preference is local to the browser. The guide and example catalog link to existing upstream resources; full local docs and laboratories are later milestones.

For deployment, use a dedicated unprivileged account/database, firewall the native port and terminate TLS at a trusted reverse proxy. Review [upstream deployment guidance](https://github.com/aa-87/MIOWS/blob/main/docs/DEPLOYMENT.md). This foundation is not a production security audit.

## Next milestone

0.2: integrated documentation, navigation and search. Keep upstream documentation versioned and avoid modifying server internals.
