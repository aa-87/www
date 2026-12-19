#!/usr/bin/env python3
"""Live private-loopback smoke and adversarial checks; run only in disposable CI."""
import base64, hashlib, hmac, json, os, socket, struct, time
import urllib.error, urllib.parse, urllib.request
BASE="http://127.0.0.1:9080"
KEY=b"mumps-io-public-playground-only"
def request(path, fields=None, status=200, headers=None):
    time.sleep(.08)
    h=dict(headers or {})
    data=None
    if fields is not None:
        data=urllib.parse.urlencode(fields).encode("ascii") if not isinstance(fields,bytes) else fields
        h.setdefault("Content-Type","application/x-www-form-urlencoded")
    req=urllib.request.Request(BASE+path,data=data,headers=h)
    try: res=urllib.request.urlopen(req,timeout=10)
    except urllib.error.HTTPError as e: res=e
    with res:
        raw=res.read(30000).decode("ascii")
        assert res.status==status,(path,res.status,raw)
        if path.startswith("/playground/run") and status!=404:
            assert res.headers.get("Cache-Control")=="no-store",(path,res.headers)
            assert "text/plain" in res.headers.get("Content-Type","")
        return raw
def run(op,input,context=None,status=200):
    fields={"input":input}
    if context is not None: fields["context"]=context
    return request("/playground/run/"+op,fields,status)
page=request("/playground")
assert 'id="play-miotpl"' in page and 'id="play-jwt"' in page
assert run("template","Hello {{name}}!","{\"name\":\"Ada\"}")=="Hello Ada!"
assert "&lt;script&gt;" in run("template","{{value}}",'{"value":"<script>"}')
assert run("template","{{{value}}}",'{"value":"<script>"}')=="<script>"
assert run("template","{{#items}}{{.}},{{/items}}",'{"items":["a","b"]}')=="a,b,"
for tpl,ctx in [
    ("{{>head}}","{}"),("{{= <% %> =}}<%>head%>","{}"),
    ("{{x}}",'{"x":"  $$NOW^MIOSJWT"}'),
    ("{{x}}",'{"meta":{"__ctsp":1,"__cst":["^MIO"]}}'),
    ("{{x}}",r'{"x":"\u0024\u0024NOW^MIOSJWT"}'),
    ("x"*2049,"{}"),
    ("{{#x}}{{#x}}{{#x}}{{#x}}x{{/x}}{{/x}}{{/x}}{{/x}}",'{"x":[1,2]}')
]:
    run("template",tpl,ctx,400)
fixture='{"name":"Ada","items":["a","b"],"active":true}'
assert 'DATA("name") = "Ada"' in run("json-decode",fixture)
assert json.loads(run("json-encode",fixture))==json.loads(fixture)
for bad in ['{"a":tru}', '{"a":1,"a":2}', '{"a":1,}', '{"a":1 "b":2}', r'{"a\u0022":1}', '{"a":[1,2,3,4,5,6,7,8,9]}','{"a":1e99}','{"a":[{},"unsafe name",1]}']:
    run("json-decode",bad,status=400)
request("/playground/run/json-decode",b"input=x&input=y",400)
request("/playground/run/json-decode",b"input=%GG",400)
request("/playground/run/json-decode",b"input="+b"x"*24577,413)
request("/playground/run/json-decode",{"input":"{}"},403,{"Origin":"https://untrusted.invalid"})
request("/playground/run/json-decode",{"input":"{}"},403,{"Sec-Fetch-Site":"cross-site"})
request("/playground/run/json-decode",b"{}",415,{"Content-Type":"text/plain"})
token=run("jwt-sign",'{"sub":"demo"}')
h,p,s=token.split(".")
expected=base64.urlsafe_b64encode(hmac.new(KEY,(h+"."+p).encode(),hashlib.sha256).digest()).decode().rstrip("=")
assert s==expected
assert "Signature: valid" in run("jwt-verify",token)
assert "Signature mismatch" in run("jwt-verify",h+".e30."+s,status=400)
expired=run("jwt-sign",'{"exp":1}')
assert "expired" in run("jwt-verify",expired,status=400)
future=run("jwt-sign",'{"nbf":9999999999}')
assert "not yet valid" in run("jwt-verify",future,status=400)
run("jwt-sign",'{"exp":"123"}',status=400)
assert request("/playground/socket-status")=="enabled"
# RFC6455 test: connect directly to the private native listener; no arbitrary target.
def connect(origin):
    s=socket.create_connection(("127.0.0.1",9080),timeout=8)
    key=base64.b64encode(os.urandom(16)).decode()
    req=(f"GET /playground/socket HTTP/1.1\r\nHost: 127.0.0.1:9080\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Key: {key}\r\nSec-WebSocket-Version: 13\r\nOrigin: {origin}\r\n\r\n")
    s.sendall(req.encode());f=s.makefile("rb")
    line=f.readline();assert b"101" in line,line
    heads={}
    while True:
        line=f.readline()
        if line==b"\r\n":break
        assert line,line
        k,v=line.decode().strip().split(":",1);heads[k.lower()]=v.strip()
    expect=base64.b64encode(hashlib.sha1((key+"258EAFA5-E914-47DA-95CA-C5AB0DC85B11").encode()).digest()).decode()
    assert heads["sec-websocket-accept"]==expect,heads
    return s,f
def send(s,payload,op=1):
    mask=os.urandom(4);n=len(payload);assert n<126
    s.sendall(bytes([0x80|op,0x80|n])+mask+bytes(v^mask[i%4] for i,v in enumerate(payload)))
def frame(f):
    head=f.read(2);assert len(head)==2,head
    n=head[1]&127
    if n==126:n=struct.unpack("!H",f.read(2))[0]
    elif n==127:n=struct.unpack("!Q",f.read(8))[0]
    return head[0]&15,f.read(n)
s,f=connect(BASE)
with s,f:
    for number in range(8):
        msg=f"Hello native MIOWS {number+1}".encode()
        send(s,msg)
        assert frame(f)==(1,msg)
    opcode,payload=frame(f)
    assert opcode==8 and struct.unpack("!H",payload[:2])[0]==1000,(opcode,payload)
for origin,op,msg,code in [("https://untrusted.invalid",1,b"no",1008),(BASE,2,b"binary",1003),(BASE,1,b"",1008)]:
    time.sleep(.15)
    s,f=connect(origin)
    with s,f:
        send(s,msg,op)
        opcode,payload=frame(f)
        assert opcode==8 and struct.unpack("!H",payload[:2])[0]==code,(opcode,payload)
assert run("template","Still working","{}")=="Still working"
print("PASS: live MIOTPL, strict JSON gate, native codecs, independent JWT HMAC, claim and tamper checks, real multi-message WebSocket echo/limit/origin/binary rejection")
