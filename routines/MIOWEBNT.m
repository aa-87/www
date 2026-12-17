MIOWEBNT ; Beginner course contract checks in a disposable database
 QUIT
LEARNT(CONF)
 NEW ID,I,P,H,R,OK,DATA,OUT,ERR,TITLE
 SET OK=$$MATCH^MIOROUTE("GET","/learn",.P,.H,.R)
 DO EQ^MIOTASSERT($GET(H),"INDEX^MIOWEBN","learn index route")
 DO EQ^MIOTASSERT($$TITLE^MIOWEBN("00"),"","invalid lesson zero")
 DO EQ^MIOTASSERT($$TITLE^MIOWEBN("51"),"","invalid lesson 51")
 DO EQ^MIOTASSERT($$TITLE^MIOWEBN("1"),"","noncanonical lesson")
 DO EQ^MIOTASSERT($$TITLE^MIOWEBN("../home"),"","invalid lesson path")
 FOR I=1:1:50 DO
 . SET ID=$EXTRACT("0"_I,$LENGTH("0"_I)-1,$LENGTH("0"_I)),TITLE=$$TITLE^MIOWEBN(ID)
 . DO EQ^MIOTASSERT(TITLE'="",1,"lesson title "_ID)
 . KILL P,H,R,OUT,ERR,DATA
 . SET OK=$$MATCH^MIOROUTE("GET","/learn/lesson/"_ID,.P,.H,.R)
 . DO EQ^MIOTASSERT($GET(H),"LESSON^MIOWEBN","lesson route "_ID)
 . SET DATA("title")=TITLE,DATA("version")="1.0"
 . DO META^MIOWEBR("learn-"_ID,.DATA)
 . DO EQ^MIOTASSERT(DATA("canonical"),"https://mumps.io/learn/lesson/"_ID,"lesson canonical "_ID)
 . DO EQ^MIOTASSERT($GET(DATA("description"))'="",1,"lesson description "_ID)
 . DO RENDER^MIOTPL("learn-"_ID,.CONF,.DATA,.OUT,.ERR)
 . DO EQ^MIOTASSERT($DATA(ERR),0,"lesson render "_ID)
 . DO EQ^MIOTASSERT(($GET(OUT)["Expected terminal output"),1,"lesson trace "_ID)
 QUIT
