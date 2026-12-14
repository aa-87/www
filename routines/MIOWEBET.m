MIOWEBET ; Academy tests, disposable inactive database
 QUIT
ACADT(CONF)
 NEW A,I,N,S,DATA,OUT,ERR,OK,P,H,R
 DO CAT^MIOWEBE(.A)
 SET I=0,N=0
 FOR  SET I=$ORDER(A(I)) QUIT:'I  DO
 . SET N=N+1,S=A(I,"slug")
 . DO EQ^MIOTASSERT($$LOOK^MIOWEBE(S,.A),I,"academy lookup "_S)
 . KILL DATA,OUT,ERR
 . SET DATA("title")=A(I,"title"),DATA("version")="0.6"
 . DO RENDER^MIOTPL("ac-"_S,.CONF,.DATA,.OUT,.ERR)
 . DO EQ^MIOTASSERT($DATA(ERR),0,"academy render "_S)
 . DO EQ^MIOTASSERT((OUT["id=""knowledge-check"""),1,"academy check "_S)
 . DO EQ^MIOTASSERT((OUT["id=""exercise"""),1,"academy exercise "_S)
 DO EQ^MIOTASSERT(N,50,"academy count")
 DO EQ^MIOTASSERT($$LOOK^MIOWEBE("unknown",.A),0,"academy unknown slug")
 DO EQ^MIOTASSERT($$LOOK^MIOWEBE($JUSTIFY("",41),.A),0,"academy oversized slug")
 KILL DATA,OUT,ERR
 SET DATA("title")="Academy",DATA("version")="0.6"
 DO RENDER^MIOTPL("academy",.CONF,.DATA,.OUT,.ERR)
 DO EQ^MIOTASSERT($DATA(ERR),0,"academy index render")
 DO EQ^MIOTASSERT((OUT["id=""module-production"""),1,"academy last module")
 SET OK=$$MATCH^MIOROUTE("GET","/academy",.P,.H,.R)
 DO EQ^MIOTASSERT(OK,1,"academy index route")
 DO EQ^MIOTASSERT($GET(H),"INDEX^MIOWEBE","academy index handler")
 SET OK=$$MATCH^MIOROUTE("GET","/academy/install",.P,.H,.R)
 DO EQ^MIOTASSERT(OK,1,"academy lesson route")
 DO EQ^MIOTASSERT($GET(H),"DETAIL^MIOWEBE","academy lesson handler")
 QUIT
