# MUMPS.IO 1.0 release checklist

Status: release implementation; deployment and final acceptance remain operator tasks. Do not confuse the upstream MIOWS CI snapshot with website CI.

## Before deploying

- [ ] Inspect current website commit and pinned MIOWS runtime revision (e2f3fb5900972ecb3b4fa38ae25ecac4933c0bdf). The curated documentation and recorded evidence remain pinned to 89eddb3a664b3e3e8f6f957beb4a71d4b0511555.
- [ ] Run the Portal release verification workflow and inspect logs.
- [ ] Run source and live audits and all native/HTTP checks on a private staging instance.
- [ ] Verify standalone utilities guide transcripts against native MIOWEBUT, setup steps, page copy controls and prominent navigation.
- [ ] Review mobile layouts at 320, 390, 768 and desktop widths; keyboard focus, skip link, form labels, dark/light contrast, reduced motion and no-JavaScript access.
- [ ] Verify academy and readiness local storage, reset, clipboard and blocked storage behavior.
- [ ] Review the security center and the actual reverse proxy, process identity, data directory, secrets, logging and limits.
- [ ] Keep optional WebSockets disabled unless independently reviewed.
- [ ] Record the previous website and server commits, database backup and restore procedure.

## Deploy

Use a dedicated unprivileged identity, database and application root. Keep the native listener firewalled and terminate TLS at a trusted reverse proxy. The native listener binds by port, not interface. Configure the proxy for mumps.io only, redirect the alternate hostname as appropriate and do not accept arbitrary forwarded identity headers. Configure deployment-specific security headers and review actual TLS and rate limits. Do not enable debugging or expose source files.

Stop the existing dedicated instance and verify child processes have exited. Deploy the reviewed website commit, preserving the pinned server dependency. Invalidate only the dedicated MIOTPL cache while stopped. Start under the existing supervisor and inspect logs.

Verify the public homepage, API, Engineering and Utilities links, all index pages, HTTPS certificate, canonical URLs, /robots.txt, /sitemap.xml, /llms.txt and /llms-full.txt. Submit the sitemap to the search engine consoles after confirming public availability. Check the privacy notice against actual proxy/log retention practices. Run load tests only on private staging.

## Roll back

Stop the failed instance and verify exit. Restore the previously recorded website and matching server revisions using the deployment mechanism; restore the corresponding database backup only if needed and appropriate. Invalidate the dedicated template cache, restart the known-good version and recheck the same routes. Never run destructive tests or blanket global cleanup in production.

## Release announcement

Publish only after final checks pass. Do not claim measured performance, complete standards certification or an independent security audit.
