#!/usr/bin/env python3
"""Derive unique trusted descriptions from committed page content, not requests."""
import argparse, html, json, pathlib, re, textwrap, unicodedata
root=pathlib.Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser()
parser.add_argument("--check",action="store_true")
args=parser.parse_args()
catalog=json.loads((root/"content/site-pages.json").read_text())["pages"]
def clean(t):
    t=html.unescape(re.sub(r"<[^>]*>"," ",t))
    t=t.replace("’","'").replace("–","-").replace("—","-").replace("→"," to ")
    return " ".join(unicodedata.normalize("NFKD",t).encode("ascii","ignore").decode().split())
override={
"home":"Learn the MUMPS programming language independently, or build HTTP, WebSocket and server-rendered applications with the open-source MIOWS web server.",
"playground":"Try MIOTPL templates, native JSON encoding and decoding, a live WebSocket echo, and HS256 demonstration JWT signing and verification on MIOWS.",
"miows":"Discover MIOWS, the MIT-licensed native MUMPS web server for YottaDB. Build HTTP APIs, server-rendered websites and real-time WebSocket applications.",
"learn":"Learn the MUMPS (M) programming language with 50 lessons, guided terminal traces, memory snapshots and projects. No web server required.",
"developers":"Explore intermediate and advanced MUMPS language topics, standalone native libraries and a separate MIOWS web development pathway.",
"start":"Install YottaDB and MIOWS, launch the native M web server in an isolated database, and run your first web application.",
"about":"Discover MUMPS.IO, Ahmed Abdelrazek's learning and technical portal for MUMPS and the native MIOWS server."
}
doc={
"getting-started":"Install the MIOWS web server and configure a first application on YottaDB.",
"api":"Learn the public MIOWS entry points for server startup, routing, responses and templates.",
"routing":"Register native M route handlers and understand parameter, wildcard and literal matching.",
"request":"Inspect HTTP requests, query parameters, headers and bounded request bodies in native M.",
"response":"Send HTML, JSON, text, redirects and other HTTP responses through MIOWS.",
"miotpl":"Render Mustache templates with native M, including context trees and reusable partials.",
"template-context":"Understand the M array representation used as a MIOTPL rendering context.",
"architecture":"Explore MIOWS native network, HTTP parser, router, middleware and template subsystems.",
"compatibility":"Review the pinned MIOTPL Mustache compatibility contract and fixture evidence.",
"testing":"Run native MIOWS regression suites in a dedicated disposable YottaDB database.",
"deployment":"Configure MIOWS behind TLS with bounded requests, isolated state and secure deployment practices.",
"api-stability":"Distinguish public APIs from advanced and internal MIOWS routines at the pinned revision.",
"recipes":"Build common MIOWS handlers and application workflows using trusted M routines.",
"llm-guide":"Give coding assistants pinned MIOWS context and validate generated M application code.",
"prompts":"Reuse source-pinned prompts for implementing and reviewing native MIOWS applications.",
"mioauth-key-model":"Study the MIOWS authentication key model, verification boundaries and deployment policy."
}
for k,v in doc.items(): override["doc-"+k]=v
def desc(p):
    name=p["template"]
    if name in override: return override[name]
    t=(root/"templates"/(name+".html")).read_text()
    h=clean(re.search(r"<h1[^>]*>(.*?)</h1>",t,re.S)[1])
    lead=re.search(r'<p class="lead"[^>]*>(.*?)</p>',t,re.S)
    assert lead and "{{" not in lead[1] and "{{" not in h,name
    lead=clean(lead[1])
    if name.startswith("learn-"):
        result=f"MUMPS beginner lesson {name[-2:]}: {h}. {lead}"
    elif name.startswith("ref-"):
        result=f"MIOWS API reference: {h}. {lead}"
    else:
        result=f"{h.rstrip('.')}. {lead}"
    return textwrap.shorten(result,width=158,placeholder="...")
values=[(p["template"],desc(p)) for p in catalog]
assert len(set(v for _,v in values))==len(values),"Duplicate description"
def quote(s): return '"'+s.replace('"','""')+'"'
m="MIOWEBSEO ; Generated canonical page descriptions - scripts/build-seo.py\n QUIT\nDESC(NAME,FALLBACK)\n"
for name,value in values: m+=f" IF NAME={quote(name)} QUIT {quote(value)}\n"
m+=" QUIT FALLBACK\n"
p=root/"routines/MIOWEBSEO.m"
if args.check: assert p.read_text()==m,"Regenerate SEO descriptions"
else: p.write_text(m,encoding="ascii")
