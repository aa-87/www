MIOWEB ; MUMPS.IO developer portal
 DO start^MIO(9080,"REG^MIOWEB")
 QUIT
serve
 DO serve^MIO(9080,"REG^MIOWEB")
 QUIT
REG(CONF)
 SET CONF("templates","root")="templates/"
 SET CONF("templates","ext")=".html"
 SET CONF("server","templateDir")="templates"
 SET CONF("server","static","enabled")=1
 SET CONF("server","static","mount")="/public"
 SET CONF("server","static","root")="public"
 DO REG^MIOSTATIC(.CONF)
 DO GET^MIO("/","HOME^MIOWEB")
 DO GET^MIO("/developers","DEVELOPERS^MIOWEB")
 DO GET^MIO("/miows","MIOWS^MIOWEB")
 DO GET^MIO("/start","START^MIOWEB")
 DO GET^MIO("/guide","GUIDE^MIOWEB")
 DO GET^MIO("/examples","EXAMPLES^MIOWEB")
 DO GET^MIO("/about","ABOUT^MIOWEB")
 DO GET^MIO("/docs/:slug","DOC^MIOWEBD")
 DO GET^MIO("/search","SEARCH^MIOWEBD")
 DO GET^MIO("/reference","INDEX^MIOWEBA")
 DO GET^MIO("/reference/:slug","DETAIL^MIOWEBA")
 DO REG^MIOWEBL(.CONF)
 DO REG^MIOWEBP(.CONF)
 DO REG^MIOWEBX(.CONF)
 DO REG^MIOWEBE(.CONF)
 DO REG^MIOWEBG(.CONF)
 DO REG^MIOWEBR(.CONF)
 DO REG^MIOWEBU(.CONF)
 DO REG^MIOWEBN(.CONF)
 QUIT
HOME(DEV,CONF,REQ,CTX)
 DO PAGE(.DEV,.CONF,.CTX,"home","Learn MUMPS and build with MIOWS","Learn the M language independently and build native web applications with MIOWS.")
 QUIT
DEVELOPERS(DEV,CONF,REQ,CTX)
 DO PAGE(.DEV,.CONF,.CTX,"developers","MUMPS for intermediate and advanced developers","Explore native M language topics, standalone utilities and advanced native web development.")
 QUIT
MIOWS(DEV,CONF,REQ,CTX)
 DO PAGE(.DEV,.CONF,.CTX,"miows","MIOWS - native M web server","Open-source HTTP, WebSocket and SSR applications in native M on YottaDB.")
 QUIT
START(DEV,CONF,REQ,CTX)
 DO PAGE(.DEV,.CONF,.CTX,"start","Getting started with MIOWS","Run your first native web application.")
 QUIT
GUIDE(DEV,CONF,REQ,CTX)
 DO PAGE(.DEV,.CONF,.CTX,"guide","Developer guide","Explore the MIOWS technical documentation.")
 QUIT
EXAMPLES(DEV,CONF,REQ,CTX)
 DO PAGE(.DEV,.CONF,.CTX,"examples","Example applications","Learn from runnable MIOWS applications.")
 QUIT
ABOUT(DEV,CONF,REQ,CTX)
 DO PAGE(.DEV,.CONF,.CTX,"about","About MUMPS.IO","A developer portal for MIOWS.")
 QUIT
PAGE(DEV,CONF,CTX,NAME,TITLE,DESC)
 NEW DATA,ERR
 SET DATA("title")=TITLE,DATA("description")=DESC
 SET DATA("version")="1.0"
 DO META^MIOWEBR(NAME,.DATA)
 DO RENDER^MIO(.DEV,.CONF,.CTX,NAME,.DATA,.ERR)
 QUIT
