MIOWEBRT ; Release tests in a disposable stopped database
 QUIT
RELT(CONF)
 NEW A,I,N,OUT,DATA,ERR,P,H,R,OK,NAME
 DO CAT^MIOWEBR(.A)
 SET N=0,I=0 FOR  SET I=$ORDER(A(I)) QUIT:'I  SET N=N+1
 DO EQ^MIOTASSERT(N,190,"release page count")
 DO XML^MIOWEBR(.OUT)
 DO EQ^MIOTASSERT((OUT["https://mumps.io/engineering"),1,"sitemap engineering")
 DO EQ^MIOTASSERT((OUT["https://mumps.io/utilities/sha256"),1,"sitemap utilities")
 DO EQ^MIOTASSERT((OUT["https://mumps.io/learn/lesson/50"),1,"sitemap beginner course")
 DO EQ^MIOTASSERT((OUT["https://mumps.io/developers"),1,"sitemap developer center")
 DO EQ^MIOTASSERT((OUT["/lab/run"),0,"sitemap excludes experiment API")
 DO EQ^MIOTASSERT(($ZLENGTH(OUT)<32768),1,"sitemap bounded")
 DO META^MIOWEBR("home",.DATA)
 DO EQ^MIOTASSERT(DATA("canonical"),"https://mumps.io/","home canonical")
 DO META^MIOWEBR("developers",.DATA)
 DO EQ^MIOTASSERT(DATA("canonical"),"https://mumps.io/developers","developer canonical")
 DO META^MIOWEBR("search",.DATA)
 DO EQ^MIOTASSERT($GET(DATA("noindex")),1,"search noindex")
 DO EQ^MIOTASSERT($DATA(DATA("canonical")),0,"search canonical absent")
 DO META^MIOWEBR("ref-miotpl-render",.DATA)
 DO EQ^MIOTASSERT(DATA("canonical"),"https://mumps.io/reference/miotpl-render","API canonical")
 SET DATA("title")="Test",DATA("description")="Test",DATA("version")="1.0"
 DO RENDER^MIOTPL("ref-miotpl-render",.CONF,.DATA,.OUT,.ERR)
 DO EQ^MIOTASSERT($DATA(ERR),0,"release render")
 DO EQ^MIOTASSERT((OUT["href=""https://mumps.io/reference/miotpl-render"""),1,"rendered canonical")
 SET OK=$$MATCH^MIOROUTE("GET","/sitemap.xml",.P,.H,.R)
 DO EQ^MIOTASSERT($GET(H),"SITEMAP^MIOWEBR","sitemap route")
 DO CONTEXT^MIOWEBR(.OUT,1)
 DO EQ^MIOTASSERT((OUT["/academy/capstone"),1,"LLM curriculum")
 QUIT
