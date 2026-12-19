MIOWEBT ; Run only in a disposable inactive database
 NEW CONF,ERR,OK,P,H,R,I,PATH,EXPECT
 SET OK=$$INITX^MIO(.CONF,"REG^MIOWEB",.ERR,9080)
 IF 'OK WRITE "FAIL: initialization",! QUIT
 FOR I=1:1:7 DO
 . SET PATH=$PIECE("/|/start|/guide|/examples|/about|/developers|/miows","|",I)
 . SET EXPECT=$PIECE("HOME|START|GUIDE|EXAMPLES|ABOUT|DEVELOPERS|MIOWS","|",I)_"^MIOWEB"
 . KILL P,H,R
 . SET OK=$$MATCH^MIOROUTE("GET",PATH,.P,.H,.R)
 . DO EQ^MIOTASSERT(OK,1,"route "_PATH)
 . DO EQ^MIOTASSERT($GET(H),EXPECT,"handler "_PATH)
 DO EQ^MIOTASSERT($GET(CONF("server","static","root")),"public","static root")
 DO DOCST
 DO APIT(.CONF)
 DO LABT^MIOWEBLT(.CONF)
 DO TEST^MIOWEBPT(.CONF)
 DO SHOWT^MIOWEBXT(.CONF)
 DO ACADT^MIOWEBET(.CONF)
 DO ENGT^MIOWEBGT(.CONF)
 DO RELT^MIOWEBRT(.CONF)
 DO ROUTES^MIOWEBUT(.CONF)
 DO LEARNT^MIOWEBNT(.CONF)
 WRITE "MIOWEBT complete",!
 QUIT
DOCST
 NEW A,R,OK,P,H,RT
 DO CAT^MIOWEBD(.A)
 DO EQ^MIOTASSERT($GET(A(6,"slug")),"miotpl","catalog MIOTPL")
 DO FIND^MIOWEBD("miotpl",.A,.R)
 DO EQ^MIOTASSERT(($DATA(R)>0),1,"search hit")
 DO FIND^MIOWEBD("zzzznomatch987654",.A,.R)
 DO EQ^MIOTASSERT($DATA(R),0,"search no hit")
 SET OK=$$MATCH^MIOROUTE("GET","/docs/miotpl",.P,.H,.RT)
 DO EQ^MIOTASSERT(OK,1,"documentation route")
 DO EQ^MIOTASSERT($GET(H),"DOC^MIOWEBD","documentation handler")
 QUIT
APIT(CONF)
 NEW A,R,I,N,OK,P,H,RT,DATA,OUT,ERR,SLUG
 DO CAT^MIOWEBA(.A)
 SET I=0,N=0
 FOR  SET I=$ORDER(A(I)) QUIT:'I  DO
 . SET N=N+1,SLUG=A(I,"slug")
 . DO EQ^MIOTASSERT($$LOOK^MIOWEBA(SLUG,.A),I,"lookup "_SLUG)
 . KILL OUT,ERR,DATA
 . SET DATA("title")=A(I,"name"),DATA("version")="1.0"
 . DO RENDER^MIOTPL("ref-"_SLUG,.CONF,.DATA,.OUT,.ERR)
 . DO EQ^MIOTASSERT($DATA(ERR),0,"render "_SLUG)
 . DO EQ^MIOTASSERT(($GET(OUT)["id=""signature"""),1,"signature "_SLUG)
 DO EQ^MIOTASSERT(N,35,"API entry count")
 DO FIND^MIOWEBA("",.A,.R)
 SET N=0,I=0 FOR  SET I=$ORDER(R(I)) QUIT:'I  SET N=N+1
 DO EQ^MIOTASSERT(N,35,"API index count")
 DO FIND^MIOWEBA("render^miotpl",.A,.R)
 SET I=0,OK=0 FOR  SET I=$ORDER(R(I)) QUIT:'I  IF R(I,"slug")="miotpl-render" SET OK=1
 DO EQ^MIOTASSERT(OK,1,"case insensitive qualified label")
 DO FIND^MIOWEBA("zzzznomatch987654",.A,.R)
 DO EQ^MIOTASSERT($DATA(R),0,"API search miss")
 DO FIND^MIOWEBA($JUSTIFY("",81),.A,.R)
 DO EQ^MIOTASSERT($DATA(R),0,"API search length")
 DO EQ^MIOTASSERT($$LOOK^MIOWEBA("unknown",.A),0,"API lookup miss")
 SET OK=$$MATCH^MIOROUTE("GET","/reference",.P,.H,.RT)
 DO EQ^MIOTASSERT(OK,1,"reference route")
 DO EQ^MIOTASSERT($GET(H),"INDEX^MIOWEBA","reference index handler")
 SET OK=$$MATCH^MIOROUTE("GET","/reference/mio-render",.P,.H,.RT)
 DO EQ^MIOTASSERT(OK,1,"reference detail route")
 DO EQ^MIOTASSERT($GET(H),"DETAIL^MIOWEBA","reference detail handler")
 QUIT
