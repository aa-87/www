MIOWEBT ; Run only in a disposable inactive database
 NEW CONF,ERR,OK,P,H,R,I,PATH,EXPECT
 SET OK=$$INITX^MIO(.CONF,"REG^MIOWEB",.ERR,9080)
 IF 'OK WRITE "FAIL: initialization",! QUIT
 FOR I=1:1:5 DO
 . SET PATH=$PIECE("/|/start|/guide|/examples|/about","|",I)
 . SET EXPECT=$PIECE("HOME|START|GUIDE|EXAMPLES|ABOUT","|",I)_"^MIOWEB"
 . KILL P,H,R
 . SET OK=$$MATCH^MIOROUTE("GET",PATH,.P,.H,.R)
 . DO EQ^MIOTASSERT(OK,1,"route "_PATH)
 . DO EQ^MIOTASSERT($GET(H),EXPECT,"handler "_PATH)
 DO EQ^MIOTASSERT($GET(CONF("server","static","root")),"public","static root")
 WRITE "MIOWEBT complete",!
 QUIT
