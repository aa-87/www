#!/usr/bin/env python3
"""Repository and optional rendered-site checks. No production crawling by default."""
import argparse
import collections
import json
import pathlib
import re
import sys
import time
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
from html.parser import HTMLParser

ROOT = pathlib.Path(__file__).resolve().parents[1]
manifest = json.loads((ROOT / "content/site-pages.json").read_text())
ORIGIN = manifest["origin"]
PAGES = {p["path"]: p["template"] for p in manifest["pages"]}
errors = []
def check(ok, message):
    if not ok:
        errors.append(message)

class Page(HTMLParser):
    def __init__(self, html):
        super().__init__(convert_charrefs=True)
        self.ids, self.links, self.canon, self.h1 = [], [], [], 0
        self.main = 0
        self.feed(html)
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if "id" in a: self.ids.append(a["id"])
        if tag == "h1": self.h1 += 1
        if tag == "main": self.main += 1
        if tag == "link" and a.get("rel") == "canonical": self.canon.append(a.get("href"))
        if tag in ("a", "link", "script", "img", "form"):
            u = a.get("href") or a.get("src") or a.get("action")
            if u: self.links.append(u)
        if tag == "img": check("alt" in a, "image missing alt: " + str(a.get("src")))

def expand(name, stack=()):
    if name in stack:
        raise ValueError("partial cycle: " + name)
    html = (ROOT / "templates" / (name + ".html")).read_text()
    return re.sub(r"\{\{>\s*([\w-]+)\s*\}\}", lambda m: expand(m[1], stack+(name,)), html)

def check_links(pages, rendered=False):
    dynamic = {"/search", "/lab/run", "/examples/live/hello", "/examples/live/rest",
               "/examples/live/blog", "/examples/live/contacts", "/robots.txt",
               "/sitemap.xml", "/llms.txt", "/llms-full.txt"}
    for path, page in pages.items():
        for link in page.links:
            if "{{" in link or not link: continue
            u = urllib.parse.urlsplit(link)
            if u.scheme or u.netloc: continue
            target = u.path or path
            if target.startswith("/public/"):
                check((ROOT / target.lstrip("/")).is_file(), path+" missing asset "+target)
            elif target.startswith("/"):
                check(target in PAGES or target in dynamic, path+" unknown route "+target)
                if u.fragment and target in pages:
                    check(urllib.parse.unquote(u.fragment) in pages[target].ids, path+" missing anchor "+link)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--live", action="store_true", help="check private loopback server on port 9080")
    args = parser.parse_args()
    check(len(PAGES)==len(manifest["pages"])==138, "page count or duplicate route")
    catalog = (ROOT/"routines/MIOWEBR.m").read_text()
    actual = re.findall(r'SET A\(\d+,"template"\)="([^"]+)",A\(\d+,"path"\)="([^"]+)"', catalog)
    check(dict((p,t) for t,p in actual)==PAGES and len(actual)==len(PAGES), "M catalog drift")
    pages = {}
    for path, name in PAGES.items():
        html = expand(name)
        check(html.isascii(), path+" non-ASCII template source: use HTML entities for pinned MIOTPL byte reader")
        page = Page(html)
        pages[path] = page
        check(page.h1==1, path+" expected one h1")
        check(page.main==1, path+" expected one main")
        check(len(page.ids)==len(set(page.ids)), path+" duplicate id")
    check_links(pages)
    if args.live:
        base = "http://127.0.0.1:9080"
        def get(path):
            time.sleep(0.08)
            with urllib.request.urlopen(base+path, timeout=10) as response:
                return response.read(900001).decode("utf-8"), response.headers
        sitemap, headers = get("/sitemap.xml")
        check("application/xml" in headers.get("Content-Type",""), "sitemap MIME")
        ns = {"s":"http://www.sitemaps.org/schemas/sitemap/0.9"}
        locs = [x.text for x in ET.fromstring(sitemap).findall("s:url/s:loc",ns)]
        check(set(locs)=={ORIGIN+p for p in PAGES} and len(locs)==len(PAGES), "sitemap coverage")
        rendered = {}
        for path in PAGES:
            body, _ = get(path)
            page = Page(body)
            rendered[path] = page
            check(page.canon==[ORIGIN+path], path+" canonical mismatch")
            check(page.h1==1 and page.main==1, path+" rendered structure")
            check(len(page.ids)==len(set(page.ids)), path+" duplicate rendered id")
        check_links(rendered, True)
        for path in ("/search?q=MIOTPL","/reference?q=MIOTPL","/examples/live/blog","/examples/live/contacts"):
            body,_ = get(path)
            check('content="noindex, follow"' in body, path+" missing noindex")
        for path in ("/llms.txt","/llms-full.txt"):
            body,_ = get(path)
            check(body==(ROOT/path.lstrip("/")).read_text(), path+" context mismatch")
        check("Sitemap: "+ORIGIN+"/sitemap.xml" in get("/robots.txt")[0], "robots sitemap")
    if errors:
        for e in errors: print("FAIL:", e)
        return 1
    print(f"PASS: {len(PAGES)} page catalog, structure and internal links" + ("; live metadata and discovery" if args.live else " (source)"))
    return 0
if __name__ == "__main__":
    sys.exit(main())
