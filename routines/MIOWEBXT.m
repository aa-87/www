MIOWEBXT ; Showcase regression tests, disposable database only
 QUIT
SHOWT(CONF)
 NEW DATA,OUT,ERR,OK,P,H,R,I,S
 FOR I=1:1:9 DO
 . SET S=$PIECE("hello|rest|blog|contacts|realtime|secure|starter|mioos|pocket-transfer","|",I)
 . DO EQ^MIOTASSERT($$KNOWN^MIOWEBX(S),1,"showcase slug "_S)
 . KILL DATA,OUT,ERR
 . SET DATA("title")="Example",DATA("version")="0.5"
 . DO RENDER^MIOTPL("ex-"_S,.CONF,.DATA,.OUT,.ERR)
 . DO EQ^MIOTASSERT($DATA(ERR),0,"showcase render "_S)
 DO EQ^MIOTASSERT($$KNOWN^MIOWEBX("unknown"),0,"showcase rejects unknown")
 DO EQ^MIOTASSERT($$KNOWN^MIOWEBX("hello|rest"),0,"showcase rejects combined slug")
 DO ITEMS^MIOWEBX(.DATA)
 DO EQ^MIOTASSERT($GET(DATA("count")),2,"showcase JSON fixture count")
 DO EQ^MIOTASSERT($$BLOG^MIOWEBX("",.DATA),1,"showcase blog index")
 DO EQ^MIOTASSERT($GET(DATA("posts",2,"id")),2,"showcase blog list")
 DO EQ^MIOTASSERT($$BLOG^MIOWEBX("2",.DATA),1,"showcase blog post")
 DO EQ^MIOTASSERT($GET(DATA("article","id")),2,"showcase post id")
 DO EQ^MIOTASSERT($$BLOG^MIOWEBX("3",.DATA),0,"showcase missing article")
 DO EQ^MIOTASSERT($$CONTACTS^MIOWEBX("all","1",.DATA),1,"showcase contact page one")
 DO EQ^MIOTASSERT($GET(DATA("count")),6,"showcase contacts count")
 DO EQ^MIOTASSERT($GET(DATA("next")),2,"showcase next page")
 DO EQ^MIOTASSERT($$CONTACTS^MIOWEBX("all","2",.DATA),1,"showcase contact page two")
 DO EQ^MIOTASSERT($GET(DATA("rows",1,"name")),"Taylor Ash","showcase second page row")
 DO EQ^MIOTASSERT($$CONTACTS^MIOWEBX("engineering","1",.DATA),1,"showcase filter")
 DO EQ^MIOTASSERT($GET(DATA("count")),3,"showcase filter count")
 DO EQ^MIOTASSERT($$CONTACTS^MIOWEBX("engineering","2",.DATA),0,"showcase invalid page")
 DO EQ^MIOTASSERT($$CONTACTS^MIOWEBX("invalid","1",.DATA),0,"showcase invalid filter")
 SET OK=$$MATCH^MIOROUTE("GET","/examples/live/blog",.P,.H,.R)
 DO EQ^MIOTASSERT($GET(H),"LIVE^MIOWEBX","showcase live route")
 SET OK=$$MATCH^MIOROUTE("GET","/examples/blog",.P,.H,.R)
 DO EQ^MIOTASSERT($GET(H),"DETAIL^MIOWEBX","showcase detail route")
 QUIT
