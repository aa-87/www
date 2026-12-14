MIOWEBL ; Bounded laboratory; never evaluate visitor code
 QUIT
REG(CONF)
 NEW ORIGIN
 DO GET^MIO("/lab","HOME^MIOWEBL")
 DO GET^MIO("/lab/run","RUN^MIOWEBL")
 DO GET^MIO("/lab/sample/users/me","SAMPLE^MIOWEBL")
 DO GET^MIO("/lab/sample/users/:id","SAMPLE^MIOWEBL")
 DO GET^MIO("/lab/sample/*rest","SAMPLE^MIOWEBL")
 ; WebSocket disabled unless an exact trusted browser origin is configured.
 SET ORIGIN=$ZTRNLNM("MIO_LAB_WS_ORIGIN")
 SET CONF("lab","wsOrigin")=ORIGIN
 IF ORIGIN'="" DO
 . SET CONF("websocket","idleTimeoutSeconds")=5
 . SET CONF("websocket","maxFrameBytes")=1024
 . SET CONF("websocket","maxMessageBytes")=1024
 . DO WS^MIO("/lab/socket","MESSAGE^MIOWEBL")
 QUIT
HOME(DEV,CONF,REQ,CTX)
 DO PAGE^MIOWEB(.DEV,.CONF,.CTX,"lab","Interactive laboratory","Explore native MIOWS with bounded demonstrations.")
 QUIT
SAMPLE(DEV,CONF,REQ,CTX)
 DO TEXT^MIO(.DEV,.CONF,.CTX,"Synthetic route fixture")
 QUIT
RUN(DEV,CONF,REQ,CTX)
 NEW DEMO,CASE,OUT,ERR,OBJ,STATUS
 SET DEMO=$$QUERY^MIO(.REQ,"demo",""),CASE=$$QUERY^MIO(.REQ,"case","")
 IF ($ZLENGTH(DEMO)>20)!($ZLENGTH(CASE)>20) DO TEXT^MIO(.DEV,.CONF,.CTX,"Unknown laboratory case",400) QUIT
 IF DEMO="template" DO  QUIT
 . IF '$$TPL(CASE,.CONF,.OUT,.ERR) DO TEXT^MIO(.DEV,.CONF,.CTX,"Unknown laboratory case",400) QUIT
 . IF $DATA(ERR) DO TEXT^MIO(.DEV,.CONF,.CTX,"Template demo failed",500) QUIT
 . DO TEXT^MIO(.DEV,.CONF,.CTX,OUT)
 IF DEMO="route" DO  QUIT
 . IF '$$ROUTE(CASE,.OUT) DO TEXT^MIO(.DEV,.CONF,.CTX,"Unknown laboratory case",400) QUIT
 . DO TEXT^MIO(.DEV,.CONF,.CTX,OUT)
 IF DEMO="tree" DO  QUIT
 . IF '$$TREE(CASE,.OUT) DO TEXT^MIO(.DEV,.CONF,.CTX,"Unknown laboratory case",400) QUIT
 . DO TEXT^MIO(.DEV,.CONF,.CTX,OUT)
 IF DEMO="json" DO  QUIT
 . IF '$$OBJECT(CASE,.OBJ) DO TEXT^MIO(.DEV,.CONF,.CTX,"Unknown laboratory case",400) QUIT
 . DO JSON^MIO(.DEV,.CONF,.CTX,.OBJ)
 IF DEMO="http" DO  QUIT
 . SET STATUS=$SELECT(CASE="ok":200,CASE="missing":404,CASE="invalid":400,1:0)
 . IF 'STATUS DO TEXT^MIO(.DEV,.CONF,.CTX,"Unknown laboratory case",400) QUIT
 . SET OBJ("status")=STATUS,OBJ("method")="GET",OBJ("message")=$SELECT(STATUS=200:"Success",STATUS=404:"Synthetic resource not found",1:"Synthetic validation error")
 . DO JSON^MIO(.DEV,.CONF,.CTX,.OBJ,STATUS)
 IF DEMO="ws",CASE="status" DO  QUIT
 . SET OUT=$SELECT($GET(CONF("lab","wsOrigin"))'="":"enabled",1:"disabled")
 . DO TEXT^MIO(.DEV,.CONF,.CTX,OUT)
 DO TEXT^MIO(.DEV,.CONF,.CTX,"Unknown laboratory case",400)
 QUIT
TPL(CASE,CONF,OUT,ERR)
 NEW DATA,TPL,RC
 KILL ERR SET OUT=""
 MERGE RC=CONF
 SET RC("output","maxString")=16384,RC("output","auto")=0
 IF CASE="variable" SET TPL="Hello, {{name}}!",DATA("name")="M Developer"
 IF CASE="escape" SET TPL="<p>{{name}}</p>",DATA("name")="<b>Alex</b>"
 IF CASE="section" SET TPL="{{#user}}Hello {{name}}{{/user}}",DATA("user","name")="Alex"
 IF CASE="inverted" SET TPL="{{^items}}No items{{/items}}"
 IF CASE="list" SET TPL="{{#items}}{{.}}; {{/items}}",DATA("items",1)="Alpha",DATA("items",2)="Beta"
 IF '$DATA(TPL) QUIT 0
 DO RENDERANY^MIOTPL(TPL,.RC,.DATA,.OUT,.ERR)
 QUIT 1
ROUTE(CASE,OUT)
 NEW PATH,P,H,R,FLAGS,OK,KEY
 SET OUT=""
 SET PATH=$SELECT(CASE="literal":"/lab/sample/users/me",CASE="parameter":"/lab/sample/users/42",CASE="wildcard":"/lab/sample/files/a/b",CASE="miss":"/lab/no-fixture",1:"")
 IF PATH="" QUIT 0
 SET OK=$$MATCHX^MIOROUTE("GET",PATH,.P,.H,.R,.FLAGS)
 SET OUT="GET "_PATH_$CHAR(10)_"Match: "_OK
 IF 'OK QUIT 1
 SET OUT=OUT_$CHAR(10)_"Pattern: "_R_$CHAR(10)_"Handler: "_H
 SET KEY="" FOR  SET KEY=$ORDER(P(KEY)) QUIT:KEY=""  SET OUT=OUT_$CHAR(10)_"PARAMS("_KEY_") = "_$GET(P(KEY))
 QUIT 1
TREE(CASE,OUT)
 NEW A,K,KEY
 SET OUT=""
 SET A("Alex")="active",A("Alex","age")=30,A("Alex","city")="Youngstown"
 SET A("Sam","age")=41
 SET KEY=$SELECT(CASE="both":"Alex",CASE="children":"Sam",CASE="value":"age",CASE="missing":"Unknown",CASE="order":"Alex",1:"")
 IF KEY="" QUIT 0
 IF CASE="order" DO  QUIT 1
 . SET K="",OUT="Children of A(""Alex""):"
 . FOR  SET K=$ORDER(A("Alex",K)) QUIT:K=""  SET OUT=OUT_$CHAR(10)_K_" = "_A("Alex",K)
 IF CASE="value" SET OUT="$DATA(A(""Alex"",""age"")) = "_$DATA(A("Alex","age"))_$CHAR(10)_"Value: "_A("Alex","age") QUIT 1
 SET OUT="$DATA(A("""_KEY_""")) = "_$DATA(A(KEY))
 IF $DATA(A(KEY))#2 SET OUT=OUT_$CHAR(10)_"Value: "_A(KEY)
 QUIT 1
OBJECT(CASE,OBJ)
 KILL OBJ
 IF CASE="scalar" SET OBJ("name")="Alex",OBJ("role")="developer" QUIT 1
 IF CASE="nested" SET OBJ("user","name")="Alex",OBJ("user","role")="developer" QUIT 1
 IF CASE="list" SET OBJ("items",1)="Alpha",OBJ("items",2)="Beta" QUIT 1
 QUIT 0
MESSAGE(DEV,CONF,REQ,CTX)
 ; Origin is checked at message time; proxy must check before upgrade.
 SET CTX("ws","keep_open")=1,CTX("stop")=1
 IF $GET(CONF("lab","wsOrigin"))="" DO SENDCLOSE^MIOWS(.DEV,"Disabled",1008) QUIT
 IF $$HEADER^MIO(.REQ,"Origin")'=CONF("lab","wsOrigin") DO SENDCLOSE^MIOWS(.DEV,"Origin denied",1008) QUIT
 IF $GET(CTX("OPC"))'=1 DO SENDCLOSE^MIOWS(.DEV,"Text only",1003) QUIT
 IF $GET(CTX("payload"))'="ping" DO SENDCLOSE^MIOWS(.DEV,"Invalid command",1008) QUIT
 DO SENDTEXT^MIOWS(.DEV,"pong from MIOWS")
 DO SENDCLOSE^MIOWS(.DEV,"",1000)
 QUIT
