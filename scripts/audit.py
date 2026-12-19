#!/usr/bin/env python3
"""Repository and optional rendered-site checks. No production crawling by default."""
import argparse
import collections
import json
import pathlib
import re
import sys
import time
import urllib.error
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
        self.meta, self.title, self.in_title = {}, "", False
        self.feed(html)
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if "id" in a: self.ids.append(a["id"])
        if tag == "h1": self.h1 += 1
        if tag == "main": self.main += 1
        if tag == "title": self.in_title = True
        if tag == "meta":
            key = a.get("name") or a.get("property")
            if key: self.meta[key] = a.get("content", "")
        if tag == "link" and a.get("rel") == "canonical": self.canon.append(a.get("href"))
        if tag in ("a", "link", "script", "img", "form"):
            u = a.get("href") or a.get("src") or a.get("action")
            if u: self.links.append(u)
        if tag == "img": check("alt" in a, "image missing alt: " + str(a.get("src")))

    def handle_endtag(self, tag):
        if tag == "title": self.in_title = False
    def handle_data(self, data):
        if self.in_title: self.title += data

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
    check(len(PAGES)==len(manifest["pages"])==192, "page count or duplicate route")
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
    header = (ROOT/"templates/head.html").read_text()
    check('class="nav-build"' not in header, "obsolete Build menu")
    check('href="/learn">Learn MUMPS' in header and 'href="/developers">For Developers' in header, "direct audience navigation")
    nav = re.search(r'<nav class="primary-nav"[^>]*>(.*?)</nav>', header, re.S)
    check(nav is not None and re.findall(r'href="([^"]+)"', nav[1]) == ["/learn","/developers","/reference","/utilities","/playground","/engineering"], "six ordered direct primary links")
    home = (ROOT/"templates/home.html").read_text()
    check('id="learn-mumps"' in home and 'id="miows-web-server"' in home, "separate homepage language and server pathways")
    check('href="/miows">Explore MIOWS' in home, "prominent MIOWS product link")
    product = (ROOT/"templates/miows.html").read_text()
    check('href="https://github.com/aa-87/MIOWS"' in product, "MIOWS source link")
    for route in ("/start","/academy","/guide","/reference","/engineering","/examples","/learn"):
        check(f'href="{route}"' in product, "MIOWS destination "+route)
    developers = expand("developers")
    check('id="intermediate-title"' in developers and 'id="advanced-title"' in developers, "developer pathways")
    for route in ("/miows","/start","/guide","/academy","/lab","/examples","/reference"):
        check(f'href="{route}"' in developers, "developer destination "+route)
    playground = expand("playground")
    for panel in ("miotpl","ws","json","jwt"):
        check(f'id="play-{panel}"' in playground, "live playground panel "+panel)
    check('href="/playground">Open live playground' in home, "homepage playground link")
    learn_source = expand("learn")
    check(len(re.findall(r'data-learn-link="\d{2}"',learn_source))==50, "beginner course index")
    for i in range(1,51):
        lesson = expand(f"learn-{i:02}")
        check("Expected terminal output" in lesson and "Reveal answer" in lesson and "Try it yourself" in lesson, f"lesson {i} incomplete")
        check(f'/learn/lesson/{i:02}' in (ROOT/"llms-full.txt").read_text(),f"lesson {i} missing context")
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
            check(bool(page.title.strip()) and page.title.endswith(" | MUMPS.IO"), path+" missing title")
            description = page.meta.get("description", "")
            check(20 <= len(description) <= 160, path+" missing or unbounded description")
            check(page.meta.get("og:title")==page.title==page.meta.get("twitter:title"), path+" social title mismatch")
            check(page.meta.get("og:description")==description==page.meta.get("twitter:description"), path+" social description mismatch")
            check(page.meta.get("og:url")==ORIGIN+path, path+" social URL mismatch")
            check("noindex" not in page.meta.get("robots",""), path+" canonical page noindex")
        descriptions = collections.Counter(p.meta.get("description") for p in rendered.values())
        check(all(n==1 for n in descriptions.values()), "duplicate canonical descriptions")
        check_links(rendered, True)
        for invalid in ("/learn/lesson/00", "/learn/lesson/51", "/learn/lesson/1", "/learn/lesson/not-a-lesson"):
            try:
                get(invalid)
                check(False, invalid+" should return 404")
            except urllib.error.HTTPError as exc:
                check(exc.code==404, invalid+" should return 404")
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
