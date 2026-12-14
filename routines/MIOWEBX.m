MIOWEBX ; Application showcase, fixed read-only public adaptations
 QUIT
REG(CONF)
 DO GET^MIO("/examples/:slug","DETAIL^MIOWEBX")
 DO GET^MIO("/examples/live/:slug","LIVE^MIOWEBX")
 SET CONF("server","static","mime","zip")="application/zip"
 QUIT
KNOWN(S)
 IF $ZLENGTH(S)>20 QUIT 0
 QUIT ("|hello|rest|blog|contacts|realtime|secure|starter|mioos|pocket-transfer|"[("|"_S_"|"))&(S'="")&(S'["|")
DETAIL(DEV,CONF,REQ,CTX)
 NEW S,T
 SET S=$$PARAM^MIO(.REQ,"slug","")
 IF '$$KNOWN(S) DO TEXT^MIO(.DEV,.CONF,.CTX,"Example not found",404) QUIT
 SET T=$SELECT(S="hello":"Hello World",S="rest":"REST API",S="blog":"SSR blog",S="contacts":"Contact manager",S="realtime":"Real-time dashboard",S="secure":"Protected API",S="starter":"SSR starter",S="mioos":"MIOOS",1:"Pocket Transfer")
 DO PAGE^MIOWEB(.DEV,.CONF,.CTX,"ex-"_S,T,"MIOWS application walkthrough")
 QUIT
LIVE(DEV,CONF,REQ,CTX)
 NEW S,DATA,ERR,OBJ,POST,TEAM,PG
 SET S=$$PARAM^MIO(.REQ,"slug","")
 IF S="hello" DO TEXT^MIO(.DEV,.CONF,.CTX,"Hello from MUMPS!") QUIT
 IF S="rest" DO  QUIT
 . DO ITEMS(.OBJ)
 . DO JSON^MIO(.DEV,.CONF,.CTX,.OBJ)
 IF S="blog" DO  QUIT
 . SET POST=$$QUERY^MIO(.REQ,"post","")
 . IF '$$BLOG(POST,.DATA) DO TEXT^MIO(.DEV,.CONF,.CTX,"Article not found",404) QUIT
 . DO META^MIOWEBR("ex-live-blog",.DATA)
 . DO RENDER^MIO(.DEV,.CONF,.CTX,"ex-live-blog",.DATA,.ERR)
 IF S="contacts" DO  QUIT
 . SET TEAM=$$QUERY^MIO(.REQ,"team","all"),PG=$$QUERY^MIO(.REQ,"page","1")
 . IF '$$CONTACTS(TEAM,PG,.DATA) DO TEXT^MIO(.DEV,.CONF,.CTX,"Invalid contact filter or page",400) QUIT
 . DO META^MIOWEBR("ex-live-contacts",.DATA)
 . DO RENDER^MIO(.DEV,.CONF,.CTX,"ex-live-contacts",.DATA,.ERR)
 DO TEXT^MIO(.DEV,.CONF,.CTX,"Live example not found",404)
 QUIT
ITEMS(OBJ)
 KILL OBJ
 SET OBJ("count")=2
 SET OBJ("items",1,"id")=1,OBJ("items",1,"name")="Notebook",OBJ("items",1,"value")="Example"
 SET OBJ("items",2,"id")=2,OBJ("items",2,"name")="Pencil",OBJ("items",2,"value")="Synthetic"
 QUIT
BLOG(POST,DATA)
 NEW A
 KILL DATA
 SET A(1,"id")=1,A(1,"title")="MUMPS on the web",A(1,"summary")="Native routines, familiar globals, modern interfaces."
 SET A(1,"body")="A route selects an M entry point. The handler prepares data and the response helper sends the result."
 SET A(2,"id")=2,A(2,"title")="Templates and business logic",A(2,"summary")="Separate presentation from data with Mustache."
 SET A(2,"body")="A trusted context array supplies values to MIOTPL. HTML templates describe presentation while M owns business logic."
 SET DATA("title")="Native SSR blog",DATA("description")="Synthetic MIOWS blog",DATA("version")="1.0"
 IF POST="" MERGE DATA("posts")=A QUIT 1
 IF POST'="1",POST'="2" QUIT 0
 MERGE DATA("article")=A(POST)
 SET DATA("title")=A(POST,"title")
 QUIT 1
CONTACTS(TEAM,PG,DATA)
 NEW A,I,N,J,KEY
 KILL DATA
 IF TEAM'="all",TEAM'="engineering",TEAM'="operations" QUIT 0
 IF PG'="1",PG'="2" QUIT 0
 SET A(1)="Alex Rowan|engineering|Developer",A(2)="Sam Vale|operations|Coordinator",A(3)="Riley Finch|engineering|Tester"
 SET A(4)="Taylor Ash|operations|Analyst",A(5)="Morgan Reed|engineering|Maintainer",A(6)="Jordan Lake|operations|Operator"
 SET DATA("title")="Synthetic contacts",DATA("description")="Read-only M array example",DATA("version")="1.0"
 SET DATA("teamKey")=$SELECT(TEAM="engineering":"engineering",TEAM="operations":"operations",1:"all")
 SET DATA("teamLabel")=$SELECT(TEAM="engineering":"Engineering",TEAM="operations":"Operations",1:"All")
 SET DATA("page")=+PG,N=0,J=0
 FOR I=1:1:6 DO
 . SET KEY=$PIECE(A(I),"|",2)
 . QUIT:(TEAM'="all")&(TEAM'=KEY)
 . SET N=N+1
 . QUIT:N<((PG-1)*3+1)
 . QUIT:N>(PG*3)
 . SET J=J+1,DATA("rows",J,"name")=$PIECE(A(I),"|",1),DATA("rows",J,"team")=KEY,DATA("rows",J,"role")=$PIECE(A(I),"|",3)
 IF (PG=2)&(N<4) QUIT 0
 SET DATA("count")=N
 IF PG>1 SET DATA("hasPrevious")=1,DATA("previous")=PG-1
 IF N>(PG*3) SET DATA("hasNext")=1,DATA("next")=PG+1
 QUIT 1
