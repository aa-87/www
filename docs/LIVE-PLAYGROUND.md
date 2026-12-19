# Live playground (MUMPS.IO)

Open `/playground` for four independent, real native operations. The existing
`/lab` is unchanged. The homepage, MIOWS overview, Developer Center, laboratory
and footer link to the playground. The primary navigation places Playground
between Utilities and Engineering on the same compact row.
Pages are rendered by MIOTPL, retain canonical metadata and work with the
progressive SSR shell. JavaScript is required for the editable consoles only.

## Source and compatibility

The editor, dual template/context panes, render action and selected examples are
adapted from Ahmed Abdelrazek's original
[MIOOS MIOPLGD](https://github.com/aa-87/MIOOS/tree/1d8807d5e31313844ca72aa789157f7819a3d416)
(`routines/MIOPLGD.m`, `routines/MIOPLGDT.m`,
`templates/pages/plgd_playground.html`, `templates/layouts/plgd_layout.html`).
The public version intentionally does not install the older routes, Tailwind CDN,
global template library, favorites, imports, revisions or storage routines.
It uses the existing portal shell, native MIOWS 89eddb3, and no production
runtime dependencies. The server pin is unchanged.

## Native API

POST a form body with Content-Type exactly
`application/x-www-form-urlencoded` to the listed paths. Each accepts one
`input` field. Template rendering also requires one `context` field. Use
URL encoding and send synthetic ASCII data only. Unknown or duplicate fields,
invalid percent escapes and unsupported origins are rejected. The response
is plain text with `Cache-Control: no-store` and `X-Robots-Tag: noindex`.
A 200 indicates successful execution (or verified token), 400 rejected input,
403 denied origin, 413 body limit, 415 incorrect content type.

| Operation | Path | Native operation |
| --- | --- | --- |
| Render | /playground/run/template | COMPILE and EVAL^MIOTPL |
| Decode | /playground/run/json-decode | DECODE^MIOJSON into a local array, shown as node paths and escaped values |
| Encode | /playground/run/json-encode | DECODE^MIOJSON then ENCODE^MIOJSON2 on owned local roots |
| JWT sign | /playground/run/jwt-sign | MAKEHS256^MIOSJWT with fixed public demo key |
| JWT verify | /playground/run/jwt-verify | SPLIT, B64URLD, SIGNHS256^MIOSJWT plus explicit header, signature, JSON and time-claim checks |

Example:

```bash
curl -fsS http://127.0.0.1:9080/playground/run/template \
  -H 'Content-Type: application/x-www-form-urlencoded' \
  --data-urlencode 'input=Hello {{name}}!' \
  --data-urlencode 'context={"name":"Ada"}'
# Hello Ada!
```

The JSON grammar gate is deliberately narrower than generic JSON. The pinned
native decoder constructs indirect references from property names, so keys must
be simple identifiers starting with a letter or underscore, up to 32 characters
(letters, numbers, underscore and hyphen thereafter). Duplicate keys, escaped
keys, non-object roots, unsafe escapes, malformed syntax, overly large exponent,
overly deep/wide input are rejected before native decoding. Nested empty objects are also rejected: the pinned
decoder property-mode state is not scoped to each container, and an empty
object can misclassify a later value as an indirect-reference name. Use ASCII, including
ordinary JSON whitespace and supported escapes; ASCII printable Unicode escapes
are accepted. Maximum 4096 bytes, 8 levels, 96 values/containers, 8 array items,
512 source characters per string, 24 per number and exponent magnitude <=12.
This is a teaching sandbox, not a general-purpose JSON validator or a
lossless typed JSON converter. Empty containers and some scalar representations
are lost in the pinned M tree representation; inspect actual output.

MIOTPL accepts 2048 bytes of literal template; it compiles the input as text,
never as a reference. The compiled token stream, including after a delimiter
change, is allowlisted. Partials, parent templates, blocks, callable lambdas
(including escaped or whitespace-prefixed values) and internal context metadata
are rejected. Only owned locals are passed to the evaluator. Conservative
expansion and work budgets limit section depth to three and output to 24 KiB.
The result is text, never injected into HTML. The example library is browser
memory only. No shared save/import endpoints are registered.

The JWT scope is HS256 only, exact fixed default header, public key
`mumps-io-public-playground-only`, ASCII payload <=1024 bytes, token <=2048
bytes. Signature verification recomputes the native HMAC over the exact
header/payload segments; timestamps must be nonnegative integer seconds if
present. Expired, future nbf and future iat are rejected. This deliberately
does not use application auth configuration, secret lookup, RS256 or issue
authentication credentials. It does not enforce issuer or audience, and is not
a production JWT verifier. Do not paste production JWTs or personal data.

## WebSocket deployment (explicit opt-in)

HTTP playground features are available when the site is running. WebSockets
are disabled by default. Set the exact browser Origin before launching the
dedicated listener:

```bash
export MIO_PLAYGROUND_WS_ORIGIN=https://mumps.io
yottadb -run serve^MIOWEB
```

For a disposable localhost instance use `http://127.0.0.1:9080`. Restart the
site after changing this environment variable. `/playground/socket-status`
returns enabled/disabled; `/playground/socket` is registered only when enabled.
The existing lab's separate environment flag and route remain independent.
When enabled, the playground uses a 15-second idle limit (5 seconds if the
fixed laboratory is also enabled) and 1024-byte frame/message limits. The
native handler checks Origin at message time, echoes up to eight 1–256 byte
ASCII text messages on the same connection, then closes normally. It rejects
a mismatched origin, invalid message size/content and binary frames.

The editable server URL defaults to the native same-origin echo endpoint.
Connect, Send message and Disconnect are independent actions. A custom
ws:// or wss:// address is connected directly from the browser on explicit
user action, not through a backend relay; HTTPS pages require wss://. URLs
with credentials or fragments are rejected. Custom endpoints must permit the
browser Origin and may log messages. Only use trusted endpoints and synthetic
data. The browser closes the session after 60 seconds, on navigation, or
when the user disconnects. The transcript is bounded and never renders HTML.

**Before enabling publicly**, configure the trusted TLS reverse proxy to permit
an Upgrade on exactly /playground/socket only for the configured Origin, reject
missing/untrusted Origins before forwarding, cap concurrent connections and
connection lifetime, enforce request/body and connection rate limits, and do
not expose the backend listener directly. The pinned MIOWS upgrade entry point
does not offer a per-route pre-handshake origin hook; the message check is
defense in depth, not a substitute for proxy checks. Other HTTP operations
must also be protected with appropriate per-client rate limits. Confirm that
body logging is disabled at your deployment boundary. The playground retains
no inputs; native infrastructure may maintain operational logs and crypto
constant/cache tables. Use separate disposable data for tests.

## Verification

`MIOWEBPT` runs as part of MIOWEBT in CI, including negative compile/context
and JSON tests, JWT independent HMAC vector, tamper/expiry checks, route and SSR
checks. `scripts/test-playground.py` runs against the isolated listener using
real HTTP POST and masked RFC6455 frames, including error responses and Origin
checks. `scripts/test-browser.py` covers the SSR shell and console interactions
with deterministic test-only responses; the live HTTP tests independently
verify native outputs. The existing source and rendered-page audits, native
regression suites and browser checks continue to run.
