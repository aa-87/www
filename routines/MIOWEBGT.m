MIOWEBGT ; Engineering tests; disposable stopped database
 QUIT
ENGT(CONF)
 NEW A,I,N,S,DATA,OUT,ERR,P,H,R,OK
 DO CAT^MIOWEBG(.A)
 SET I=0,N=0
 FOR  SET I=$ORDER(A(I)) QUIT:'I  DO
 . SET N=N+1,S=A(I,"slug")
 . DO EQ^MIOTASSERT($$LOOK^MIOWEBG(S,.A),I,"engineering lookup "_S)
 . KILL DATA,OUT,ERR
 . SET DATA("title")=A(I,"title"),DATA("version")="0.7"
 . DO RENDER^MIOTPL("eng-"_S,.CONF,.DATA,.OUT,.ERR)
 . DO EQ^MIOTASSERT($DATA(ERR),0,"engineering render "_S)
 . DO EQ^MIOTASSERT((OUT["/engineering/releases"),1,"engineering revision "_S)
 DO EQ^MIOTASSERT(N,8,"engineering page count")
 DO EQ^MIOTASSERT($$LOOK^MIOWEBG("unknown",.A),0,"engineering unknown slug")
 DO EQ^MIOTASSERT($$LOOK^MIOWEBG($JUSTIFY("",31),.A),0,"engineering oversized slug")
 SET OK=$$MATCH^MIOROUTE("GET","/engineering",.P,.H,.R)
 DO EQ^MIOTASSERT(OK,1,"engineering index route")
 DO EQ^MIOTASSERT($GET(H),"INDEX^MIOWEBG","engineering index handler")
 SET OK=$$MATCH^MIOROUTE("GET","/engineering/tests",.P,.H,.R)
 DO EQ^MIOTASSERT(OK,1,"engineering detail route")
 DO EQ^MIOTASSERT($GET(H),"DETAIL^MIOWEBG","engineering detail handler")
 QUIT
