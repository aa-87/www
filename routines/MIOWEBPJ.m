MIOWEBPJ ; Strict bounded JSON grammar gate for the pinned native codec
 ; MIOJSON2 uses indirection for object names: validate BEFORE decoding.
 ; Object keys are simple identifiers, no escaped keys or numeric object keys.
 QUIT
CHECK(TEXT,MODE,ERR)
 NEW S
 SET ERR="",S("p")=1,S("n")=0,S("mode")=$GET(MODE)
 IF $ZLENGTH(TEXT)>4096 SET ERR="JSON exceeds 4096 bytes." QUIT 0
 IF '$$ASCII(TEXT) SET ERR="Use printable ASCII and JSON whitespace in this sandbox." QUIT 0
 DO WS(.TEXT,.S)
 IF $EXTRACT(TEXT,S("p"))'="{" SET ERR="Use a JSON object at the root." QUIT 0
 IF '$$VALUE(.TEXT,.S,1,.ERR) QUIT 0
 DO WS(.TEXT,.S)
 IF S("p")'=($LENGTH(TEXT)+1) SET ERR="Unexpected trailing JSON content." QUIT 0
 QUIT 1
ASCII(TEXT)
 NEW I,B,OK
 SET OK=1
 FOR I=1:1:$ZLENGTH(TEXT) SET B=$ZASCII(TEXT,I) IF (B<32!(B>126)),B'=9,B'=10,B'=13 SET OK=0 QUIT
 QUIT OK
WS(T,S)
 FOR  QUIT:S("p")>$LENGTH(T)  QUIT:$CHAR(9,10,13,32)'[$EXTRACT(T,S("p"))  SET S("p")=S("p")+1
 QUIT
VALUE(T,S,D,E)
 NEW C,N
 DO WS(.T,.S)
 SET S("n")=S("n")+1
 IF D>8!(S("n")>96) SET E="JSON depth or node limit exceeded." QUIT 0
 SET C=$EXTRACT(T,S("p"))
 IF C="{" QUIT $$OBJECT(.T,.S,D,.E)
 IF C="[" QUIT $$ARRAY(.T,.S,D,.E)
 IF C="""" QUIT $$STRING(.T,.S,0,.N,.E)
 IF $EXTRACT(T,S("p"),S("p")+3)="true" SET S("p")=S("p")+4 QUIT 1
 IF $EXTRACT(T,S("p"),S("p")+4)="false" SET S("p")=S("p")+5 QUIT 1
 IF $EXTRACT(T,S("p"),S("p")+3)="null" SET S("p")=S("p")+4 QUIT 1
 IF C="-"!(C?1N) QUIT $$NUMBER(.T,.S,.E)
 SET E="Expected a JSON value." QUIT 0
OBJECT(T,S,D,E)
 NEW K,SEEN,OK,C,P,RAW
 SET S("p")=S("p")+1,OK=1
 DO WS(.T,.S)
 ; The pinned decoder uses a single property-mode flag, not a stack.
 ; A nested empty object leaves it in property mode, so later array values
 ; can be misread as indirect-reference names. Reject before native decode.
 IF $EXTRACT(T,S("p"))="}",D>1 SET E="Nested empty objects are not supported by the pinned codec sandbox." QUIT 0
 IF $EXTRACT(T,S("p"))="}" SET S("p")=S("p")+1 QUIT 1
 FOR  DO  QUIT:'OK!(C="}")
 . SET C=""
 . DO WS(.T,.S)
 . IF '$$STRING(.T,.S,1,.K,.E) SET OK=0 QUIT
 . IF $DATA(SEEN(K)) SET E="Duplicate JSON object key.",OK=0 QUIT
 . SET SEEN(K)=1
 . IF D=1,S("mode")="template",(K="meta"!(K="blocks")) SET E="Reserved MIOTPL context key.",OK=0 QUIT
 . DO WS(.T,.S)
 . IF $EXTRACT(T,S("p"))'=":" SET E="Expected colon after object key.",OK=0 QUIT
 . SET S("p")=S("p")+1
 . DO WS(.T,.S) SET P=S("p")
 . IF '$$VALUE(.T,.S,D+1,.E) SET OK=0 QUIT
 . IF D=1,S("mode")="jwt",(K="exp"!(K="nbf")!(K="iat")) DO  QUIT:'OK
 . . SET RAW=$EXTRACT(T,P,S("p")-1)
 . . IF RAW'?1.10N SET E="JWT time claims must be nonnegative integer JSON numbers (seconds).",OK=0
 . DO WS(.T,.S) SET C=$EXTRACT(T,S("p")),S("p")=S("p")+1
 . IF C'=",",C'="}" SET E="Expected comma or closing object brace.",OK=0
 QUIT OK
ARRAY(T,S,D,E)
 NEW N,C,OK
 SET S("p")=S("p")+1,N=0,OK=1
 DO WS(.T,.S)
 IF $EXTRACT(T,S("p"))="]" SET S("p")=S("p")+1 QUIT 1
 FOR  DO  QUIT:'OK!(C="]")
 . SET C="",N=N+1
 . IF N>8 SET E="Arrays are limited to eight items.",OK=0 QUIT
 . IF '$$VALUE(.T,.S,D+1,.E) SET OK=0 QUIT
 . DO WS(.T,.S) SET C=$EXTRACT(T,S("p")),S("p")=S("p")+1
 . IF C'=",",C'="]" SET E="Expected comma or closing array bracket.",OK=0
 QUIT OK
STRING(T,S,KEY,OUT,E)
 NEW P,C,DONE,OK,N,H
 SET OUT="",P=S("p"),DONE=0,OK=1
 IF $EXTRACT(T,P)'="""" SET E="Expected a quoted JSON string.",OK=0 QUIT OK
 SET P=P+1,N=P
 FOR  DO  QUIT:DONE!'OK
 . IF P>$LENGTH(T) SET E="Unclosed JSON string.",OK=0 QUIT
 . SET C=$EXTRACT(T,P),P=P+1
 . IF C="""" SET DONE=1 QUIT
 . IF P-N>512 SET E="JSON strings are limited to 512 source characters.",OK=0 QUIT
 . IF $ASCII(C)<32 SET E="Unescaped control character in JSON string.",OK=0 QUIT
 . IF C'=$CHAR(92) SET OUT=OUT_C QUIT
 . IF KEY SET E="Escaped object keys are disabled.",OK=0 QUIT
 . SET C=$EXTRACT(T,P),P=P+1
 . IF C="u" DO  QUIT
 . . SET H=$EXTRACT(T,P,P+3)
 . . IF $LENGTH(H)'=4!($EXTRACT(H,1,2)'="00") SET E="Only printable ASCII Unicode escapes are supported.",OK=0 QUIT
 . . IF '$$ISHEX2^MIOFNC($EXTRACT(H,3,4)) SET E="Invalid Unicode escape.",OK=0 QUIT
 . . SET H=$$HEX2DEC^MIOFNC($EXTRACT(H,3,4))
 . . IF H<32!(H>126) SET E="Only printable ASCII Unicode escapes are supported.",OK=0 QUIT
 . . SET P=P+4
 . IF C=""!(($CHAR(34,92)_"/bfnrt")'[C) SET E="Invalid JSON escape.",OK=0
 IF OK,KEY,'$$KEY(OUT) SET E="Keys must start with a letter or underscore and contain only letters, digits, underscore or hyphen (32 max).",OK=0
 SET S("p")=P
 QUIT OK
KEY(K)
 NEW I,C,OK,A
 SET A="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz_",OK=1
 IF K=""!($LENGTH(K)>32) QUIT 0
 IF A'[$EXTRACT(K) QUIT 0
 SET A=A_"0123456789-"
 FOR I=2:1:$LENGTH(K) SET C=$EXTRACT(K,I) IF A'[C SET OK=0 QUIT
 QUIT OK
NUMBER(T,S,E)
 NEW P,B,C,START
 SET P=S("p"),START=P
 IF $EXTRACT(T,P)="-" SET P=P+1
 SET C=$EXTRACT(T,P)
 IF C'?1N SET E="Invalid JSON number." QUIT 0
 IF C="0" SET P=P+1
 ELSE  FOR  QUIT:$EXTRACT(T,P)'?1N  SET P=P+1
 IF $EXTRACT(T,P)="." DO
 . SET P=P+1,B=P
 . FOR  QUIT:$EXTRACT(T,P)'?1N  SET P=P+1
 . IF B=P SET E="Invalid JSON fraction."
 IF E'="" QUIT 0
 SET C=$EXTRACT(T,P)
 IF C="e"!(C="E") DO
 . SET P=P+1,C=$EXTRACT(T,P)
 . IF C="+"!(C="-") SET P=P+1
 . SET B=P
 . FOR  QUIT:$EXTRACT(T,P)'?1N  SET P=P+1
 . IF B=P SET E="Invalid JSON exponent." QUIT
 . IF P-B>2 SET E="JSON exponent exceeds the sandbox range." QUIT
 . IF +$EXTRACT(T,B,P-1)>12 SET E="JSON exponent exceeds the sandbox range."
 IF E'="" QUIT 0
 IF P-START>24 SET E="JSON number is too long." QUIT 0
 SET S("p")=P
 QUIT 1
