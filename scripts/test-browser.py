#!/usr/bin/env python3
"""Optional Playwright check: static SSR fixture or isolated live portal."""
import argparse, base64, hashlib, html, http.server, json, os, pathlib, re, threading, urllib.parse
from playwright.sync_api import sync_playwright, expect
from audit import expand, PAGES, ORIGIN, ROOT

parser=argparse.ArgumentParser()
parser.add_argument("--live",action="store_true")
args=parser.parse_args()
class Fixture(http.server.SimpleHTTPRequestHandler):
    def __init__(self,*a,**kw): super().__init__(*a,directory=str(ROOT),**kw)
    def do_GET(self):
        path=urllib.parse.urlsplit(self.path).path
        if path in ('/playground/socket','/playground/socket-fixture'):
            # Test-only real RFC6455 echo fixture. Native WebSockets are separately
            # tested in the isolated YottaDB portal job.
            self.protocol_version="HTTP/1.1"
            if self.headers.get("Upgrade","").lower()!="websocket":
                self.send_error(400);return
            key=self.headers["Sec-WebSocket-Key"]
            accept=base64.b64encode(hashlib.sha1((key+"258EAFA5-E914-47DA-95CA-C5AB0DC85B11").encode()).digest()).decode()
            self.send_response_only(101)
            self.send_header("Upgrade","websocket")
            self.send_header("Connection","Upgrade")
            self.send_header("Sec-WebSocket-Accept",accept)
            self.end_headers()
            self.connection.settimeout(8)
            try:
                for _ in range(8):
                    h=self.rfile.read(2)
                    if len(h)!=2 or not h[1]&0x80 or h[1]&127>=126: break
                    mask=self.rfile.read(4)
                    payload=bytes(v^mask[i%4] for i,v in enumerate(self.rfile.read(h[1]&127)))
                    if h[0]==0x88:
                        self.wfile.write(bytes([0x88,len(payload)])+payload)
                        self.wfile.flush()
                        break
                    if h[0]!=0x81: break
                    self.wfile.write(bytes([0x81,len(payload)])+payload)
                    self.wfile.flush()
                else:
                    self.wfile.write(b"\x88\x02\x03\xe8")
                    self.wfile.flush()
            except OSError: pass
            self.close_connection=True
            return
        if path in PAGES:
            body=expand(PAGES[path])
            title=re.search(r'<h1[^>]*>(.*?)</h1>',body,re.S)[1]
            title=html.unescape(re.sub(r'<[^>]+>',' ',title)).strip()
            if "{{" in title: title=PAGES[path]
            body=re.sub(r'{{#canonical}}(.*?){{/canonical}}',lambda m:m[1].replace('{{.}}',ORIGIN+path),body,flags=re.S)
            body=re.sub(r'{{#noindex}}.*?{{/noindex}}','',body,flags=re.S)
            body=body.replace('{{title}}',html.escape(title)).replace('{{description}}','Fixture metadata for '+PAGES[path]).replace('{{version}}','1.0')
            body=re.sub(r'{{[^{}]*}}','',body)
            raw=body.encode();self.send_response(200);self.send_header('Content-Type','text/html; charset=utf-8');self.send_header('Content-Length',str(len(raw)));self.end_headers();self.wfile.write(raw)
        elif path.startswith('/public/'): super().do_GET()
        elif path.startswith('/learn/lesson/'): self.send_error(404)
        else: self.send_error(404)
    def log_message(self,*a): pass
server=None
if args.live: base='http://127.0.0.1:9080'
else:
    server=http.server.ThreadingHTTPServer(('127.0.0.1',0),Fixture);threading.Thread(target=server.serve_forever,daemon=True).start();base='http://127.0.0.1:'+str(server.server_port)
try:
    with sync_playwright() as pw:
        browser=pw.chromium.launch(executable_path=os.environ.get('CHROMIUM_BIN'),args=['--no-sandbox'])
        page=browser.new_page(viewport={'width':1280,'height':900})
        errors=[];page.on('pageerror',lambda e: errors.append(str(e)))
        page.goto(base+'/')
        page.evaluate("window.shellMarker=123; window.headerNode=document.querySelector('.mast')")
        def assert_shell(path):
            expect(page).to_have_url(base+path)
            page.wait_for_function("document.getElementById('main').getAttribute('aria-busy') === 'false'")
            assert page.evaluate("window.shellMarker===123 && document.querySelector('.mast')===window.headerNode")
            expect(page.locator('link[rel=canonical]')).to_have_attribute('href',ORIGIN+path)
        expect(page.locator('#learn-mumps a.primary')).to_have_attribute('href','/learn')
        expect(page.locator('#miows-web-server a.primary')).to_have_attribute('href','/miows')
        page.locator('.hero a[href="/miows"]').click();assert_shell('/miows')
        expect(page.locator('main h1')).to_have_text('MIOWS: the native M web server.')
        expect(page.locator('main h1')).to_be_in_viewport()
        expect(page.locator('.nav-developers')).to_have_attribute('aria-current','location')
        page.locator('.hero a[href="/start"]').click();assert_shell('/start')
        page.go_back();assert_shell('/miows')
        page.go_back();assert_shell('/')
        # Test UI behavior with deterministic fixture responses. Actual native endpoints
        # are separately exercised by test-playground.py against YottaDB.
        seen=[]
        def play_response(route):
            op=route.request.url.rsplit('/',1)[-1]
            data=urllib.parse.parse_qs(route.request.post_data or '',keep_blank_values=True)
            seen.append((op,data))
            if op=='template':
                route.fulfill(status=200,content_type='text/plain',body='<script>window.playInjection=1</script>')
            elif op=='json-decode':
                route.fulfill(status=200,content_type='text/plain',body='DATA("name") = "Ada"')
            elif op=='json-encode':
                route.fulfill(status=200,content_type='text/plain',body='{"name":"Ada"}')
            elif op=='jwt-sign':
                route.fulfill(status=200,content_type='text/plain',body='header.payload.signature')
            else:
                route.fulfill(status=400,content_type='text/plain',body='Signature mismatch.')
        page.route('**/playground/run/*',play_response)
        page.route('**/playground/socket-status',lambda route:route.fulfill(status=200,content_type='text/plain',body='disabled'))
        page.locator('#live-playground a.primary').click();assert_shell('/playground')
        expect(page.locator('main h1')).to_have_text('Write it. Run it.')
        expect(page.locator('.nav-playground')).to_have_attribute('aria-current','page')
        assert page.locator('.nav-developers').get_attribute('aria-current') is None
        page.wait_for_function("document.querySelector('main').dataset.playReady==='1'")
        page.locator('#play-preset').select_option('invoice')
        assert 'invoice.number' in page.locator('#play-template').input_value()
        page.locator('#play-template').fill('{{value}}')
        page.locator('#play-context').fill('{"value":"test"}')
        page.locator('[data-play-run="template"]').click()
        expect(page.locator('#play-template-output')).to_have_text('<script>window.playInjection=1</script>')
        assert page.evaluate('window.playInjection===undefined')
        assert seen[-1]==('template',{'input':['{{value}}'],'context':['{"value":"test"}']})
        page.locator('#play-json-input').fill('{"name":"Ada"}')
        page.locator('[data-play-run="json-decode"]').click()
        expect(page.locator('#play-json-output')).to_have_text('DATA("name") = "Ada"')
        page.locator('[data-play-run="json-encode"]').click()
        expect(page.locator('#play-json-output')).to_have_text('{"name":"Ada"}')
        page.locator('[data-play-run="jwt-sign"]').click()
        expect(page.locator('#play-jwt-token')).to_have_value('header.payload.signature')
        page.locator('#play-jwt-tamper').click()
        assert page.locator('#play-jwt-token').input_value()!='header.payload.signature'
        page.locator('[data-play-run="jwt-verify"]').click()
        expect(page.locator('#play-jwt-output')).to_have_text('Signature mismatch.')
        endpoint=base.replace('http','ws',1)+'/playground/socket'
        server_input=page.locator('#play-ws-server')
        expect(server_input).to_have_value(endpoint)
        expect(page.locator('#play-ws-send')).to_be_disabled()
        server_input.fill('https://example.invalid')
        page.locator('#play-ws-connect').click()
        expect(page.locator('#play-ws-status')).to_contain_text('Enter a valid')
        server_input.fill(endpoint)
        page.locator('#play-ws-connect').click()
        expect(page.locator('#play-ws-status')).to_have_text('Disabled by operator')
        page.unroute('**/playground/socket-status')
        page.route('**/playground/socket-status',lambda route:route.fulfill(status=200,content_type='text/plain',body='enabled'))
        page.locator('#play-ws-connect').click()
        expect(page.locator('#play-ws-status')).to_have_text('Connected')
        expect(server_input).to_be_disabled()
        expect(page.locator('#play-ws-send')).to_be_enabled()
        expect(page.locator('#play-ws-output')).not_to_contain_text('Hello from MIOWS!')
        for message in ('Hello browser fixture','Second message'):
            page.locator('#play-ws-message').fill(message)
            page.locator('#play-ws-send').click()
            expect(page.locator('#play-ws-output')).to_contain_text('< '+message)
        page.locator('#play-ws-close').click()
        expect(page.locator('#play-ws-status')).to_have_text('Closed normally')
        expect(page.locator('#play-ws-send')).to_be_disabled()
        expect(server_input).to_be_enabled()
        if not args.live:
            page.route('**/playground/socket-status',lambda route:route.abort())
            server_input.fill(endpoint+'-fixture')
            page.locator('#play-ws-connect').click()
            expect(page.locator('#play-ws-status')).to_have_text('Connected')
            page.locator('#play-ws-message').fill('Custom endpoint')
            page.locator('#play-ws-send').click()
            expect(page.locator('#play-ws-output')).to_contain_text('< Custom endpoint')
            page.locator('#play-ws-close').click()
            expect(page.locator('#play-ws-status')).to_have_text('Closed normally')
        for width in (320,390,768,1280):
            page.set_viewport_size({'width':width,'height':850})
            assert page.evaluate('document.documentElement.scrollWidth <= innerWidth+1'),f'playground overflow at {width}'
        page.set_viewport_size({'width':1280,'height':900})
        page.go_back();assert_shell('/')
        page.go_forward();assert_shell('/playground')
        page.wait_for_function("document.querySelector('main').dataset.playReady==='1'")
        page.locator('.nav-learn').click();assert_shell('/learn')
        expect(page.locator('[data-learn-count]')).to_have_text('0 of 50 lessons completed')
        expect(page.locator('[data-learn-link]')).to_have_count(50)
        page.locator('[data-learn-link="03"]').click();assert_shell('/learn/lesson/03')
        expect(page.locator('[data-learn-step-status]')).to_have_text('Step 1 / 3')
        page.locator('[data-learn-next]').click();expect(page.locator('[data-learn-step-status]')).to_have_text('Step 2 / 3')
        page.locator('[data-learn-next]').click();expect(page.locator('[data-learn-frame="2"]')).to_contain_text('Alex')
        page.locator('[data-learn-complete]').click();expect(page.locator('[data-learn-complete]')).to_have_attribute('aria-pressed','true')
        page.go_back();assert_shell('/learn');expect(page.locator('[data-learn-count]')).to_have_text('1 of 50 lessons completed')
        page.go_forward();assert_shell('/learn/lesson/03');expect(page.locator('[data-learn-complete]')).to_have_attribute('aria-pressed','true')
        page.locator('.nav-developers').click();assert_shell('/developers')
        expect(page.locator('.nav-developers')).to_have_attribute('aria-current','page')
        expect(page.locator('#intermediate-title')).to_be_visible();expect(page.locator('#advanced-title')).to_be_visible()
        page.locator('main a[href="/academy"]').click();assert_shell('/academy')
        expect(page.locator('.nav-developers')).to_have_attribute('aria-current','location')
        expect(page.locator('#academy-progress-text')).to_have_text('0 of 50 lessons completed')
        page.locator('[data-lesson-link="install"]').click();assert_shell('/academy/install');expect(page.locator('#academy-complete')).to_be_visible()
        page.locator('.nav-engineering').click();assert_shell('/engineering')
        page.locator('main a[href="/engineering/readiness"]').first.click();assert_shell('/engineering/readiness')
        expect(page.locator('#readiness-reset')).to_be_visible()
        page.locator('.nav-developers').click();assert_shell('/developers')
        page.locator('main a[href="/lab"]').click();assert_shell('/lab')
        expect(page.locator('#lab-step')).to_contain_text('1 /')
        page.locator('#lab-next').click();expect(page.locator('#lab-step')).to_contain_text('2 /')
        page.locator('.nav-learn').click();assert_shell('/learn');expect(page.locator('[data-learn-count]')).to_have_text('1 of 50 lessons completed')
        page.locator('.nav-reference').click();assert_shell('/reference')
        assert not errors,errors
        for width in (320,360,390,768,1024,1280):
            page.set_viewport_size({'width':width,'height':850})
            page.goto(base+'/learn/lesson/03')
            assert page.evaluate('document.documentElement.scrollWidth <= innerWidth+1'),f'horizontal overflow at {width}'
            nav=page.locator('.primary-nav')
            links=nav.locator('a')
            expect(links).to_have_count(6)
            assert links.all_text_contents()==["Learn MUMPS","For Developers","API Reference","Utilities","Playground","Engineering"]
            assert nav.locator('details').count()==0
            bounds=[]
            for link in links.all():
                expect(link).to_be_visible()
                box=link.bounding_box()
                assert 44<=box['height']<=48, (width,box)
                bounds.append(box)
            # All six links are on precisely the same line, with no overlap.
            assert max(b['y'] for b in bounds)-min(b['y'] for b in bounds)<=1,(width,bounds)
            assert all(b['x']-(a['x']+a['width'])>=7 for a,b in zip(bounds,bounds[1:])),(width,bounds)
            fits=nav.evaluate("el => el.scrollWidth <= el.clientWidth + 1")
            if width>=768:
                assert fits,(width,bounds)
                assert all(b['x']>=0 and b['x']+b['width']<=width+1 for b in bounds),(width,bounds)
            else:
                assert nav.evaluate("el => getComputedStyle(el).overflowX === 'auto'")
            mast_height=page.locator('.mast').bounding_box()['height']
            assert mast_height < 130
            if width>=1024:
                assert mast_height < 75,(width,mast_height)
                for selector in ('.brand','#theme'):
                    item=page.locator(selector).bounding_box()
                    assert abs(item['y']+item['height']/2-(bounds[0]['y']+bounds[0]['height']/2))<=3,(width,selector,item,bounds)
                assert page.locator('.brand').bounding_box()['x']+page.locator('.brand').bounding_box()['width']<=bounds[0]['x']
                assert bounds[-1]['x']+bounds[-1]['width']<=page.locator('#theme').bounding_box()['x']
            for link in links.all():
                link.scroll_into_view_if_needed()
                expect(link).to_be_in_viewport()
                assert link.evaluate("el => {const r=el.getBoundingClientRect(); return el.contains(document.elementFromPoint(r.x+r.width/2,r.y+r.height/2))}")
            for link in links.all()[:2]:
                assert link.evaluate("el => parseFloat(getComputedStyle(el).fontWeight)>=750")
                assert link.evaluate("el => getComputedStyle(el).backgroundColor !== 'rgba(0, 0, 0, 0)'")
            # The final link is reachable on narrow screens with the nav's own scroll.
            nav.locator('.nav-engineering').click()
            expect(page).to_have_url(base+'/engineering')
            expect(page.locator('main h1')).to_be_in_viewport()
            nav.locator('.nav-playground').click()
            expect(page).to_have_url(base+'/playground')
            expect(page.locator('main h1')).to_have_text('Write it. Run it.')
            page.locator('.nav-developers').click()
            expect(page).to_have_url(base+'/developers')
            page.wait_for_function("document.getElementById('main').getAttribute('aria-busy') === 'false'")
            expect(page.locator('#intermediate-title')).to_be_visible()
            assert page.evaluate('document.documentElement.scrollWidth <= innerWidth+1'),f'developer page overflow at {width}'

        # Click a pathway link below the fold, hold its optional script request,
        # and verify the destination is shown before the script can finish.
        delayed=browser.new_page(viewport={'width':1024,'height':620})
        held=[]
        delayed.route("**/public/learn.js",lambda route: held.append(route))
        delayed.goto(base+'/')
        delayed.evaluate("window.firstClickMarker=456")
        below=delayed.locator('#learn-mumps a.primary')
        below.scroll_into_view_if_needed()
        assert delayed.evaluate("window.scrollY > 50")
        try:
            below.click()
            expect(delayed).to_have_url(base+'/learn')
            expect(delayed.locator('main h1')).to_have_text('Learn MUMPS.')
            expect(delayed.locator('main h1')).to_be_in_viewport()
            assert delayed.evaluate("window.scrollY < 10 && window.firstClickMarker===456")
            delayed.wait_for_function("document.getElementById('main').getAttribute('aria-busy') === 'false'")
            delayed.wait_for_timeout(150)
            assert len(held)==1, "Expected the first click to request the held lesson script"
            assert delayed.locator('[data-learn-count]').text_content()=='50 lessons across 5 modules'
            # A duplicate tap must not restart the navigation or create history entries.
            delayed.locator('.nav-learn').click()
            assert delayed.evaluate("window.firstClickMarker===456")
        finally:
            for request in held: request.continue_()
        expect(delayed.locator('[data-learn-count]')).to_have_text('0 of 50 lessons completed')
        delayed.go_back();expect(delayed).to_have_url(base+'/')
        delayed.close()

        # Real touch events in both color schemes: each direct link and the
        # underlying destination must open on one tap, with its heading in view.
        for scheme in ('light','dark'):
            touch_context=browser.new_context(viewport={'width':390,'height':850},has_touch=True,is_mobile=True,color_scheme=scheme)
            touch=touch_context.new_page()
            touch.goto(base+'/')
            for selector,path,heading in (('.nav-learn','/learn','Learn MUMPS.'),('.nav-developers','/developers','MUMPS for developers.'),('main a[href="/academy"]','/academy',None),('.nav-engineering','/engineering',None)):
                touch.locator(selector).tap()
                expect(touch).to_have_url(base+path)
                if heading: expect(touch.locator('main h1')).to_have_text(heading)
                expect(touch.locator('main h1')).to_be_in_viewport()
            touch_context.close()

        plain=browser.new_page(java_script_enabled=False,viewport={'width':390,'height':850})
        plain.goto(base+'/')
        plain.locator('.hero a[href="/miows"]').click()
        expect(plain.locator('main h1')).to_have_text('MIOWS: the native M web server.')
        plain.locator('.nav-developers').click()
        expect(plain.locator('#intermediate-title')).to_be_visible()
        expect(plain.locator('#advanced-title')).to_be_visible()
        expect(plain.locator('main a[href="/academy"]')).to_be_visible()
        plain.locator('.nav-learn').click()
        expect(plain.locator('[data-learn-link]')).to_have_count(50)
        plain.locator('[data-learn-link="03"]').click()
        expect(plain.locator('h1')).to_have_text('Remember a value')
        plain.locator('[data-learn-frame="2"] summary').click();expect(plain.locator('[data-learn-frame="2"] .utility-output')).to_contain_text('Alex')
        plain.locator('.learn-answer summary').click();expect(plain.locator('.learn-answer p')).to_be_visible()
        browser.close()
        print('PASS: one-click navigation with delayed scripts, duplicate click protection, touch in both themes, compact single-row navigation at six widths, SEO metadata, back/forward, both courses, checklist, lab and no-JS lessons')
finally:
    if server: server.shutdown()
