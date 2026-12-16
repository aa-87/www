MIOWEBR ; Release metadata and fixed discovery endpoints
 QUIT
REG(CONF)
 DO GET^MIO("/robots.txt","ROBOTS^MIOWEBR")
 DO GET^MIO("/sitemap.xml","SITEMAP^MIOWEBR")
 DO GET^MIO("/llms.txt","LLMS^MIOWEBR")
 DO GET^MIO("/llms-full.txt","FULL^MIOWEBR")
 DO GET^MIO("/privacy","PRIVACY^MIOWEBR")
 QUIT
CAT(A)
 KILL A
 SET A(1,"template")="home",A(1,"path")="/"
 SET A(2,"template")="start",A(2,"path")="/start"
 SET A(3,"template")="guide",A(3,"path")="/guide"
 SET A(4,"template")="examples",A(4,"path")="/examples"
 SET A(5,"template")="about",A(5,"path")="/about"
 SET A(6,"template")="lab",A(6,"path")="/lab"
 SET A(7,"template")="reference",A(7,"path")="/reference"
 SET A(8,"template")="academy",A(8,"path")="/academy"
 SET A(9,"template")="engineering",A(9,"path")="/engineering"
 SET A(10,"template")="privacy",A(10,"path")="/privacy"
 SET A(11,"template")="doc-getting-started",A(11,"path")="/docs/getting-started"
 SET A(12,"template")="doc-api",A(12,"path")="/docs/api"
 SET A(13,"template")="doc-routing",A(13,"path")="/docs/routing"
 SET A(14,"template")="doc-request",A(14,"path")="/docs/request"
 SET A(15,"template")="doc-response",A(15,"path")="/docs/response"
 SET A(16,"template")="doc-miotpl",A(16,"path")="/docs/miotpl"
 SET A(17,"template")="doc-template-context",A(17,"path")="/docs/template-context"
 SET A(18,"template")="doc-architecture",A(18,"path")="/docs/architecture"
 SET A(19,"template")="doc-compatibility",A(19,"path")="/docs/compatibility"
 SET A(20,"template")="doc-testing",A(20,"path")="/docs/testing"
 SET A(21,"template")="doc-deployment",A(21,"path")="/docs/deployment"
 SET A(22,"template")="doc-api-stability",A(22,"path")="/docs/api-stability"
 SET A(23,"template")="doc-recipes",A(23,"path")="/docs/recipes"
 SET A(24,"template")="doc-llm-guide",A(24,"path")="/docs/llm-guide"
 SET A(25,"template")="doc-prompts",A(25,"path")="/docs/prompts"
 SET A(26,"template")="doc-mioauth-key-model",A(26,"path")="/docs/mioauth-key-model"
 SET A(27,"template")="ref-mio-entry",A(27,"path")="/reference/mio-entry"
 SET A(28,"template")="ref-mio-start",A(28,"path")="/reference/mio-start"
 SET A(29,"template")="ref-mio-serve",A(29,"path")="/reference/mio-serve"
 SET A(30,"template")="ref-mio-stop",A(30,"path")="/reference/mio-stop"
 SET A(31,"template")="ref-mio-bootconf",A(31,"path")="/reference/mio-bootconf"
 SET A(32,"template")="ref-mio-initx",A(32,"path")="/reference/mio-initx"
 SET A(33,"template")="ref-mio-get",A(33,"path")="/reference/mio-get"
 SET A(34,"template")="ref-mio-post",A(34,"path")="/reference/mio-post"
 SET A(35,"template")="ref-mio-put",A(35,"path")="/reference/mio-put"
 SET A(36,"template")="ref-mio-patch",A(36,"path")="/reference/mio-patch"
 SET A(37,"template")="ref-mio-delete",A(37,"path")="/reference/mio-delete"
 SET A(38,"template")="ref-mio-head",A(38,"path")="/reference/mio-head"
 SET A(39,"template")="ref-mio-ws",A(39,"path")="/reference/mio-ws"
 SET A(40,"template")="ref-mio-route",A(40,"path")="/reference/mio-route"
 SET A(41,"template")="ref-mio-param",A(41,"path")="/reference/mio-param"
 SET A(42,"template")="ref-mio-query",A(42,"path")="/reference/mio-query"
 SET A(43,"template")="ref-mio-header",A(43,"path")="/reference/mio-header"
 SET A(44,"template")="ref-mio-body",A(44,"path")="/reference/mio-body"
 SET A(45,"template")="ref-mio-text",A(45,"path")="/reference/mio-text"
 SET A(46,"template")="ref-mio-html",A(46,"path")="/reference/mio-html"
 SET A(47,"template")="ref-mio-json",A(47,"path")="/reference/mio-json"
 SET A(48,"template")="ref-mio-redirect",A(48,"path")="/reference/mio-redirect"
 SET A(49,"template")="ref-mio-render",A(49,"path")="/reference/mio-render"
 SET A(50,"template")="ref-miotpl-render",A(50,"path")="/reference/miotpl-render"
 SET A(51,"template")="ref-miotpl-renderany",A(51,"path")="/reference/miotpl-renderany"
 SET A(52,"template")="ref-miotpl-renderpage",A(52,"path")="/reference/miotpl-renderpage"
 SET A(53,"template")="ref-miotpl-renderlayout",A(53,"path")="/reference/miotpl-renderlayout"
 SET A(54,"template")="ref-miotpl-start",A(54,"path")="/reference/miotpl-start"
 SET A(55,"template")="ref-miotpl-precompile",A(55,"path")="/reference/miotpl-precompile"
 SET A(56,"template")="ref-miohttp-bodyopen",A(56,"path")="/reference/miohttp-bodyopen"
 SET A(57,"template")="ref-miohttp-bodynext",A(57,"path")="/reference/miohttp-bodynext"
 SET A(58,"template")="ref-miohttp-bodylen",A(58,"path")="/reference/miohttp-bodylen"
 SET A(59,"template")="ref-mioroute-match",A(59,"path")="/reference/mioroute-match"
 SET A(60,"template")="ref-miofnc-decodeform",A(60,"path")="/reference/miofnc-decodeform"
 SET A(61,"template")="ref-miows-sendtext",A(61,"path")="/reference/miows-sendtext"
 SET A(62,"template")="ref-contracts",A(62,"path")="/reference/contracts"
 SET A(63,"template")="ex-hello",A(63,"path")="/examples/hello"
 SET A(64,"template")="ex-rest",A(64,"path")="/examples/rest"
 SET A(65,"template")="ex-blog",A(65,"path")="/examples/blog"
 SET A(66,"template")="ex-contacts",A(66,"path")="/examples/contacts"
 SET A(67,"template")="ex-realtime",A(67,"path")="/examples/realtime"
 SET A(68,"template")="ex-secure",A(68,"path")="/examples/secure"
 SET A(69,"template")="ex-starter",A(69,"path")="/examples/starter"
 SET A(70,"template")="ex-mioos",A(70,"path")="/examples/mioos"
 SET A(71,"template")="ex-pocket-transfer",A(71,"path")="/examples/pocket-transfer"
 SET A(72,"template")="ac-install",A(72,"path")="/academy/install"
 SET A(73,"template")="ac-startup",A(73,"path")="/academy/startup"
 SET A(74,"template")="ac-configuration",A(74,"path")="/academy/configuration"
 SET A(75,"template")="ac-registration",A(75,"path")="/academy/registration"
 SET A(76,"template")="ac-handler",A(76,"path")="/academy/handler"
 SET A(77,"template")="ac-methods",A(77,"path")="/academy/methods"
 SET A(78,"template")="ac-parameters",A(78,"path")="/academy/parameters"
 SET A(79,"template")="ac-precedence",A(79,"path")="/academy/precedence"
 SET A(80,"template")="ac-query",A(80,"path")="/academy/query"
 SET A(81,"template")="ac-headers",A(81,"path")="/academy/headers"
 SET A(82,"template")="ac-body",A(82,"path")="/academy/body"
 SET A(83,"template")="ac-responses",A(83,"path")="/academy/responses"
 SET A(84,"template")="ac-render",A(84,"path")="/academy/render"
 SET A(85,"template")="ac-interpolation",A(85,"path")="/academy/interpolation"
 SET A(86,"template")="ac-escaping",A(86,"path")="/academy/escaping"
 SET A(87,"template")="ac-sections",A(87,"path")="/academy/sections"
 SET A(88,"template")="ac-lists",A(88,"path")="/academy/lists"
 SET A(89,"template")="ac-partials",A(89,"path")="/academy/partials"
 SET A(90,"template")="ac-inheritance",A(90,"path")="/academy/inheritance"
 SET A(91,"template")="ac-cache",A(91,"path")="/academy/cache"
 SET A(92,"template")="ac-tree",A(92,"path")="/academy/tree"
 SET A(93,"template")="ac-json",A(93,"path")="/academy/json"
 SET A(94,"template")="ac-forms",A(94,"path")="/academy/forms"
 SET A(95,"template")="ac-crud",A(95,"path")="/academy/crud"
 SET A(96,"template")="ac-pagination",A(96,"path")="/academy/pagination"
 SET A(97,"template")="ac-redirects",A(97,"path")="/academy/redirects"
 SET A(98,"template")="ac-upgrade",A(98,"path")="/academy/upgrade"
 SET A(99,"template")="ac-message",A(99,"path")="/academy/message"
 SET A(100,"template")="ac-persistent",A(100,"path")="/academy/persistent"
 SET A(101,"template")="ac-counter",A(101,"path")="/academy/counter"
 SET A(102,"template")="ac-limits",A(102,"path")="/academy/limits"
 SET A(103,"template")="ac-client",A(103,"path")="/academy/client"
 SET A(104,"template")="ac-trust",A(104,"path")="/academy/trust"
 SET A(105,"template")="ac-api-keys",A(105,"path")="/academy/api-keys"
 SET A(106,"template")="ac-rbac",A(106,"path")="/academy/rbac"
 SET A(107,"template")="ac-jwt",A(107,"path")="/academy/jwt"
 SET A(108,"template")="ac-origins",A(108,"path")="/academy/origins"
 SET A(109,"template")="ac-template-safety",A(109,"path")="/academy/template-safety"
 SET A(110,"template")="ac-resource-limits",A(110,"path")="/academy/resource-limits"
 SET A(111,"template")="ac-error-disclosure",A(111,"path")="/academy/error-disclosure"
 SET A(112,"template")="ac-lifecycle",A(112,"path")="/academy/lifecycle"
 SET A(113,"template")="ac-init",A(113,"path")="/academy/init"
 SET A(114,"template")="ac-trie",A(114,"path")="/academy/trie"
 SET A(115,"template")="ac-streaming",A(115,"path")="/academy/streaming"
 SET A(116,"template")="ac-regression",A(116,"path")="/academy/regression"
 SET A(117,"template")="ac-proxy",A(117,"path")="/academy/proxy"
 SET A(118,"template")="ac-static",A(118,"path")="/academy/static"
 SET A(119,"template")="ac-operations",A(119,"path")="/academy/operations"
 SET A(120,"template")="ac-release",A(120,"path")="/academy/release"
 SET A(121,"template")="ac-capstone",A(121,"path")="/academy/capstone"
 SET A(122,"template")="eng-tests",A(122,"path")="/engineering/tests"
 SET A(123,"template")="eng-compatibility",A(123,"path")="/engineering/compatibility"
 SET A(124,"template")="eng-performance",A(124,"path")="/engineering/performance"
 SET A(125,"template")="eng-security",A(125,"path")="/engineering/security"
 SET A(126,"template")="eng-architecture",A(126,"path")="/engineering/architecture"
 SET A(127,"template")="eng-releases",A(127,"path")="/engineering/releases"
 SET A(128,"template")="eng-llm",A(128,"path")="/engineering/llm"
 SET A(129,"template")="eng-readiness",A(129,"path")="/engineering/readiness"
 SET A(130,"template")="utilities",A(130,"path")="/utilities"
 SET A(131,"template")="util-miotpl",A(131,"path")="/utilities/miotpl"
 SET A(132,"template")="util-miotpl-advanced",A(132,"path")="/utilities/miotpl-advanced"
 SET A(133,"template")="util-json",A(133,"path")="/utilities/json"
 SET A(134,"template")="util-sha256",A(134,"path")="/utilities/sha256"
 SET A(135,"template")="util-sha1",A(135,"path")="/utilities/sha1"
 SET A(136,"template")="util-base64url",A(136,"path")="/utilities/base64url"
 SET A(137,"template")="util-forms",A(137,"path")="/utilities/forms"
 SET A(138,"template")="util-helpers",A(138,"path")="/utilities/helpers"
 QUIT
META(NAME,DATA)
 NEW A,I,P
 KILL DATA("canonical"),DATA("noindex")
 DO CAT(.A)
 SET I=0,P=""
 FOR  SET I=$ORDER(A(I)) QUIT:'I  QUIT:P'=""  IF NAME=A(I,"template") SET P=A(I,"path")
 IF P="" SET DATA("noindex")=1 QUIT
 SET DATA("canonical")="https://mumps.io"_P
 QUIT
PRIVACY(DEV,CONF,REQ,CTX)
 DO PAGE^MIOWEB(.DEV,.CONF,.CTX,"privacy","Privacy and local preferences","How MUMPS.IO handles browser preferences and deployment data")
 QUIT
XML(OUT)
 NEW A,I
 DO CAT(.A)
 SET OUT="<?xml version=""1.0"" encoding=""UTF-8""?>"_$CHAR(10)
 SET OUT=OUT_"<urlset xmlns=""http://www.sitemaps.org/schemas/sitemap/0.9"">"_$CHAR(10)
 SET I=0 FOR  SET I=$ORDER(A(I)) QUIT:'I  SET OUT=OUT_"<url><loc>https://mumps.io"_A(I,"path")_"</loc></url>"_$CHAR(10)
 SET OUT=OUT_"</urlset>"_$CHAR(10)
 QUIT
SITEMAP(DEV,CONF,REQ,CTX)
 NEW OUT,HEAD
 DO XML(.OUT)
 SET HEAD("Content-Type")="application/xml; charset=utf-8"
 DO RESPX^MIOHTTP(.DEV,.CONF,200,.HEAD,OUT,$GET(CTX("request_id")),.CTX)
 QUIT
ROBOTS(DEV,CONF,REQ,CTX)
 NEW OUT
 DO ROBOTXT(.OUT)
 DO TEXT^MIO(.DEV,.CONF,.CTX,OUT)
 QUIT
LLMS(DEV,CONF,REQ,CTX)
 NEW OUT
 DO CONTEXT(.OUT,0)
 DO TEXT^MIO(.DEV,.CONF,.CTX,OUT)
 QUIT
FULL(DEV,CONF,REQ,CTX)
 NEW OUT
 DO CONTEXT(.OUT,1)
 DO TEXT^MIO(.DEV,.CONF,.CTX,OUT)
 QUIT
ROBOTXT(OUT)
 SET OUT=""
 SET OUT=OUT_"User-agent: *"_$CHAR(10)
 SET OUT=OUT_"Disallow: /lab/run"_$CHAR(10)
 SET OUT=OUT_"Disallow: /lab/sample/"_$CHAR(10)
 SET OUT=OUT_"Disallow: /lab/socket"_$CHAR(10)
 SET OUT=OUT_"Disallow: /examples/live/hello"_$CHAR(10)
 SET OUT=OUT_"Disallow: /examples/live/rest"_$CHAR(10)
 SET OUT=OUT_"Sitemap: https://mumps.io/sitemap.xml"_$CHAR(10)
 QUIT
CONTEXT(OUT,FULL)
 SET OUT=""
 SET OUT=OUT_"# MUMPS.IO"_$CHAR(10)
 SET OUT=OUT_""_$CHAR(10)
 SET OUT=OUT_"> Developer portal for MIOWS, the native HTTP/1.1 and WebSocket server for YottaDB M developers."_$CHAR(10)
 SET OUT=OUT_""_$CHAR(10)
 SET OUT=OUT_"Website version: 1.0. Upstream source pin: 89eddb3a664b3e3e8f6f957beb4a71d4b0511555."_$CHAR(10)
 SET OUT=OUT_"Audience: intermediate and advanced M developers."_$CHAR(10)
 SET OUT=OUT_""_$CHAR(10)
 SET OUT=OUT_"## Core resources"_$CHAR(10)
 SET OUT=OUT_"- [Getting started](https://mumps.io/start): installation and first application."_$CHAR(10)
 SET OUT=OUT_"- [Documentation](https://mumps.io/guide): 16 pinned technical guides."_$CHAR(10)
 SET OUT=OUT_"- [API reference](https://mumps.io/reference): 35 entries and shared array contracts."_$CHAR(10)
 SET OUT=OUT_"- [Academy](https://mumps.io/academy): 50 lessons across eight modules."_$CHAR(10)
 SET OUT=OUT_"- [Laboratory](https://mumps.io/lab): bounded native demonstrations."_$CHAR(10)
 SET OUT=OUT_"- [Applications](https://mumps.io/examples): examples and downloadable starter."_$CHAR(10)
 SET OUT=OUT_"- [Engineering](https://mumps.io/engineering): dated CI evidence, compatibility and deployment guidance."_$CHAR(10)
 SET OUT=OUT_"- [Standalone utilities](https://mumps.io/utilities): eight source-pinned guides with native examples for templates, JSON, digests, Base64URL and general helpers."_$CHAR(10)
 SET OUT=OUT_"- [Expanded context](https://mumps.io/llms-full.txt): indexed portal resources."_$CHAR(10)
 SET OUT=OUT_"- [Pinned upstream LLM bundle](https://github.com/aa-87/MIOWS/blob/89eddb3a664b3e3e8f6f957beb4a71d4b0511555/llms-full.txt): authoritative source context."_$CHAR(10)
 SET OUT=OUT_""_$CHAR(10)
 SET OUT=OUT_"Use trusted handler references, template names and context; validate visitor data. Do not run tests on production databases. No independent security certification or measured public benchmark is claimed. Verify actual runtime behavior."_$CHAR(10)
 IF 'FULL QUIT
 SET OUT=OUT_""_$CHAR(10)
 SET OUT=OUT_"## Technical guide URLs"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/docs/getting-started"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/docs/api"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/docs/routing"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/docs/request"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/docs/response"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/docs/miotpl"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/docs/template-context"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/docs/architecture"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/docs/compatibility"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/docs/testing"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/docs/deployment"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/docs/api-stability"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/docs/recipes"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/docs/llm-guide"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/docs/prompts"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/docs/mioauth-key-model"_$CHAR(10)
 SET OUT=OUT_""_$CHAR(10)
 SET OUT=OUT_"## Public and advanced API entries"_$CHAR(10)
 SET OUT=OUT_"- ^MIO: D ^MIO - https://mumps.io/reference/mio-entry"_$CHAR(10)
 SET OUT=OUT_"- start^MIO: D start^MIO(PORT,APP) - https://mumps.io/reference/mio-start"_$CHAR(10)
 SET OUT=OUT_"- serve^MIO: D serve^MIO(PORT,APP) - https://mumps.io/reference/mio-serve"_$CHAR(10)
 SET OUT=OUT_"- stop^MIO: D stop^MIO - https://mumps.io/reference/mio-stop"_$CHAR(10)
 SET OUT=OUT_"- BOOTCONF^MIO: D BOOTCONF^MIO(.CONF) - https://mumps.io/reference/mio-bootconf"_$CHAR(10)
 SET OUT=OUT_"- INITX^MIO: S OK=$$INITX^MIO(.CONF,APP,.ERR,PORT) - https://mumps.io/reference/mio-initx"_$CHAR(10)
 SET OUT=OUT_"- GET^MIO: D GET^MIO(PATH,HANDLER,.META) - https://mumps.io/reference/mio-get"_$CHAR(10)
 SET OUT=OUT_"- POST^MIO: D POST^MIO(PATH,HANDLER,.META) - https://mumps.io/reference/mio-post"_$CHAR(10)
 SET OUT=OUT_"- PUT^MIO: D PUT^MIO(PATH,HANDLER,.META) - https://mumps.io/reference/mio-put"_$CHAR(10)
 SET OUT=OUT_"- PATCH^MIO: D PATCH^MIO(PATH,HANDLER,.META) - https://mumps.io/reference/mio-patch"_$CHAR(10)
 SET OUT=OUT_"- DELETE^MIO: D DELETE^MIO(PATH,HANDLER,.META) - https://mumps.io/reference/mio-delete"_$CHAR(10)
 SET OUT=OUT_"- HEAD^MIO: D HEAD^MIO(PATH,HANDLER,.META) - https://mumps.io/reference/mio-head"_$CHAR(10)
 SET OUT=OUT_"- WS^MIO: D WS^MIO(PATH,HANDLER,.META) - https://mumps.io/reference/mio-ws"_$CHAR(10)
 SET OUT=OUT_"- ROUTE^MIO: D ROUTE^MIO(METHOD,PATH,HANDLER,.META) - https://mumps.io/reference/mio-route"_$CHAR(10)
 SET OUT=OUT_"- PARAM^MIO: S VALUE=$$PARAM^MIO(.REQ,KEY,DEFAULT) - https://mumps.io/reference/mio-param"_$CHAR(10)
 SET OUT=OUT_"- QUERY^MIO: S VALUE=$$QUERY^MIO(.REQ,KEY,DEFAULT) - https://mumps.io/reference/mio-query"_$CHAR(10)
 SET OUT=OUT_"- HEADER^MIO: S VALUE=$$HEADER^MIO(.REQ,KEY,DEFAULT) - https://mumps.io/reference/mio-header"_$CHAR(10)
 SET OUT=OUT_"- BODY^MIO: S OK=$$BODY^MIO(.REQ,.OUT,.ERR,MAX) - https://mumps.io/reference/mio-body"_$CHAR(10)
 SET OUT=OUT_"- TEXT^MIO: D TEXT^MIO(.DEV,.CONF,.CTX,OUT,STATUS) - https://mumps.io/reference/mio-text"_$CHAR(10)
 SET OUT=OUT_"- HTML^MIO: D HTML^MIO(.DEV,.CONF,.CTX,OUT,STATUS) - https://mumps.io/reference/mio-html"_$CHAR(10)
 SET OUT=OUT_"- JSON^MIO: D JSON^MIO(.DEV,.CONF,.CTX,.OBJ,STATUS) - https://mumps.io/reference/mio-json"_$CHAR(10)
 SET OUT=OUT_"- REDIRECT^MIO: D REDIRECT^MIO(.DEV,.CONF,.CTX,LOCATION,STATUS) - https://mumps.io/reference/mio-redirect"_$CHAR(10)
 SET OUT=OUT_"- RENDER^MIO: D RENDER^MIO(.DEV,.CONF,.CTX,NAME,.DATA,.ERR,STATUS) - https://mumps.io/reference/mio-render"_$CHAR(10)
 SET OUT=OUT_"- RENDER^MIOTPL: D RENDER^MIOTPL(NAME,.CONF,.CTX,.OUT,.ERR) - https://mumps.io/reference/miotpl-render"_$CHAR(10)
 SET OUT=OUT_"- RENDERANY^MIOTPL: D RENDERANY^MIOTPL(IN,.CONF,.CTX,.OUT,.ERR) - https://mumps.io/reference/miotpl-renderany"_$CHAR(10)
 SET OUT=OUT_"- RENDERPAGE^MIOTPL: D RENDERPAGE^MIOTPL(PAGE,LAYOUT,.CONF,.CTX,.OUT,.ERR) - https://mumps.io/reference/miotpl-renderpage"_$CHAR(10)
 SET OUT=OUT_"- RENDERLAYOUT^MIOTPL: D RENDERLAYOUT^MIOTPL(LAYOUT,.CONF,.CTX,.OUT,.ERR) - https://mumps.io/reference/miotpl-renderlayout"_$CHAR(10)
 SET OUT=OUT_"- START^MIOTPL: D START^MIOTPL(.CONF) - https://mumps.io/reference/miotpl-start"_$CHAR(10)
 SET OUT=OUT_"- PRECOMPILE^MIOTPL: D PRECOMPILE^MIOTPL(.CONF) - https://mumps.io/reference/miotpl-precompile"_$CHAR(10)
 SET OUT=OUT_"- BODYOPEN^MIOHTTP: D BODYOPEN^MIOHTTP(.REQ,.CUR) - https://mumps.io/reference/miohttp-bodyopen"_$CHAR(10)
 SET OUT=OUT_"- BODYNEXT^MIOHTTP: S OK=$$BODYNEXT^MIOHTTP(.REQ,.CUR,.CH) - https://mumps.io/reference/miohttp-bodynext"_$CHAR(10)
 SET OUT=OUT_"- BODYLEN^MIOHTTP: S BYTES=$$BODYLEN^MIOHTTP(.REQ) - https://mumps.io/reference/miohttp-bodylen"_$CHAR(10)
 SET OUT=OUT_"- MATCH^MIOROUTE: S OK=$$MATCH^MIOROUTE(METHOD,PATH,.PARAMS,.HANDLER,.ROUTEPAT) - https://mumps.io/reference/mioroute-match"_$CHAR(10)
 SET OUT=OUT_"- DECODEFORM^MIOFNC: D DECODEFORM^MIOFNC(IN,.OUT) - https://mumps.io/reference/miofnc-decodeform"_$CHAR(10)
 SET OUT=OUT_"- SENDTEXT^MIOWS: D SENDTEXT^MIOWS(.DEV,TXT) - https://mumps.io/reference/miows-sendtext"_$CHAR(10)
 SET OUT=OUT_""_$CHAR(10)
 SET OUT=OUT_"## Academy curriculum"_$CHAR(10)
 SET OUT=OUT_"### MIOWS foundations"_$CHAR(10)
 SET OUT=OUT_"- Prepare an isolated YottaDB environment: https://mumps.io/academy/install"_$CHAR(10)
 SET OUT=OUT_"- Choose background or foreground startup: https://mumps.io/academy/startup"_$CHAR(10)
 SET OUT=OUT_"- Inspect native configuration: https://mumps.io/academy/configuration"_$CHAR(10)
 SET OUT=OUT_"- Register a separate application: https://mumps.io/academy/registration"_$CHAR(10)
 SET OUT=OUT_"- Understand the handler contract: https://mumps.io/academy/handler"_$CHAR(10)
 SET OUT=OUT_""_$CHAR(10)
 SET OUT=OUT_"### HTTP and routing"_$CHAR(10)
 SET OUT=OUT_"- Choose the HTTP method: https://mumps.io/academy/methods"_$CHAR(10)
 SET OUT=OUT_"- Read path parameters: https://mumps.io/academy/parameters"_$CHAR(10)
 SET OUT=OUT_"- Trace route precedence: https://mumps.io/academy/precedence"_$CHAR(10)
 SET OUT=OUT_"- Read and bound query parameters: https://mumps.io/academy/query"_$CHAR(10)
 SET OUT=OUT_"- Inspect headers without trusting them: https://mumps.io/academy/headers"_$CHAR(10)
 SET OUT=OUT_"- Handle bounded request bodies: https://mumps.io/academy/body"_$CHAR(10)
 SET OUT=OUT_"- Select status and response type: https://mumps.io/academy/responses"_$CHAR(10)
 SET OUT=OUT_""_$CHAR(10)
 SET OUT=OUT_"### Server-side rendering"_$CHAR(10)
 SET OUT=OUT_"- Render a named page: https://mumps.io/academy/render"_$CHAR(10)
 SET OUT=OUT_"- Interpolate context values: https://mumps.io/academy/interpolation"_$CHAR(10)
 SET OUT=OUT_"- Distinguish escaping and execution safety: https://mumps.io/academy/escaping"_$CHAR(10)
 SET OUT=OUT_"- Render conditional sections: https://mumps.io/academy/sections"_$CHAR(10)
 SET OUT=OUT_"- Render numeric lists: https://mumps.io/academy/lists"_$CHAR(10)
 SET OUT=OUT_"- Share layout fragments: https://mumps.io/academy/partials"_$CHAR(10)
 SET OUT=OUT_"- Compose pages with inheritance: https://mumps.io/academy/inheritance"_$CHAR(10)
 SET OUT=OUT_"- Manage template caching: https://mumps.io/academy/cache"_$CHAR(10)
 SET OUT=OUT_""_$CHAR(10)
 SET OUT=OUT_"### Data-driven applications"_$CHAR(10)
 SET OUT=OUT_"- Model records in multidimensional arrays: https://mumps.io/academy/tree"_$CHAR(10)
 SET OUT=OUT_"- Serialize bounded response objects: https://mumps.io/academy/json"_$CHAR(10)
 SET OUT=OUT_"- Decode and validate form data: https://mumps.io/academy/forms"_$CHAR(10)
 SET OUT=OUT_"- Design a local CRUD service: https://mumps.io/academy/crud"_$CHAR(10)
 SET OUT=OUT_"- Paginate a synthetic collection: https://mumps.io/academy/pagination"_$CHAR(10)
 SET OUT=OUT_"- Redirect after a successful mutation: https://mumps.io/academy/redirects"_$CHAR(10)
 SET OUT=OUT_""_$CHAR(10)
 SET OUT=OUT_"### Real-time applications"_$CHAR(10)
 SET OUT=OUT_"- Understand the WebSocket upgrade: https://mumps.io/academy/upgrade"_$CHAR(10)
 SET OUT=OUT_"- Handle one message: https://mumps.io/academy/message"_$CHAR(10)
 SET OUT=OUT_"- Choose connection lifetime: https://mumps.io/academy/persistent"_$CHAR(10)
 SET OUT=OUT_"- Coordinate shared state: https://mumps.io/academy/counter"_$CHAR(10)
 SET OUT=OUT_"- Bound frames and idle time: https://mumps.io/academy/limits"_$CHAR(10)
 SET OUT=OUT_"- Design a resilient client: https://mumps.io/academy/client"_$CHAR(10)
 SET OUT=OUT_""_$CHAR(10)
 SET OUT=OUT_"### Authentication and security"_$CHAR(10)
 SET OUT=OUT_"- Define trust boundaries: https://mumps.io/academy/trust"_$CHAR(10)
 SET OUT=OUT_"- Use API keys for service access: https://mumps.io/academy/api-keys"_$CHAR(10)
 SET OUT=OUT_"- Apply route authorization: https://mumps.io/academy/rbac"_$CHAR(10)
 SET OUT=OUT_"- Understand JWT verification: https://mumps.io/academy/jwt"_$CHAR(10)
 SET OUT=OUT_"- Separate origin controls from identity: https://mumps.io/academy/origins"_$CHAR(10)
 SET OUT=OUT_"- Keep MIOTPL input trusted: https://mumps.io/academy/template-safety"_$CHAR(10)
 SET OUT=OUT_"- Set resource boundaries: https://mumps.io/academy/resource-limits"_$CHAR(10)
 SET OUT=OUT_"- Return safe errors: https://mumps.io/academy/error-disclosure"_$CHAR(10)
 SET OUT=OUT_""_$CHAR(10)
 SET OUT=OUT_"### Server internals"_$CHAR(10)
 SET OUT=OUT_"- Follow the request lifecycle: https://mumps.io/academy/lifecycle"_$CHAR(10)
 SET OUT=OUT_"- Inspect initialization safely: https://mumps.io/academy/init"_$CHAR(10)
 SET OUT=OUT_"- Inspect compiled matching: https://mumps.io/academy/trie"_$CHAR(10)
 SET OUT=OUT_"- Iterate request-owned chunks: https://mumps.io/academy/streaming"_$CHAR(10)
 SET OUT=OUT_"- Read compatibility and regression contracts: https://mumps.io/academy/regression"_$CHAR(10)
 SET OUT=OUT_""_$CHAR(10)
 SET OUT=OUT_"### Production deployment"_$CHAR(10)
 SET OUT=OUT_"- Put the listener behind TLS: https://mumps.io/academy/proxy"_$CHAR(10)
 SET OUT=OUT_"- Serve only intended public files: https://mumps.io/academy/static"_$CHAR(10)
 SET OUT=OUT_"- Observe without oversharing: https://mumps.io/academy/operations"_$CHAR(10)
 SET OUT=OUT_"- Pin, test and roll back releases: https://mumps.io/academy/release"_$CHAR(10)
 SET OUT=OUT_"- Ship a small read-only application: https://mumps.io/academy/capstone"_$CHAR(10)
 SET OUT=OUT_""_$CHAR(10)
 SET OUT=OUT_"## Application and engineering resources"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/examples/hello"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/examples/rest"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/examples/blog"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/examples/contacts"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/examples/realtime"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/examples/secure"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/examples/starter"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/examples/mioos"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/examples/pocket-transfer"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/engineering/tests"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/engineering/compatibility"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/engineering/performance"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/engineering/security"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/engineering/architecture"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/engineering/releases"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/engineering/llm"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/engineering/readiness"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/utilities"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/utilities/miotpl"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/utilities/miotpl-advanced"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/utilities/json"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/utilities/sha256"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/utilities/sha1"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/utilities/base64url"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/utilities/forms"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/utilities/helpers"_$CHAR(10)
 SET OUT=OUT_"- https://mumps.io/reference/contracts"_$CHAR(10)
 SET OUT=OUT_""_$CHAR(10)
 SET OUT=OUT_"This is a navigation and interface summary, not a replacement for the complete upstream source or documentation."_$CHAR(10)
 QUIT
