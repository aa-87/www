MIOWEBU ; Standalone utilities documentation - fixed, trusted pages only
 QUIT
REG(CONF)
 DO GET^MIO("/utilities","INDEX^MIOWEBU")
 DO GET^MIO("/utilities/:slug","DETAIL^MIOWEBU")
 QUIT
CAT(A)
 KILL A
 SET A(1,"slug")="miotpl",A(1,"title")="MIOTPL - template rendering"
 SET A(2,"slug")="miotpl-advanced",A(2,"title")="MIOTPL - compile and stream"
 SET A(3,"slug")="json",A(3,"title")="JSON encoding and decoding"
 SET A(4,"slug")="sha256",A(4,"title")="MIOSHA256 - SHA-256 and HMAC"
 SET A(5,"slug")="sha1",A(5,"title")="MIOSHA1 - legacy SHA-1"
 SET A(6,"slug")="base64url",A(6,"title")="MIOSJWT - Base64URL"
 SET A(7,"slug")="forms",A(7,"title")="MIOFNC - form and URL decoding"
 SET A(8,"slug")="helpers",A(8,"title")="MIOUTIL - general helpers"
 QUIT
LOOK(S,A)
 NEW I,F
 SET I=0,F=0
 IF $ZLENGTH(S)>30 QUIT 0
 FOR  SET I=$ORDER(A(I)) QUIT:'I  QUIT:F  IF S=A(I,"slug") SET F=I
 QUIT F
INDEX(DEV,CONF,REQ,CTX)
 DO PAGE^MIOWEB(.DEV,.CONF,.CTX,"utilities","Standalone M utilities","Reusable native M routines without the HTTP server")
 QUIT
DETAIL(DEV,CONF,REQ,CTX)
 NEW A,S,I
 SET S=$$PARAM^MIO(.REQ,"slug","")
 DO CAT(.A)
 SET I=$$LOOK(S,.A)
 IF 'I DO TEXT^MIO(.DEV,.CONF,.CTX,"Utility page not found",404) QUIT
 DO PAGE^MIOWEB(.DEV,.CONF,.CTX,"util-"_A(I,"slug"),A(I,"title"),"Standalone native M utility reference")
 QUIT
