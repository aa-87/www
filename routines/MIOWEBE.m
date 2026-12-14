MIOWEBE ; Fixed academy catalog and route handlers
 QUIT
REG(CONF)
 DO GET^MIO("/academy","INDEX^MIOWEBE")
 DO GET^MIO("/academy/:slug","DETAIL^MIOWEBE")
 QUIT
CAT(A)
 KILL A
 SET A(1,"slug")="install",A(1,"title")="Prepare an isolated YottaDB environment"
 SET A(2,"slug")="startup",A(2,"title")="Choose background or foreground startup"
 SET A(3,"slug")="configuration",A(3,"title")="Inspect native configuration"
 SET A(4,"slug")="registration",A(4,"title")="Register a separate application"
 SET A(5,"slug")="handler",A(5,"title")="Understand the handler contract"
 SET A(6,"slug")="methods",A(6,"title")="Choose the HTTP method"
 SET A(7,"slug")="parameters",A(7,"title")="Read path parameters"
 SET A(8,"slug")="precedence",A(8,"title")="Trace route precedence"
 SET A(9,"slug")="query",A(9,"title")="Read and bound query parameters"
 SET A(10,"slug")="headers",A(10,"title")="Inspect headers without trusting them"
 SET A(11,"slug")="body",A(11,"title")="Handle bounded request bodies"
 SET A(12,"slug")="responses",A(12,"title")="Select status and response type"
 SET A(13,"slug")="render",A(13,"title")="Render a named page"
 SET A(14,"slug")="interpolation",A(14,"title")="Interpolate context values"
 SET A(15,"slug")="escaping",A(15,"title")="Distinguish escaping and execution safety"
 SET A(16,"slug")="sections",A(16,"title")="Render conditional sections"
 SET A(17,"slug")="lists",A(17,"title")="Render numeric lists"
 SET A(18,"slug")="partials",A(18,"title")="Share layout fragments"
 SET A(19,"slug")="inheritance",A(19,"title")="Compose pages with inheritance"
 SET A(20,"slug")="cache",A(20,"title")="Manage template caching"
 SET A(21,"slug")="tree",A(21,"title")="Model records in multidimensional arrays"
 SET A(22,"slug")="json",A(22,"title")="Serialize bounded response objects"
 SET A(23,"slug")="forms",A(23,"title")="Decode and validate form data"
 SET A(24,"slug")="crud",A(24,"title")="Design a local CRUD service"
 SET A(25,"slug")="pagination",A(25,"title")="Paginate a synthetic collection"
 SET A(26,"slug")="redirects",A(26,"title")="Redirect after a successful mutation"
 SET A(27,"slug")="upgrade",A(27,"title")="Understand the WebSocket upgrade"
 SET A(28,"slug")="message",A(28,"title")="Handle one message"
 SET A(29,"slug")="persistent",A(29,"title")="Choose connection lifetime"
 SET A(30,"slug")="counter",A(30,"title")="Coordinate shared state"
 SET A(31,"slug")="limits",A(31,"title")="Bound frames and idle time"
 SET A(32,"slug")="client",A(32,"title")="Design a resilient client"
 SET A(33,"slug")="trust",A(33,"title")="Define trust boundaries"
 SET A(34,"slug")="api-keys",A(34,"title")="Use API keys for service access"
 SET A(35,"slug")="rbac",A(35,"title")="Apply route authorization"
 SET A(36,"slug")="jwt",A(36,"title")="Understand JWT verification"
 SET A(37,"slug")="origins",A(37,"title")="Separate origin controls from identity"
 SET A(38,"slug")="template-safety",A(38,"title")="Keep MIOTPL input trusted"
 SET A(39,"slug")="resource-limits",A(39,"title")="Set resource boundaries"
 SET A(40,"slug")="error-disclosure",A(40,"title")="Return safe errors"
 SET A(41,"slug")="lifecycle",A(41,"title")="Follow the request lifecycle"
 SET A(42,"slug")="init",A(42,"title")="Inspect initialization safely"
 SET A(43,"slug")="trie",A(43,"title")="Inspect compiled matching"
 SET A(44,"slug")="streaming",A(44,"title")="Iterate request-owned chunks"
 SET A(45,"slug")="regression",A(45,"title")="Read compatibility and regression contracts"
 SET A(46,"slug")="proxy",A(46,"title")="Put the listener behind TLS"
 SET A(47,"slug")="static",A(47,"title")="Serve only intended public files"
 SET A(48,"slug")="operations",A(48,"title")="Observe without oversharing"
 SET A(49,"slug")="release",A(49,"title")="Pin, test and roll back releases"
 SET A(50,"slug")="capstone",A(50,"title")="Ship a small read-only application"
 QUIT
LOOK(S,A)
 NEW I,F
 SET I=0,F=0
 IF $ZLENGTH(S)>40 QUIT 0
 FOR  SET I=$ORDER(A(I)) QUIT:'I  QUIT:F  IF S=A(I,"slug") SET F=I
 QUIT F
INDEX(DEV,CONF,REQ,CTX)
 DO PAGE^MIOWEB(.DEV,.CONF,.CTX,"academy","MIOWS Developer Academy","50 lessons for intermediate and advanced M developers")
 QUIT
DETAIL(DEV,CONF,REQ,CTX)
 NEW A,S,I
 SET S=$$PARAM^MIO(.REQ,"slug","")
 DO CAT(.A)
 SET I=$$LOOK(S,.A)
 IF 'I DO TEXT^MIO(.DEV,.CONF,.CTX,"Lesson not found",404) QUIT
 DO PAGE^MIOWEB(.DEV,.CONF,.CTX,"ac-"_A(I,"slug"),A(I,"title"),"MIOWS Developer Academy lesson")
 QUIT
