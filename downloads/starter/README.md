# MIOWS SSR starter — downloadable edition

This is the upstream MIOWS starter at 89eddb3a664b3e3e8f6f957beb4a71d4b0511555, with a standalone installation README. The MIOWS server itself is not bundled.

Use a dedicated disposable YottaDB database, private network and firewall. The native listener binds by port, not interface. Run one instance at a time. Do not deploy this educational example publicly. No Node.js or Python runtime is required.

From the extracted starter directory:

```bash
mkdir -p vendor tmp
git clone https://github.com/aa-87/MIOWS.git vendor/MIOWS
git -C vendor/MIOWS checkout 89eddb3a664b3e3e8f6f957beb4a71d4b0511555
source /opt/yottadb/current/ydb_env_set
export ydb_routines="$PWD/routines $PWD/vendor/MIOWS/routines $ydb_routines"
yottadb -run serve^MYAPP
```

Open http://127.0.0.1:9080/. Also try /hello/World and /status. Stop from another terminal with the same database and routine path using yottadb -run stop^MIO. With the server stopped, run yottadb -run MYAPPT in the disposable database.

Original source: https://github.com/aa-87/MIOWS/tree/89eddb3a664b3e3e8f6f957beb4a71d4b0511555/examples/starter
License and notices included. No new runtime testing is implied by packaging.
