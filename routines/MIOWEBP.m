MIOWEBP ; Public live playground adapted from MIOOS MIOPLGD (source pin in docs)
 ; No shared template library, file references, caller-owned roots or production keys.
 QUIT
REG(CONF)
 NEW ORIGIN
 ; Initialize only the native crypto constant tables before accepting requests.
 DO INIT^MIOSHA256
 DO GET^MIO("/playground","HOME^MIOWEBP")
 DO POST^MIO("/playground/run/:op","RUN^MIOWEBP")
 DO GET^MIO("/playground/socket-status","STATUS^MIOWEBP")
 SET ORIGIN=$ZTRNLNM("MIO_PLAYGROUND_WS_ORIGIN")
 SET CONF("playground","origin")=ORIGIN
 IF ORIGIN'="" DO
 . ; Preserve the fixed lab idle limit if it is also enabled.
 . SET CONF("websocket","idleTimeoutSeconds")=$SELECT($GET(CONF("lab","wsOrigin"))'="":5,1:15)
 . SET CONF("websocket","maxFrameBytes")=1024
 . SET CONF("websocket","maxMessageBytes")=1024
 . DO WS^MIO("/playground/socket","MESSAGE^MIOWEBP")
 QUIT
HOME(DEV,CONF,REQ,CTX)
 DO PAGE^MIOWEB(.DEV,.CONF,.CTX,"playground","MIOWS live playground","Experiment with native MIOTPL, JSON, WebSockets and JWT helpers.")
 QUIT
STATUS(DEV,CONF,REQ,CTX)
 DO REPLY(.DEV,.CONF,.CTX,$SELECT($GET(CONF("playground","origin"))="":"disabled",1:"enabled"),200)
 QUIT
RUN(DEV,CONF,REQ,CTX)
 NEW OP,BODY,FORM,OUT,ERR,OK,ORG,SITE
 SET OP=$$PARAM^MIO(.REQ,"op",""),ORG=$$HEADER^MIO(.REQ,"Origin"),SITE=$$HEADER^MIO(.REQ,"Sec-Fetch-Site")
 IF SITE'="",SITE'="same-origin",SITE'="none" DO REPLY(.DEV,.CONF,.CTX,"Cross-origin requests are disabled.",403) QUIT
 IF ORG'="",ORG'="https://mumps.io",ORG'="http://127.0.0.1:9080",ORG'="http://localhost:9080",ORG'=$GET(CONF("playground","origin")) DO REPLY(.DEV,.CONF,.CTX,"Origin denied.",403) QUIT
 IF $$HEADER^MIO(.REQ,"Content-Type")'="application/x-www-form-urlencoded" DO REPLY(.DEV,.CONF,.CTX,"Expected application/x-www-form-urlencoded.",415) QUIT
 IF '$$BODY^MIO(.REQ,.BODY,.ERR,24576) DO REPLY(.DEV,.CONF,.CTX,"Request exceeds playground body limit.",413) QUIT
 IF '$$FORM(BODY,.FORM,.ERR) DO REPLY(.DEV,.CONF,.CTX,ERR,400) QUIT
 IF OP="template",'$DATA(FORM("context")) DO REPLY(.DEV,.CONF,.CTX,"Context is required.",400) QUIT
 IF OP'="template",$DATA(FORM("context")) DO REPLY(.DEV,.CONF,.CTX,"Unexpected context field.",400) QUIT
 SET OK=$$PROCESS(OP,FORM("input"),$GET(FORM("context")),.OUT,.ERR)
 DO REPLY(.DEV,.CONF,.CTX,$SELECT(OK:OUT,1:ERR),$SELECT(OK:200,1:400))
 QUIT
REPLY(DEV,CONF,CTX,OUT,STATUS)
 NEW HEAD
 SET HEAD("Content-Type")="text/plain; charset=utf-8",HEAD("Cache-Control")="no-store",HEAD("X-Robots-Tag")="noindex",HEAD("X-Content-Type-Options")="nosniff"
 DO RESPX^MIOHTTP(.DEV,.CONF,STATUS,.HEAD,OUT,$GET(CTX("request_id")),.CTX)
 QUIT
FORM(BODY,A,ERR)
 NEW I,P,K,V,OK
 KILL A SET ERR="",OK=1
 IF '$$ASCII^MIOWEBPJ(BODY) SET ERR="Invalid form encoding." QUIT 0
 IF $LENGTH(BODY,"&")>2 SET ERR="Unexpected or duplicate form fields." QUIT 0
 FOR I=1:1:$LENGTH(BODY,"&") DO  QUIT:'OK
 . SET P=$PIECE(BODY,"&",I),K=$PIECE(P,"=",1),V=$PIECE(P,"=",2,99999)
 . IF (K'="input"&(K'="context"))!(P'["=") SET ERR="Unexpected form field.",OK=0 QUIT
 . IF $DATA(A(K)) SET ERR="Duplicate form field.",OK=0 QUIT
 . IF '$$PERCENT(V) SET ERR="Invalid percent encoding.",OK=0 QUIT
 . SET A(K)=$$URLDEC^MIOFNC(V)
 . IF '$$ASCII^MIOWEBPJ(A(K)) SET ERR="Only printable ASCII and whitespace are supported.",OK=0
 IF '$DATA(A("input")) SET ERR="Missing input.",OK=0
 QUIT OK
PERCENT(V)
 NEW P,OK
 SET P=1,OK=1
 FOR  SET P=$FIND(V,"%",P) QUIT:'P  DO  QUIT:'OK
 . IF '$$ISHEX2^MIOFNC($EXTRACT(V,P,P+1)) SET OK=0 QUIT
 . SET P=P+2
 QUIT OK
PROCESS(OP,INPUT,CONTEXT,OUT,ERR)
 NEW $ETRAP,$ESTACK
 SET $ETRAP="SET $ECODE="""" SET OUT="""",ERR=""Native operation failed."" QUIT 0"
 SET OUT="",ERR=""
 IF '$$ASCII^MIOWEBPJ(INPUT)!'$$ASCII^MIOWEBPJ(CONTEXT) SET ERR="Only printable ASCII and whitespace are supported." QUIT 0
 IF OP="template" QUIT $$TPL(INPUT,CONTEXT,.OUT,.ERR)
 IF OP="json-decode"!(OP="json-encode") QUIT $$JSON(OP,INPUT,.OUT,.ERR)
 IF OP="jwt-sign" QUIT $$SIGN(INPUT,.OUT,.ERR)
 IF OP="jwt-verify" QUIT $$VERIFY(INPUT,.OUT,.ERR)
 SET ERR="Unknown playground operation." QUIT 0
DECODE(TEXT,MODE,DATA,ERR)
 NEW E,OK
 KILL DATA SET ERR=""
 IF '$$CHECK^MIOWEBPJ(TEXT,MODE,.ERR) QUIT 0
 SET OK=$$DECODE^MIOJSON(TEXT,.DATA,.E)
 IF 'OK SET ERR="Native JSON decoder rejected this input." QUIT 0
 QUIT 1
TPL(TPL,TEXT,OUT,ERR)
 NEW DATA,TOK,E,RC,REF,V,MAXV,I,K,DEP,MUL,BUDGET,WORK,BAD
 SET OUT="",ERR=""
 IF $ZLENGTH(TPL)>2048 SET ERR="Template exceeds 2048 bytes." QUIT 0
 IF '$$DECODE(TEXT,"template",.DATA,.ERR) QUIT 0
 SET REF="DATA",MAXV=0,BAD=0
 FOR  SET REF=$QUERY(@REF) QUIT:REF=""  DO  QUIT:BAD
 . SET V=$GET(@REF)
 . IF $$ISLAM^MIOTPL(V) SET ERR="Callable lambda values are disabled.",BAD=1 QUIT
 . IF $ZLENGTH(V)>MAXV SET MAXV=$ZLENGTH(V)
 IF BAD QUIT 0
 ; Compile as literal text, never RENDERANY's reference-detection branch.
 DO COMPILE^MIOTPL(TPL,.TOK,.E)
 IF $DATA(E) SET ERR="MIOTPL compile error: "_$EXTRACT($GET(E("msg"),"Invalid template."),1,200) QUIT 0
 ; Inspect the ACTUAL compiled token stream, including alternate delimiters.
 ; Reject all filesystem/dynamic partials, parents, blocks and unexpected types.
 SET I=0,DEP=0,MUL=1,BUDGET=0,WORK=0,BAD=0
 FOR  SET I=$ORDER(TOK(I)) QUIT:'I  DO  QUIT:BAD
 . SET K=$GET(TOK(I,"t"))
 . IF K="secS" DO  QUIT
 . . IF $GET(TOK(I,"blk")) SET ERR="Blocks and inheritance are disabled.",BAD=1 QUIT
 . . SET DEP=DEP+1,MUL=MUL*8,WORK=WORK+MUL
 . . IF DEP>3!(WORK>2048) SET ERR="Template iteration budget exceeded.",BAD=1
 . IF K="secE" SET DEP=DEP-1,MUL=MUL/8 QUIT
 . IF K'="text",K'="var",K'="unesc",K'="comm",K'="delim" SET ERR="Partials, parents and unsupported tags are disabled.",BAD=1 QUIT
 . SET WORK=WORK+MUL
 . IF K="text" SET BUDGET=BUDGET+($ZLENGTH($GET(TOK(I,"v")))*MUL*2)
 . IF K="var"!(K="unesc") SET BUDGET=BUDGET+(MAXV*6*MUL)
 . IF BUDGET>24576!(WORK>2048) SET ERR="Template expansion budget exceeded.",BAD=1
 IF BAD QUIT 0
 IF DEP'=0 SET ERR="Invalid section structure." QUIT 0
 ; Configuration is created locally, not inherited from the web server.
 SET RC("output","maxString")=24576,RC("output","auto")=0
 DO EVAL^MIOTPL(.TOK,.RC,.DATA,.OUT,.E)
 IF $DATA(E) SET OUT="",ERR="MIOTPL evaluation failed." QUIT 0
 IF $ZLENGTH(OUT)>24576 SET OUT="",ERR="Rendered output exceeds the sandbox limit." QUIT 0
 QUIT 1
JSON(OP,INPUT,OUT,ERR)
 NEW DATA,REF,CHUNKS,E,I,V
 IF '$$DECODE(INPUT,"json",.DATA,.ERR) QUIT 0
 SET OUT=""
 IF OP="json-decode" DO  QUIT (ERR="")
 . SET REF="DATA"
 . FOR  SET REF=$QUERY(@REF) QUIT:REF=""  DO  QUIT:ERR'=""
 . . SET V=$GET(@REF),OUT=OUT_REF_" = """_$$ESC^MIOJSON2(V)_""""_$CHAR(10)
 . . IF $ZLENGTH(OUT)>24576 SET OUT="",ERR="Decoded tree exceeds the sandbox output limit."
 . IF OUT="",ERR="" SET OUT="(No scalar nodes in native M array.)"
 DO ENCODE^MIOJSON2($NAME(DATA),$NAME(CHUNKS),$NAME(E))
 IF $GET(E(0)) SET ERR="Native JSON encoder rejected this tree." QUIT 0
 SET I=0 FOR  SET I=$ORDER(CHUNKS(I)) QUIT:'I  SET OUT=OUT_CHUNKS(I)
 IF $ZLENGTH(OUT)>24576 SET OUT="",ERR="Encoded output exceeds the sandbox limit." QUIT 0
 QUIT 1
KEY()
 QUIT "mumps-io-public-playground-only"
SIGN(PAYLOAD,OUT,ERR)
 NEW DATA
 IF $ZLENGTH(PAYLOAD)>1024 SET ERR="JWT payload exceeds 1024 bytes." QUIT 0
 IF '$$DECODE(PAYLOAD,"jwt",.DATA,.ERR) QUIT 0
 SET OUT=$$MAKEHS256^MIOSJWT(PAYLOAD,$$KEY())
 QUIT 1
VERIFY(TOKEN,OUT,ERR)
 NEW PART,H,P,S,CALC,DATA,NOW
 IF $ZLENGTH(TOKEN)>2048 SET ERR="JWT exceeds 2048 bytes." QUIT 0
 IF '$$SPLIT^MIOSJWT(TOKEN,.PART) SET ERR="Expected three JWT segments." QUIT 0
 SET H=PART("header64"),P=PART("payload64"),S=PART("sig64")
 IF '$$B64(H)!'$$B64(P)!'$$B64(S) SET ERR="Invalid Base64URL segment." QUIT 0
 ; Only the fixed HS256 demonstration header is accepted, no dynamic algorithms.
 IF H'=$$B64URLE^MIOSJWT($$DEFHDR^MIOSJWT()) SET ERR="Only the playground HS256 header is accepted." QUIT 0
 IF $LENGTH(S)'=43 SET ERR="Invalid HS256 signature length." QUIT 0
 SET CALC=$$SIGNHS256^MIOSJWT(H_"."_P,$$KEY())
 IF S'=CALC SET ERR="Signature mismatch. Payload is not verified." QUIT 0
 SET P=$$B64URLD^MIOSJWT(P)
 IF $$B64URLE^MIOSJWT(P)'=PART("payload64") SET ERR="Noncanonical Base64URL payload." QUIT 0
 IF $ZLENGTH(P)>1024 SET ERR="JWT payload exceeds 1024 bytes." QUIT 0
 IF '$$DECODE(P,"jwt",.DATA,.ERR) QUIT 0
 SET NOW=$$NOW^MIOSJWT()
 IF $DATA(DATA("exp")),+DATA("exp")'>NOW SET ERR="Signature valid; payload expired (exp)." QUIT 0
 IF $DATA(DATA("nbf")),+DATA("nbf")>NOW SET ERR="Signature valid; payload not yet valid (nbf)." QUIT 0
 IF $DATA(DATA("iat")),+DATA("iat")>NOW SET ERR="Signature valid; issued in the future (iat)." QUIT 0
 SET OUT="Signature: valid (public demo key)"_$CHAR(10)_"Time claims: valid when present"_$CHAR(10)_"Header: "_$$DEFHDR^MIOSJWT()_$CHAR(10)_"Payload: "_P_$CHAR(10)_"Educational verification only; no identity or authorization granted."
 QUIT 1
B64(X)
 NEW I,A,OK
 SET A="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_",OK=1
 IF X=""!($LENGTH(X)#4=1) QUIT 0
 FOR I=1:1:$LENGTH(X) IF A'[$EXTRACT(X,I) SET OK=0 QUIT
 QUIT OK
MESSAGE(DEV,CONF,REQ,CTX)
 NEW PAY
 SET CTX("ws","keep_open")=1,CTX("stop")=1
 IF $GET(CONF("playground","origin"))="" DO SENDCLOSE^MIOWS(.DEV,"Disabled",1008) QUIT
 IF $$HEADER^MIO(.REQ,"Origin")'=CONF("playground","origin") DO SENDCLOSE^MIOWS(.DEV,"Origin denied",1008) QUIT
 IF $GET(CTX("OPC"))'=1 DO SENDCLOSE^MIOWS(.DEV,"Text only",1003) QUIT
 SET PAY=$GET(CTX("payload"))
 IF PAY=""!($ZLENGTH(PAY)>256)!'$$ASCII^MIOWEBPJ(PAY) DO SENDCLOSE^MIOWS(.DEV,"Invalid message",1008) QUIT
 DO SENDTEXT^MIOWS(.DEV,PAY)
 SET CTX("playground","messages")=+$GET(CTX("playground","messages"))+1
 IF CTX("playground","messages")>=8 DO SENDCLOSE^MIOWS(.DEV,"Message limit reached",1000) QUIT
 SET CTX("stop")=0
 QUIT
