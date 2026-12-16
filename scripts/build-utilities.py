#!/usr/bin/env python3
"""Generate the pinned standalone reference and its native example assertions."""
import argparse
import os
from pathlib import Path
from html import escape
from textwrap import dedent
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument("--check",action="store_true",help="verify generated files are current")
args=parser.parse_args()
os.chdir(Path(__file__).resolve().parents[1])
def emit(path,content):
    path=Path(path)
    # MIOTPL's pinned file reader uses byte-mode input but character-mode
    # $CHAR. ASCII entities preserve the visible text in either runtime mode.
    if path.suffix==".html":
        content="".join(c if ord(c)<128 else "&#"+str(ord(c))+";" for c in content)
    if args.check:
        if not path.is_file() or path.read_text()!=content:
            raise SystemExit("Generated file drift: "+str(path))
    else:
        path.write_text(content)
PIN="89eddb3a664b3e3e8f6f957beb4a71d4b0511555"
def h(s): return escape(s,quote=False).replace("{","&#123;").replace("}","&#125;")
def code(s): return "<code>"+h(s)+"</code>"
def mquote(s): return '"'+s.replace('"','""')+'"'
def lines(s):return dedent(s).strip().splitlines()
def example(name, setup, checks, intro=""):
    return dict(name=name, setup=lines(setup), checks=checks, intro=intro)
P=[]
def page(slug,routine,title,lead,dependency,signatures,examples,notes,related):
    P.append(dict(slug=slug,routine=routine,title=title,lead=lead,dependency=dependency,signatures=signatures,examples=examples,notes=notes,related=related))
page("miotpl","MIOTPL","MIOTPL: render templates anywhere",
"Generate reports, emails, configuration text or HTML from M arrays without starting MIO. Inline templates take trusted template text; named templates are resolved under your configured directory.",
"MIOTPL.m only, plus YottaDB. Rendering uses job-private ^TMP scratch storage; named templates also use ^MIO(\"TPL\",\"CACHE\",...). No HTTP configuration or server startup is required.",
[
("D START^MIOTPL(.CONF)","Sets defaults for streaming, scalar output and compatibility; optional precompilation if enabled. Not a listener."),
("D RENDERANY^MIOTPL(IN,.CONF,.CTX,.OUT,.ERR)","IN is inline template text or a trusted chunk reference. OUT is a scalar. CTX holds named values or numeric list children."),
("D RENDER^MIOTPL(NAME,.CONF,.CTX,.OUT,.ERR)","NAME is a trusted name beneath CONF(\"templates\",\"root\"); extension from CONF(\"templates\",\"ext\"). Compiles an uncached file on demand."),
("D RENDERPAGE^MIOTPL(PAGE,LAYOUT,.CONF,.CTX,.OUT,.ERR)","Renders PAGE, sets CTX(\"content\") and captured blocks, then renders LAYOUT. The context is mutated. Also returns 1/0 in extrinsic form."),
("D RENDERLAYOUT^MIOTPL(LAYOUT,.CONF,.CTX,.OUT,.ERR)","Renders a named layout using the supplied context; does not inject the page automatically."),
("D PRECOMPILE^MIOTPL(.CONF)","Warms named-template token cache, using server templateDir or explicit precompile paths. Does not return a per-file error array."),
("$$VERSION^MIOTPL() / $$BANNER^MIOTPL()","Returns engine version or version/build string; not the portal version.")
],
[
example("Inline interpolation",'''K CONF,CTX,OUT,ERR
D START^MIOTPL(.CONF)
S CTX("name")="World"
D RENDERANY^MIOTPL("Hello, {{name}}!",.CONF,.CTX,.OUT,.ERR)''',[("$D(ERR)","0"),("OUT","Hello, World!")],"No files, server or BOOTCONF call are needed. A zero error-array state indicates success."),
example("HTML escaping",'''K CONF,CTX,OUT,ERR
S CTX("name")="<b>Alex</b>"
D RENDERANY^MIOTPL("<p>{{name}}</p>",.CONF,.CTX,.OUT,.ERR)''',[("$D(ERR)","0"),("OUT","<p>&lt;b&gt;Alex&lt;/b&gt;</p>")],"Double braces escape HTML. Triple braces or the ampersand tag deliberately bypass escaping; use only trusted markup."),
example("Sections and list iteration",'''K CONF,CTX,OUT,ERR
S CTX("items",1)="Alpha",CTX("items",2)="Beta"
D RENDERANY^MIOTPL("{{#items}}{{.}}; {{/items}}{{^items}}Empty{{/items}}",.CONF,.CTX,.OUT,.ERR)''',[("$D(ERR)","0"),("OUT","Alpha; Beta; ")],"Numeric children are iterated in subscript order. Dotted paths address nested context, and inverted sections handle missing/false values."),
example("Named templates and layouts",'''K CONF,CTX,OUT,ERR
S CONF("templates","root")="templates/",CONF("templates","ext")=".html"
S CONF("server","templateDir")="templates"
S CTX("name")="World"
D RENDER^MIOTPL("util-demo-greeting",.CONF,.CTX,.OUT,.ERR)''',[("$D(ERR)","0"),("OUT","Hello, World!")],"Create templates/util-demo-greeting.html containing <code>Hello, &#123;&#123;name&#125;&#125;!</code>. For a layout named util-demo-layout.html containing <code>Report: &#123;&#123;&#123;content&#125;&#125;&#125;</code>, RENDERPAGE with those two names produces <code>Report: Hello, World!</code>. The test fixtures are included in this portal repository."),
example("Render a page through a layout",'''K CONF,CTX,OUT,ERR
S CONF("templates","root")="templates/",CONF("templates","ext")=".html"
S CTX("name")="World"
D RENDERPAGE^MIOTPL("util-demo-greeting","util-demo-layout",.CONF,.CTX,.OUT,.ERR)''',[("$D(ERR)","0"),("OUT","Report: Hello, World!")],"Uses the two files above. RENDERPAGE updates CTX(content); the layout uses trusted raw rendered page content."),
example("Handle an invalid template",'''K CONF,CTX,OUT,ERR
D RENDERANY^MIOTPL("{{",.CONF,.CTX,.OUT,.ERR)''',[('ERR("code")',"TPL_PARSE")],"Always check ERR before using output. Engine errors use ERR(\"code\") and ERR(\"msg\"); the raw engine is not the normalized HTTP wrapper.")
],
[
"Templates and context must be trusted. MIOTPL can evaluate callable-looking scalar values beginning with two dollar signs as M expressions. HTML escaping does not stop this. Never feed visitor-supplied template strings, references, or unvalidated context into the engine.",
"Named rendering uses cached tokens, and changing a file may not invalidate the cache automatically. Use a dedicated template root and clear only the intended cache entry in an inactive development database; do not clear an active application's entire ^MIO tree.",
"Legacy truthiness is the default. For a report, represent lists as 1-based numeric children, nested objects as named children, and test missing, zero, and empty values according to your chosen compatibility mode.",
"Scalar render methods are for small outputs within MAXSTRING. For larger outputs use ordered chunks; see the advanced guide."
],[("Advanced compilation and streaming","/utilities/miotpl-advanced"),("MIOTPL guide","/docs/miotpl"),("Context trust contract","/docs/template-context"),("Live template exercises","/lab#lab-template")])

page("miotpl-advanced","MIOTPL","MIOTPL: compile, reuse and stream",
"Compile trusted source once into a token array, then evaluate with different contexts. Separate rendering from delivery: write chunks to a file, a global, or another consumer.",
"MIOTPL.m and an initialized YottaDB database. Local token and output arrays are suitable for bounded examples; named-template cache lives in ^MIO; evaluation uses job-private ^TMP. References must be owned by the caller.",
[
("D COMPILE^MIOTPL(TEXT,.TOK,.ERR)","Trusted inline text → local token array. Check ERR before evaluating; internal token structure is version-specific."),
("D EVAL^MIOTPL(.TOK,.CONF,.CTX,.OUT,.ERR)","Evaluate the same compiled tokens with a new trusted context into scalar OUT."),
("D COMPILEA^MIOTPL(.ARR,.TOK,.ERR)","Compile ordered template chunks stored in a local array without concatenating them first."),
("D COMPREF^MIOTPL(TREF,.TOK,.ERR)","Compile a trusted reference root containing chunks. TREF is a name/reference string, not a dot argument."),
("D RENDERREF^MIOTPL(IN,.CONF,.CTX,OREF,.ERR)","Render inline text or trusted input reference into numbered output nodes beneath OREF. Clears the destination before writing; use a dedicated root."),
("D EVALREF^MIOTPL(.TOK,.CONF,.CTX,OREF,.ERR)","Render precompiled tokens directly to a caller-owned output reference."),
("D RENDERREFNAME^MIOTPL(NAME,.CONF,.CTX,OREF,.ERR)","Render a named template to an output reference."),
("D RENDERX^MIOTPL(NAME,.CONF,.CTX,.OUT,.ERR,.OPT)","OPT(\"mode\") S, R or AUTO. R needs OPT(\"oref\"). AUTO joins only within configured limit or returns a reference/error. Inspect OUT and ERR; clean temporary roots."),
("D GETTOK^MIOTPL(NAME,.CONF,.TOK,.ERR)","Fetch compiled tokens for a named file; advanced, source-pinned API."),
("D GETTOKREF^MIOTPL(NAME,.CONF,.TOKREF,.PMAX,.ERR)","Fetch a cache reference and token count. Treat both as engine-owned read-only data.")
],
[
example("Compile once, render twice",'''K CONF,CTX,TOK,OUT,ERR
D COMPILE^MIOTPL("Hello {{name}}",.TOK,.ERR)
S CTX("name")="Ada"
D EVAL^MIOTPL(.TOK,.CONF,.CTX,.OUT,.ERR)''',[("$D(ERR)","0"),("OUT","Hello Ada")],"The same TOK is reusable: change CTX(\"name\") to another trusted value and call EVAL again."),
example("Stream into a local reference",'''K CONF,CTX,OUT,ERR,CHUNKS
S CTX("name")="Ada"
S REF=$NA(CHUNKS("out"))
D RENDERREF^MIOTPL("Report: {{name}}",.CONF,.CTX,REF,.ERR)''',[("$D(ERR)","0"),('CHUNKS("out",1)',"Report: Ada")],"The argument REF is a reference name returned by $NA, not .CHUNKS. Only the dedicated output subtree is cleared. Read the numeric chunks in order."),
example("Compile a split template",'''K CONF,CTX,ARR,TOK,OUT,ERR
S ARR(1)="Hello {{na",ARR(2)="me}}!"
D COMPILEA^MIOTPL(.ARR,.TOK,.ERR)
S CTX("name")="Ada"
D EVAL^MIOTPL(.TOK,.CONF,.CTX,.OUT,.ERR)''',[("$D(ERR)","0"),("OUT","Hello Ada!")],"The split tag is reconstructed by the streaming parser. Do not use arbitrary references or output roots.")
],
[
"CONF(\"output\",\"chunk\") sets the target chunk size; the source defaults to 8192 if below 256. RENDERREF sets templates streamFiles to 1. This does not make arbitrary one-node values or all input sizes safe.",
"Iterate output with $ORDER(root(i)) and WRITE each chunk. Do not concatenate an unbounded tree back into one string. OUTJOIN is a convenience helper only for already bounded data.",
"RENDERX R with a name requires OPT(\"oref\"); AUTO may use ^TMP($J,\"MIOTPL\",\"OUT\") if not supplied, reports TPL_OUT_TOO_LARGE when above the scalar limit without autoReturnRef. Inspect mode and error before consuming output. Remove the caller-owned scratch subtree after use.",
"Compile/evaluate and reference helpers are advanced source-pinned interfaces; do not mutate token or engine cache internals. Untrusted template inputs and callable-looking context remain unsafe."
],[("Basic rendering","/utilities/miotpl"),("Public template API","/reference/miotpl-renderany"),("Streaming lesson","/academy/streaming"),("Compatibility evidence","/engineering/compatibility")])

page("json","MIOJSON","JSON: M arrays in, JSON out",
"Read and write JSON data directly in a batch process, import script or native M application. These routines are independent of MIO's HTTP response API.",
"MIOJSON.m (decode facade), MIOJSON1.m (scalar encode facade), MIOJSON2.m (codec), MIOUTIL.m (escaping helpers), plus the standard YottaDB %DH and %HD conversion routines. No HTTP device or request context.",
[
("S OK=$$DECODE^MIOJSON(JSON,.OUT,.ERR)","Decode a bounded JSON scalar into OUT. 1 on success, 0 on reported error. On success OUT is replaced; on failure an old OUT may remain. Clear OUT and ERR beforehand."),
("D DECODE^MIOJSON(JSON,.OUT,.ERR)","Same decoder as a procedure; check ERR. ERR(\"error\") holds a message and ERR(\"pos\") is not necessarily a useful position."),
("S JSON=$$EN^MIOJSON1(.OBJ)","Encode an M object tree and join into a bounded scalar. No error output; the pinned wrapper uses an unscoped A iterator, so protect caller locals with NEW A."),
("D ENCODE^MIOJSON2($NA(OBJ),$NA(CHUNKS),$NA(ERRORS))","Advanced reference encoder: names of distinct trusted roots. Emits numbered output chunks; errors use ERRORS(0) count and numbered messages."),
("D DECODE^MIOJSON2($NA(CHUNKS),$NA(OBJ),$NA(ERRORS))","Advanced reference decoder: accepts a root containing a scalar or ordered input chunks. May mutate input chunks during token handling. Clear outputs and use owned roots.")
],
[
example("Encode a nested object",'''K OBJ
S OBJ("name")="Ada",OBJ("qty")=2
S OBJ("tags",1)="M",OBJ("tags",2)="JSON"
S JSON=$$EN^MIOJSON1(.OBJ)''',[("JSON",'{"name":"Ada","qty":2,"tags":["M","JSON"]}')],"JSON object keys follow M subscript order. Positive numeric children are treated as arrays. Use simple object property names."),
example("Decode a bounded JSON object",'''K OUT,ERR
S JSON="{""name"":""Ada"",""qty"":2}"
S OK=$$DECODE^MIOJSON(JSON,.OUT,.ERR)''',[("OK","1"),('OUT("name")',"Ada"),('OUT("qty")',"2")],"Always check OK before consuming values. M stores scalar values in nodes, not native JSON types."),
example("Force a nonzero numeric-looking string",'''K OBJ
S OBJ("id")="123",OBJ("id","\\s")=""
S JSON=$$EN^MIOJSON1(.OBJ)''',[("JSON",'{"id":"123"}')],"The backslash-s metadata child prevents ordinary numeric inference. It does not override the special true/false/null literal handling."),
example("Encode to a chunk array",'''K OBJ,CHUNKS,ERRORS
S OBJ("name")="Ada"
D ENCODE^MIOJSON2($NA(OBJ),$NA(CHUNKS),$NA(ERRORS))''',[('$G(ERRORS(0))',"") ,("CHUNKS(1)",'{"name":"Ada"}')],"The encoder emits numbered chunks; the empty line means there were no recorded errors. Preserve these in order, and avoid joining a large document into a single M string."),
example("Decode from a reference",'''K CHUNKS,OBJ,ERRORS
S CHUNKS(1)="{""name"":""Ada""}"
D DECODE^MIOJSON2($NA(CHUNKS),$NA(OBJ),$NA(ERRORS))''',[('$G(ERRORS(0))',""),('OBJ("name")',"Ada")],"For bounded input, the low-level codec can receive a named chunk root directly. Check the error tree and keep the input and destination separate."),
example("Detect a reported parse error",'''K OUT,ERR
S OK=$$DECODE^MIOJSON("{",.OUT,.ERR)''',[("OK","0"),('$D(ERR("error"))',"1")],"This fixture is a missing closing delimiter. The codec is not a strict validation gate for arbitrary external JSON.")
],
[
"The encoder infers numbers from M scalar values, emits true, false and null as JSON literals, and treats numeric first-child subscripts as arrays. It does not preserve all JSON types or shapes on round-trip; empty arrays, objects, numeric property names and quoted boolean strings need especial care.",
"Some metadata nodes are reserved: backslash-s marks a string, backslash nodes contain string continuation chunks, colon nodes permit raw pre-encoded content. Never allow untrusted data to set raw JSON metadata. The low-level codec uses name indirection and has limited escaping/validation of property names; restrict keys to a trusted schema and independently validate external input.",
"ENCODE/DECODE reference mode reduces the need for one large string but does not guarantee MAXSTRING safety for all input sizes or individual oversized fields. Use bounded chunks, a fresh destination and error roots, and test representative data.",
"Legacy codec behavior is source-pinned, not a claim of complete RFC 8259 conformance. Do not use it as a substitute for strict parsing/validation at a security boundary."
],[("JSON response API","/reference/mio-json"),("JSON laboratory","/lab#lab-json"),("M array contracts","/reference/contracts")])

page("sha256","MIOSHA256","MIOSHA256: SHA-256 and HMAC",
"Compute reproducible digests for bounded byte strings and ordered chunk trees, as well as keyed HMAC-SHA256 values. This is pure M, with no external hashing program.",
"MIOSHA256.m, YottaDB database, and byte-oriented M character mode for the pinned implementation. First use initializes lookup tables in ^MIO(\"MIOSHA256\",...). Initialize once in a controlled environment before concurrent calls; do not erase tables while in use.",
[
("$$SHA256^MIOSHA256(DATA) / $$SHA256RAW^MIOSHA256(DATA)","Returns 64 lowercase hex characters or 32 raw digest bytes. DATA is a bounded byte string."),
("$$SHA256REF^MIOSHA256(REF) / $$SHA256REFRAW^MIOSHA256(REF)","Hash the value of a trusted reference root and descendant scalar values in $QUERY order, with no separators. Returns hex/raw respectively."),
("$$HMAC^MIOSHA256(KEY,DATA) / $$HMACRAW^MIOSHA256(KEY,DATA)","Keyed HMAC output as 64 hex or 32 raw bytes. KEY and DATA are byte strings; suitable for bounded input."),
("$$HMACHEX^MIOSHA256(KEYHEX,DATA)","HMAC with hexadecimal key text. Validate even-length hex before passing it."),
("D CTXINIT^MIOSHA256(.CTX)","Initialize state. Clears the context and initializes the shared lookup tables if needed."),
("D UPDATE^MIOSHA256(DATA,.CTX) / S RAW=$$FINAL^MIOSHA256(.CTX)","Feed chunks in order and finalize once. FINAL mutates context and returns the raw digest. Do not reuse a finalized context."),
("$$HEX2RAW^MIOSHA256(HEX) / $$RAW2HEX^MIOSHA256(BIN)","Convert hex to bytes or bytes to lowercase hex. HEX2RAW pads odd hex lengths and is not strict validation.")
],
[
example("Standard SHA-256 test vector",'''S DIGEST=$$SHA256^MIOSHA256("abc")''',[("DIGEST","ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")],"This is the standard digest of the three ASCII bytes a, b, c."),
example("Raw digest length",'''S RAW=$$SHA256RAW^MIOSHA256("abc")''',[("$L(RAW)","32"),("$$RAW2HEX^MIOSHA256(RAW)","ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")],"In M byte mode the result is 32 bytes. In the UTF-8 CI run this vector occupied 47 bytes while $L returned 32 characters. Render hex for portable display; raw bytes may contain controls."),
example("HMAC with a published test key",'''S MAC=$$HMAC^MIOSHA256("Jefe","what do ya want for nothing?")''',[("MAC","5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843")],"Uses RFC 4231 test vector 2. The demonstration key is public, not an application secret."),
example("HMAC with a hexadecimal key",'''S MAC=$$HMACHEX^MIOSHA256("4a656665","what do ya want for nothing?")''',[("MAC","5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843")],"The hex key 4a656665 is the ASCII byte string Jefe; HMAC is identical to the preceding vector."),
example("Hash ordered chunks",'''K CHUNKS
S CHUNKS(1)="a",CHUNKS(2)="bc"
S DIGEST=$$SHA256REF^MIOSHA256($NA(CHUNKS))''',[("DIGEST","ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")],"A trusted root with ordered numeric children hashes the exact concatenation, without line breaks or delimiters."),
example("Manually stream the same bytes",'''K HASHCTX
D CTXINIT^MIOSHA256(.HASHCTX)
D UPDATE^MIOSHA256("a",.HASHCTX)
D UPDATE^MIOSHA256("bc",.HASHCTX)
S RAW=$$FINAL^MIOSHA256(.HASHCTX)''',[("$$RAW2HEX^MIOSHA256(RAW)","ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")],"Feed sufficiently small chunks to allow the pending block remainder to be appended. Only finalize once.")
],
[
"A hash is a fingerprint, not encryption, and an unkeyed hash is not proof of authenticity. HMAC requires a secret key and an appropriate verification design; the public test key is for learning only.",
"Do not use raw SHA-256, SHA-1 or HMAC alone as a password-storage scheme. Use a maintained password hashing/KDF implementation and a suitable authentication system.",
"The pinned SHA-256 uses character-oriented $LENGTH/$ASCII/$CHAR operations internally for intended byte strings. Run binary vectors in YottaDB M mode and verify behavior explicitly before handling non-ASCII or UTF-8 data. Do not claim arbitrary character-mode compatibility.",
"First-use table construction modifies database globals; shared initialization must be coordinated. SHA256REF walks all scalar nodes beneath a trusted root. Never accept an arbitrary global reference from untrusted users. Keep individual chunks comfortably below MAXSTRING; HMACRAW builds a bounded ipad+message string."
],[("Legacy SHA-1","/utilities/sha1"),("Base64URL","/utilities/base64url"),("Pinned SHA-256 test vectors","https://github.com/aa-87/MIOWS/blob/"+PIN+"/routines/MIOSHA256T.m"),("Security engineering","/engineering/security")])

page("sha1","MIOSHA1","MIOSHA1: legacy digests",
"Calculate SHA-1 for existing interoperability requirements or prescribed legacy protocols. Do not select SHA-1 for new collision-resistant security designs.",
"MIOSHA1.m only, using YottaDB byte operations. No HTTP listener. This implementation pads the whole input in a single string, so keep messages bounded.",
[
("$$SHA1HEX^MIOSHA1(MSG)","40 lowercase hexadecimal characters for MSG."),
("$$SHA1RAW^MIOSHA1(MSG)","20 raw digest bytes. Uses byte length/extraction."),
("$$WSACCEPT^MIOSHA1(SECKEY)","Computes the prescribed WebSocket accept value from the client key and fixed protocol GUID. Does not validate a handshake or authenticate a user.")
],
[
example("Legacy hash vector",'''S DIGEST=$$SHA1HEX^MIOSHA1("abc")''',[("DIGEST","a9993e364706816aba3e25717850c26c9cd0d89d")],"A standard interoperability vector."),
example("Raw digest length",'''S RAW=$$SHA1RAW^MIOSHA1("abc")''',[("$ZLENGTH(RAW)","20")],"Keep binary bytes out of text terminals; use SHA1HEX for display."),
example("WebSocket handshake vector",'''S ACCEPT=$$WSACCEPT^MIOSHA1("dGhlIHNhbXBsZSBub25jZQ==")''',[("ACCEPT","s3pPLMBiTxaQ9kYGzzhZRbK+xOo=")],"The public RFC 6455 example uses SHA-1 as a protocol-defined transformation. It is not a digital signature.")
],
["SHA-1 is collision-broken and unsuitable for new signature, integrity or password hashing designs. Use SHA-256 where appropriate for new digest use cases.",
"Input padding creates an additional string. Limit input well below YottaDB MAXSTRING; this routine is not a streaming hash implementation.",
"For WebSockets, use a conforming server to validate the full protocol and origin rather than treating WSACCEPT as authentication."],
[("SHA-256 and HMAC","/utilities/sha256"),("WebSocket example","/examples/realtime")])

page("base64url","MIOSJWT","MIOSJWT: Base64URL encoding",
"Represent bounded byte strings using URL-safe Base64 without padding. The low-level encoding helpers do not need HTTP, JWT secrets or an authentication configuration.",
"MIOSJWT.m; include MIOSHA256.m for the routine's separate signing helpers. The encoding calls below do not invoke the hash routine. Use M byte mode for binary inputs because the implementation uses character-oriented operations.",
[
("$$B64URLE^MIOSJWT(RAW)","Encodes bytes using the URL-safe alphabet (- and _) and strips trailing equals signs."),
("$$B64URLD^MIOSJWT(TXT)","Decodes URL-safe text, restores padding based on length and returns raw bytes. Invalid length modulo four equal to one returns empty; other malformed inputs can produce partial output."),
("$$B64E^MIOSJWT(RAW) / $$B64D^MIOSJWT(TXT)","Source-pinned lower-level standard Base64 with padding. The decoder is permissive; not an input validator.")
],
[
example("Encode ASCII",'''S TXT=$$B64URLE^MIOSJWT("Hello")''',[("TXT","SGVsbG8")],"Five input bytes encode to seven Base64URL characters."),
example("Decode ASCII",'''S RAW=$$B64URLD^MIOSJWT("SGVsbG8")''',[("RAW","Hello")],"Here the decoded bytes are printable ASCII. Display arbitrary binary as hex rather than raw."),
example("Use URL-safe alphabet",'''S TXT=$$B64URLE^MIOSJWT($C(251,255))''',[("TXT","-_8")],"In M byte mode these are two bytes. Standard Base64 would contain + and / and have padding."),
example("Reject impossible length",'''S RAW=$$B64URLD^MIOSJWT("a")''',[("$ZLENGTH(RAW)","0")],"This length is impossible for valid unpadded Base64URL. An empty string can also be valid input, so it is not a general error signal.")
],
["Base64 and Base64URL are encodings, not encryption or authentication. Do not treat encoded secrets as protected.",
"Validate an external value's alphabet, length and size, decode and verify canonical re-encoding if your protocol requires it. The decoder can silently return partial or empty output on malformed input.",
"This is an encoding guide, not a recommendation to implement JWT authentication from low-level signing routines. JWT usage requires independent algorithm, claims, issuer, audience, expiry and key handling.",
"Keep data bounded. The implementation uses character operations with intended byte strings; check runtime character mode before processing binary data."],
[("SHA-256 and HMAC","/utilities/sha256"),("Authentication architecture","/engineering/security")])

page("forms","MIOFNC","MIOFNC: decode form and URL data",
"Decode a query-style or application/x-www-form-urlencoded string into a native M array for a CLI import, stored request fixture, or internal application.",
"MIOFNC.m only. No MIOHTTP request or connection object. The URL decoder uses $ZCHAR for percent-decoded bytes.",
[
("D DECODEFORM^MIOFNC(IN,.OUT)","Clears OUT and splits '&' and legacy ';' pairs. Decodes keys and values, omits empty keys. A first occurrence is OUT(key); repeated keys additionally have OUT(key,0) count and numbered values in order."),
("$$URLDEC^MIOFNC(X)","Converts plus to space and valid %HH escapes to bytes; malformed percent sequences are preserved as text."),
("$$ISHEX2^MIOFNC(HH) / $$HEX2DEC^MIOFNC(HH)","Source-pinned validation/conversion for exactly two hexadecimal digits; validate with ISHEX2 before conversion.")
],
[
example("Decode a form",'''K OUT
D DECODEFORM^MIOFNC("name=Ada+Lovelace&tag=%7B%7D",.OUT)''',[('OUT("name")',"Ada Lovelace"),('OUT("tag")',"{}")],"A plus represents a space and %7B%7D decodes to braces."),
example("Preserve duplicate keys",'''K OUT
D DECODEFORM^MIOFNC("tag=M&tag=JSON&tag=native",.OUT)''',[('OUT("tag")',"M"),('OUT("tag",0)',"3"),('OUT("tag",1)',"M"),('OUT("tag",2)',"JSON"),('OUT("tag",3)',"native")],"The scalar remains the first value. The numbered children preserve every occurrence after duplication starts."),
example("Decode a component",'''S TEXT=$$URLDEC^MIOFNC("two+words%21")''',[("TEXT","two words!")],"This function decodes form-style components, not an entire URL or arbitrary URI path."),
example("Malformed percent escape",'''S TEXT=$$URLDEC^MIOFNC("x%ZZ")''',[("TEXT","x%ZZ")],"Invalid percent hex is preserved. The helper does not reject malformed input.")
],
["For security-sensitive parameters, enforce allowed names, character sets, total size, repeated-key policy and value type. The helper is a decoder rather than a validator.",
"Legacy semicolons are separators. Use %3B for a literal semicolon in a value. Empty names are discarded; missing equals means an empty value.",
"Percent decoding yields bytes. Decide the character encoding at your application boundary and validate UTF-8 if that is your chosen input format. Never accept decoded paths or references without independent validation."],
[("Form API contract","/reference/miofnc-decodeform"),("JSON utility","/utilities/json"),("Request handling guide","/docs/request")])

page("helpers","MIOUTIL","MIOUTIL: everyday M helpers",
"Small routines for text, numeric conversions, durations and non-secret request identifiers. Import the routine into a native application without a web server.",
"MIOUTIL.m; the ESC helper delegates to MIOJSON2.m, which calls REPLACE back in MIOUTIL and uses standard YottaDB conversion routines. The independent examples below require only MIOUTIL.m.",
[
("$$TRIM^MIOUTIL(S)","Removes leading and trailing ASCII spaces, not arbitrary Unicode whitespace."),
("$$LOW^MIOUTIL(S) / $$LC^MIOUTIL(S)","YottaDB lowercase conversion. LC applies $GET; LOW expects S."),
("$$REPLACE^MIOUTIL(S,F,T)","Replace occurrences of substring F with T. Supply a nonempty search string and bound output."),
("$$DEC2HEX^MIOUTIL(N) / $$HEX^MIOUTIL(N,W)","Lowercase hex for nonnegative integer N. HEX pads to at least W places. The pinned DEC2HEX width argument has a faulty loop; omit it."),
("$$HEX2DEC^MIOUTIL(HX)","Convert hexadecimal text to decimal, -1 for empty or invalid input."),
("$$PAD2^MIOUTIL(N) / $$SEC2HMS^MIOUTIL(S)","Zero-pad a nonnegative value below ten; format nonnegative duration seconds as hours:minutes:seconds (can exceed 24 hours)."),
("$$UUID^MIOUTIL()","Pseudo-UUID with 8-4-4-4-12 hex format from $RANDOM. Neither a cryptographic ID nor guaranteed RFC UUID version/variant."),
("$$NOWISO^MIOUTIL() / $$ISO8601^MIOUTIL()","Local $HOROLOG-derived timestamp formatting. NOWISO adds Z despite not establishing UTC; do not use as authoritative UTC time without timezone handling."),
("$$NOWMS^MIOUTIL() / $$EPOCHS^MIOUTIL() / $$EPOCHMS^MIOUTIL()","Coarse seconds-derived time helpers; NOWMS is milliseconds since local midnight, not epoch. Epoch-style results depend on $HOROLOG local timezone; not high-resolution or monotonic."),
("$$URLE^MIOUTIL(S) / $$URLDEC^MIOUTIL(S)","Legacy form-style encode/decode. Use only bounded ASCII inputs; decoder has permissive invalid-hex behavior. Prefer MIOFNC for validated percent pairs."),
("$$UTF8ENC^MIOUTIL(CP)","Constructs encoded bytes from numeric codepoint, rejecting surrogate/out-of-range values; implementation is character-mode sensitive."),
("$$READFILE^MIOUTIL(PATH,.OUT,.ERR)","Read lines of a trusted local text file; returns 1/0 for open success/failure. OUT not cleared automatically. Device and file handling must be managed by caller.")
],
[
example("Trim and lowercase text",'''S TEXT=$$LOW^MIOUTIL($$TRIM^MIOUTIL("  Hello M  "))''',[("TEXT","hello m")],"TRIM removes only spaces, preserving internal whitespace."),
example("Replace a substring",'''S TEXT=$$REPLACE^MIOUTIL("a-b-b","b","M")''',[("TEXT","a-M-M")],"The source implementation uses piece operations; keep the delimiter nonempty."),
example("Convert hexadecimal",'''S HEX=$$HEX^MIOUTIL(255,4)
S VALUE=$$HEX2DEC^MIOUTIL("00ff")''',[("HEX","00ff"),("$$DEC2HEX^MIOUTIL(255)","ff"),("VALUE","255"),('$$HEX2DEC^MIOUTIL("zz")',"-1")],"For padding, use HEX rather than the pinned DEC2HEX width parameter. Only use nonnegative integral input."),
example("Format a duration",'''S TIME=$$SEC2HMS^MIOUTIL(3661)''',[("TIME","01:01:01")],"Suitable for a duration display, not a calendar or UTC timestamp."),
example("Generate a non-secret identifier",'''S ID=$$UUID^MIOUTIL()''',[("$LENGTH(ID)","36"),('$LENGTH(ID,"-")',"5")],"The actual value changes each call; the output here verifies only the stable shape. Not for sessions, recovery tokens, passwords or secrets.")
],
["The pseudo-UUID uses $RANDOM and does not guarantee uniqueness; use a maintained cryptographically secure generator for sensitive identifiers.",
"Time helpers depend on $HOROLOG; avoid treating NOWISO's Z suffix as proof of UTC, or NOWMS/EPOCHMS as precision timing. Use explicit timezone normalization and suitable runtime clocks for those requirements.",
"Use fresh output arrays and trusted paths for READFILE. It is a text line reader, not a MAXSTRING-safe binary file stream. Restore the desired I/O device after the call and handle open/read errors.",
"Encoding helpers are legacy source-pinned convenience routines. Prefer the dedicated form decoder for percent-encoded form components, and verify binary/UTF-8 behavior in the intended YottaDB mode."],
[("Form and URL decoding","/utilities/forms"),("JSON codec","/utilities/json"),("Engineering compatibility","/engineering/compatibility")])

# Generate HTML and native assertions from the same sample specification.
def source(r):
    return f'https://github.com/aa-87/MIOWS/blob/{PIN}/routines/{r}.m'
tests=[]
for n,p in enumerate(P,1):
    name="util-"+p["slug"]
    s=['{{> head}}','<div class="docshell">{{> utilnav}}<article class="docbody utility-body">',
       '<p class="eyebrow">Standalone utilities / '+h(p["routine"])+'</p>',
       '<h1>'+h(p["title"])+'</h1>','<p class="lead">'+h(p["lead"])+'</p>',
       '<p class="note">Source-pinned reference · <a href="'+source(p["routine"])+'">'+h(p["routine"])+'.m @ '+PIN[:7]+' ↗</a> · <a href="/utilities#utility-setup">Setup</a></p>',
       '<h2 id="dependencies">Dependencies and setup</h2><p class="utility-dependency">'+h(p["dependency"])+'</p>',
       '<h2 id="signature">Entry points and contracts</h2><div class="table-scroll"><table><thead><tr><th scope="col">Signature</th><th scope="col">Arguments, return values and behavior</th></tr></thead><tbody>']
    if p["slug"]=="json":
        s.insert(7,'<p class="note">Codec source: <a href="'+source("MIOJSON1")+'">MIOJSON1.m</a> · <a href="'+source("MIOJSON2")+'">MIOJSON2.m</a> · <a href="'+source("MIOUTIL")+'">MIOUTIL.m</a></p>')
    for sig,desc in p["signatures"]:
        s.append('<tr><td>'+code(sig)+'</td><td>'+h(desc)+'</td></tr>')
    s+=['</tbody></table></div>','<h2 id="examples">Examples and expected output</h2>',
        '<p>Copy the M commands into an initialized, disposable YottaDB direct-mode session. Each transcript shows the expected result of the fixed commands, not output from a live public shell. A blank line represents an empty string.</p>']
    for j,e in enumerate(p["examples"],1):
        eid=f"example-{j}"
        s.append(f'<section class="utility-example" id="{eid}"><h3>{h(e["name"])}</h3>')
        # Intro normally plain text, except the named-template fixture contains literal code markup.
        if e["intro"]: s.append('<p>'+ (e["intro"] if e["name"]=="Named templates and layouts" else h(e["intro"]))+'</p>')
        commands=e["setup"]+["W "+expr+",!" for expr,out in e["checks"]]
        s.append('<pre class="utility-command"><code>'+h("\n".join(commands))+'</code></pre>')
        s.append('<div class="terminal utility-terminal" role="region" aria-label="'+h(e["name"])+' expected output"><div class="terminalbar"><span>YDB&gt; direct mode</span><span>Expected output</span></div><pre class="utility-output"><code>')
        for expr,out in e["checks"]:
            s.append('<span class="utility-prompt">YDB&gt; W '+h(expr)+',!</span>\n<span class="utility-result">'+h(out)+'</span>')
        s.append('</code></pre></div></section>')
        label=f"U{n}C{j}"
        # Each independent native test has only known locals; protect EN^MIOJSON1's A iterator.
        t=[label,' NEW A,CONF,CTX,TOK,OUT,ERR,CHUNKS,REF,ARR,OBJ,ERRORS,JSON,OK,DIGEST,RAW,MAC,HASHCTX,ACCEPT,TEXT,HEX,VALUE,TIME,ID,TXT']
        t+=[' '+cmd for cmd in e["setup"]]
        for k,(expr,out) in enumerate(e["checks"],1):
            # Assertions check exactly the same expressions shown in the terminal.
            t.append(f' DO EQ^MIOTASSERT({expr},{mquote(out)},{mquote(p["slug"]+" example "+str(j)+" result "+str(k))})')
        if e["name"]=="Compile once, render twice":
            t+=[' SET CTX("name")="Grace"',' DO EVAL^MIOTPL(.TOK,.CONF,.CTX,.OUT,.ERR)',' DO EQ^MIOTASSERT($DATA(ERR),0,"second evaluation error")',' DO EQ^MIOTASSERT(OUT,"Hello Grace","second evaluation")']
        t.append(" QUIT")
        tests.append((label,t))
    s+=['<h2 id="limitations">Usage and limitations</h2><ul>']+['<li>'+h(x)+'</li>' for x in p["notes"]]+['</ul>','<h2 id="related">Related resources</h2><div class="resource">']
    for text,url in p["related"]:s.append('<a href="'+url+'">'+h(text)+' →</a>')
    s+=['</div></article></div>','{{> foot}}']
    emit("templates/"+name+".html","\n".join(s)+"\n")
r=['MIOWEBUT ; Standalone examples: run in an isolated development database',' DO EXAMPLES',' WRITE "MIOWEBUT complete",!',' QUIT','EXAMPLES']
r+=[' DO '+label for label,_ in tests]+[' QUIT']
for _,t in tests:r+=t
r+=['ROUTES(CONF)',' NEW A,I,N,S,OK,P,H,R,DATA,OUT,ERR',' DO CAT^MIOWEBU(.A)',' SET N=0,I=0',' FOR  SET I=$ORDER(A(I)) QUIT:\'I  DO',' . SET N=N+1,S=A(I,"slug")',' . DO EQ^MIOTASSERT($$LOOK^MIOWEBU(S,.A),I,"utility lookup "_S)',' . KILL P,H,R,DATA,OUT,ERR',' . SET OK=$$MATCH^MIOROUTE("GET","/utilities/"_S,.P,.H,.R)',' . DO EQ^MIOTASSERT(OK,1,"utility route "_S)',' . DO EQ^MIOTASSERT($GET(H),"DETAIL^MIOWEBU","utility handler "_S)',' . SET DATA("title")=A(I,"title"),DATA("version")="1.0"',' . DO META^MIOWEBR("util-"_S,.DATA)',' . DO EQ^MIOTASSERT(DATA("canonical"),"https://mumps.io/utilities/"_S,"utility canonical "_S)',' . DO RENDER^MIOTPL("util-"_S,.CONF,.DATA,.OUT,.ERR)',' . DO EQ^MIOTASSERT($DATA(ERR),0,"utility render "_S)',' . DO EQ^MIOTASSERT((OUT["Expected output"),1,"utility terminal "_S)',' DO EQ^MIOTASSERT(N,8,"utility guide count")',' DO EQ^MIOTASSERT($$LOOK^MIOWEBU("unknown",.A),0,"utility lookup miss")',' KILL P,H,R',' SET OK=$$MATCH^MIOROUTE("GET","/utilities",.P,.H,.R)',' DO EQ^MIOTASSERT(OK,1,"utility index route")',' DO EQ^MIOTASSERT($GET(H),"INDEX^MIOWEBU","utility index handler")',' QUIT']
emit("routines/MIOWEBUT.m","\n".join(r)+"\n")
print("Generated",len(P),"guides and",len(tests),"native examples")
