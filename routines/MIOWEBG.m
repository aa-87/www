MIOWEBG ; Fixed engineering center routes
 QUIT
REG(CONF)
 DO GET^MIO("/engineering","INDEX^MIOWEBG")
 DO GET^MIO("/engineering/:slug","DETAIL^MIOWEBG")
 QUIT
CAT(A)
 KILL A
 SET A(1,"slug")="tests",A(1,"title")="Test center"
 SET A(2,"slug")="compatibility",A(2,"title")="Compatibility"
 SET A(3,"slug")="performance",A(3,"title")="Performance"
 SET A(4,"slug")="security",A(4,"title")="Security"
 SET A(5,"slug")="architecture",A(5,"title")="Architecture"
 SET A(6,"slug")="releases",A(6,"title")="Release center"
 SET A(7,"slug")="llm",A(7,"title")="LLM development"
 SET A(8,"slug")="readiness",A(8,"title")="Production readiness"
 QUIT
LOOK(S,A)
 NEW I,F
 SET I=0,F=0
 IF $ZLENGTH(S)>30 QUIT 0
 FOR  SET I=$ORDER(A(I)) QUIT:'I  QUIT:F  IF S=A(I,"slug") SET F=I
 QUIT F
INDEX(DEV,CONF,REQ,CTX)
 DO PAGE^MIOWEB(.DEV,.CONF,.CTX,"engineering","Engineering center","MIOWS engineering evidence and deployment resources")
 QUIT
DETAIL(DEV,CONF,REQ,CTX)
 NEW A,S,I
 SET S=$$PARAM^MIO(.REQ,"slug","")
 DO CAT(.A)
 SET I=$$LOOK(S,.A)
 IF 'I DO TEXT^MIO(.DEV,.CONF,.CTX,"Engineering page not found",404) QUIT
 DO PAGE^MIOWEB(.DEV,.CONF,.CTX,"eng-"_A(I,"slug"),A(I,"title"),"MIOWS engineering center")
 QUIT
