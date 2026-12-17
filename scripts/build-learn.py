#!/usr/bin/env python3
"""Generate trusted SSR lesson templates and M catalog from the pinned course."""
import argparse, html, json, pathlib
ROOT = pathlib.Path(__file__).resolve().parents[1]
course = json.loads((ROOT / "content/learn-curriculum.json").read_text())
lessons = course["lessons"]
modules = course["modules"]
assert len(lessons) == 50 and len(modules) == 5
assert [x["id"] for x in lessons] == [f"{i:02}" for i in range(1,51)]
check = argparse.ArgumentParser()
check.add_argument("--check", action="store_true")
args = check.parse_args()
def write(path, text):
    p = ROOT / path
    if args.check:
        assert p.read_text() == text, f"Regenerate {path}"
    else:
        p.write_text(text, encoding="ascii")
def esc(x):
    return html.escape(str(x)).replace("{","&#123;").replace("}","&#125;").encode("ascii","xmlcharrefreplace").decode("ascii")
def link(l): return "/learn/lesson/" + l["id"]
def mstr(s): return '"' + s.replace('"','""') + '"'
def page(body): return "{{> head}}\n" + body + '\n<script src="/public/learn.js" defer></script>\n{{> foot}}\n'
def lesson_link(l):
    return f'<a class="academy-lesson-link" href="{link(l)}" data-learn-link="{l["id"]}"><span class="lesson-number">{l["id"]}</span><span><strong>{esc(l["title"])}</strong><small>{esc(l["topic"])} &middot; {l["minutes"]} min</small></span><span data-learn-state aria-hidden="true">&#8594;</span></a>'
index = '''<section class="hero learn-hero"><div><p class="eyebrow">MUMPS LANGUAGE / LEARNING PATH</p><h1>Learn MUMPS.</h1><p class="lead">Discover MUMPS (M), a compact programming language with built-in hierarchical data storage. Whether you are new to programming, coming from another language or refreshing your M skills, explore the language at your own pace. This is the language course, not a web server tutorial; you do not need MIOWS.</p><div class="actions"><a class="primary" data-learn-resume href="/learn/lesson/01">Start lesson 01 &#8594;</a><a class="secondary" href="#setup">Set up a local terminal</a></div></div><div class="terminal"><div class="terminalbar"><span>YottaDB / guided example</span><span>01</span></div><pre><code>YDB&gt; WRITE "Hello, world!",!
Hello, world!

YDB&gt; SET city("Alex")="Boston"
YDB&gt; WRITE city("Alex"),!
Boston</code></pre><div class="terminalbar">Readable instructions. Data trees. Real programs.</div></div></section>
<section class="learn-path-choice" aria-label="Choose your learning path"><div><h2>Language foundations</h2><p>Start from the basics or jump to a topic you want to refresh. The course welcomes first-time programmers and developers coming from other languages.</p></div><div><h2>Already comfortable with M?</h2><p>Explore intermediate and advanced language topics, standalone utilities, and a distinct path to web development.</p><a href="/developers">Visit the Developer Center &#8594;</a></div></section>
<div class="learn-progress" data-learn-progress><div><strong data-learn-count>50 lessons across 5 modules</strong><p class="note" data-learn-storage>Progress is stored in this browser only when JavaScript is enabled.</p></div><progress data-learn-bar max="50" value="0" aria-label="Course completion" hidden></progress><button data-learn-reset hidden type="button">Reset progress</button></div>
<section class="section prose" id="setup"><h2>Start without installing anything</h2><p>Every lesson includes short M examples, a guided terminal trace, a memory snapshot and a self-check. The traces are prerecorded teaching examples, not a live M interpreter. No code is sent to the server for execution.</p><h3>Practice in a real terminal</h3><p>For hands-on practice, install <a href="https://docs.yottadb.com/AdminOpsGuide/installydb.html">YottaDB</a> in a supported Linux environment. Use its environment setup to create a separate, disposable learning database and routine directory, never a production database. Open the direct-mode prompt with <code>yottadb -direct</code>. At <code>YDB&gt;</code>, type the example without the prompt and press Enter. Enter <code>HALT</code> to leave direct mode. For examples with a routine label, save the entire listing as the label's <code>.m</code> file, then run it from the shell with <code>yottadb -run ^ROUTINENAME</code>. See the <a href="https://docs.yottadb.com/ProgrammersGuide/devcycle.html">YottaDB development cycle</a> for routine paths and setup.</p></section>
<section class="section" aria-labelledby="course-heading"><h2 id="course-heading">MUMPS language foundations</h2><p class="lead">50 lessons. Work through the course in order or explore individual language topics.</p>'''
for i, name in enumerate(modules):
    group = lessons[i*10:i*10+10]
    index += f'<section class="learn-module" id="module-{i+1}"><h3>{i+1}. {esc(name)}</h3><p data-learn-module="{i+1}" class="note">10 lessons</p><div class="academy-lessons">{"".join(lesson_link(l) for l in group)}</div></section>\n'
index += f'''</section><section class="section prose"><h2>Where to go next</h2><p>Once you are comfortable with M, visit the <a href="/developers">Developer Center for intermediate and advanced M programmers</a>. Explore more language topics and standalone utilities, or discover the separate <a href="/miows">MIOWS web server</a> and follow its <a href="/academy">Developer Academy</a> to build native web applications. The language course does not require MIOWS.</p><p class="note">Adapted from the <a href="{course["source"]}">original Learn MUMPS curriculum</a> by Ahmed Abdelrazek.</p></section>'''
write("templates/learn.html",page(index))
practice = {
"01":"Replace Hello, world! with a greeting of your own in the local terminal.",
"15":"Try an undefined node, a scalar-only node, a descendant-only node and a node with both. Compare the $DATA values 0, 1, 10 and 11.",
"17":"Add a third name to the example and predict its position in the $ORDER traversal.",
"18":"After setting the global in a disposable database, start a fresh direct-mode process and compare $GET(message) with $GET(^SSTLearn(\"message\")).",
"23":"Add NEW count inside change and compare the output with the original.",
"24":"Remove NEW count from change and compare the output.",
"25":"Repeat the call with DO show(.n) and compare the final n value.",
"26":"Remove the dot from the argument, rerun and compare the final n value.",
"29":"Change the spelling of count on a line in the routine, observe the error, then restore it.",
"42":"Run the same create check twice against the same local tree.",
"45":"Change id from J01 to J001 and compare validation results.",
"47":"In two local sessions using the same disposable database, acquire the same lock in one session and try a timed lock in the other. Release the first lock when done.",
"50":"Download SSTJOURNAL.m.txt below, save it as SSTJOURNAL.m in your configured routine directory and run yottadb -run ^SSTJOURNAL. Use fictional entries only."
}
for i,l in enumerate(lessons):
    ident=l["id"]; title=esc(l["title"]); group=modules[i//10]
    assert 0 <= l["answer"] < len(l["choices"])
    frames=l["frames"]
    assert frames and all(0<=f["line"]<len(l["code"]) for f in frames)
    lines="\n".join(f'<span data-learn-line="{k}" class="learn-code-line">{esc(line)}</span>' for k,line in enumerate(l["code"]))
    trace=""
    for k,f in enumerate(frames):
        mem=f["memory"]
        values="".join(f'<tr><th scope="row"><code>{esc(key)}</code></th><td><code>{esc(json.dumps(value,ensure_ascii=False))}</code></td></tr>' for key,value in mem.items())
        memory=f'<table class="learn-memory"><caption class="note">Memory snapshot</caption><tbody>{values}</tbody></table>' if values else '<p class="note">No variables in this snapshot.</p>'
        trace+=f'''<details class="learn-frame" data-learn-frame="{k}" data-learn-line-index="{f["line"]}"{' open' if k==0 else ''}><summary>Step {k+1} &middot; {esc(f["explain"])}</summary><div class="terminal"><div class="terminalbar"><span>Expected terminal output</span><span>Step {k+1}/{len(frames)}</span></div><pre class="utility-output"><code>{esc(f["output"] or "(No output yet)").replace(" "+chr(10),"&#32;"+chr(10))}</code></pre></div>{memory}</details>'''
    # Preserve source exercises where they do not rely on the original site's interactive labs.
    task=practice.get(ident,l["task"])
    if " in the lab" in task or "the linked" in task or "laboratory" in task or "tree inspector" in task:
        task=f"Change an input to this example in a disposable local session. Predict the output before running it."
    source_note=l["practice"] if ident in ("06","10") else "Predict the output before advancing each step. Then try the exercise in your own disposable learning environment."
    routine = l["code"][0].split()[0] if len(l["code"])>1 and l["code"][1].startswith(" ") else ""
    routine_hint=f'<p class="note">Save this listing as <code>{esc(routine)}.m</code> and run <code>yottadb -run ^{esc(routine)}</code> from your local shell.</p>' if routine else '<p class="note">Enter these instructions one at a time in the YottaDB direct-mode prompt.</p>'
    prev=f'<a class="secondary" href="{link(lessons[i-1])}">&#8592; Previous lesson</a>' if i else '<a class="secondary" href="/learn">Course overview</a>'
    nxt=f'<a class="primary" href="{link(lessons[i+1])}">Next lesson &#8594;</a>' if i<49 else '<a class="primary" href="/developers">Continue to Developer Center &#8594;</a>'
    project=''
    if ident=="50":
        project='''<h3>Download the journal project</h3><p><a class="secondary" href="/public/learn/SSTJOURNAL.m.txt" download>Download SSTJOURNAL.m.txt</a></p><p>Use a separate database and routine directory. Create J001, read it, update it, list entries, delete it, then quit. Restart the routine to confirm persistence. Try a duplicate ID and an invalid title. This is a learning example, not a production application.</p>'''
    choices="".join(f'<li>{esc(x)}</li>' for x in l["choices"])
    body=f'''<nav class="learn-crumb" aria-label="Breadcrumb"><a href="/learn">Learn MUMPS</a> / <a href="/learn#module-{i//10+1}">{esc(group)}</a> / Lesson {ident}</nav>
<section class="learn-lesson docbody" data-learn-lesson="{ident}"><header class="learn-lesson-head"><p class="eyebrow">LESSON {ident} / 50 &middot; {esc(l["topic"])} &middot; {l["minutes"]} MIN</p><h1>{title}</h1><p class="lead">{esc(l["goal"])}</p><p>{esc(l["intro"])}</p></header>
<h2>Follow the code</h2><p>{esc(source_note)}</p>{routine_hint}
<div class="learn-trace"><div class="learn-code"><div class="terminalbar"><span>M / example</span><span>Read-only</span></div><pre><code>{lines}</code></pre></div><div class="learn-trace-output"><div class="learn-step-controls" data-learn-step-controls hidden><button type="button" data-learn-prev>Previous step</button><span data-learn-step-status aria-live="polite"></span><button type="button" data-learn-next>Next step</button></div>{trace}</div></div><p class="note">Guided trace, not a live execution. Snapshots represent the example's intended state.</p>
<h2>Check your understanding</h2><p><strong>{esc(l["question"])}</strong></p><ol>{choices}</ol><details class="learn-answer"><summary>Reveal answer</summary><p><strong>{esc(l["choices"][l["answer"]])}.</strong> {esc(l["why"])}</p></details>
<h2>Try it yourself</h2><p>{esc(task)}</p>{project}<p>Use a disposable learning database for global writes, deletes, transactions or locks. <a href="/learn#setup">Local setup</a> &middot; <a href="https://docs.yottadb.com/ProgrammersGuide/{esc(l["reference"])}">YottaDB reference</a></p>
<div class="learn-completion"><button type="button" data-learn-complete hidden>Mark lesson complete</button><p class="note" data-learn-lesson-status aria-live="polite"></p></div>
<nav class="actions learn-next" aria-label="Lesson navigation">{prev}<a class="secondary" href="/learn">All lessons</a>{nxt}</nav></section>'''
    write(f"templates/learn-{ident}.html",page(body))
m='''MIOWEBN ; Beginner curriculum - trusted fixed routes, no code execution
 QUIT
REG(CONF)
 DO GET^MIO("/learn","INDEX^MIOWEBN")
 DO GET^MIO("/learn/lesson/:id","LESSON^MIOWEBN")
 QUIT
INDEX(DEV,CONF,REQ,CTX)
 DO PAGE^MIOWEB(.DEV,.CONF,.CTX,"learn","Learn MUMPS - M language course","Learn the M language with 50 lessons, guided code traces, terminal examples and practical exercises.")
 QUIT
LESSON(DEV,CONF,REQ,CTX)
 NEW ID,TITLE
 SET ID=$$PARAM^MIO(.REQ,"id","")
 SET TITLE=$$TITLE(ID)
 IF TITLE="" DO TEXT^MIO(.DEV,.CONF,.CTX,"Lesson not found",404) QUIT
 DO PAGE^MIOWEB(.DEV,.CONF,.CTX,"learn-"_ID,TITLE_" - Learn MUMPS","Beginner MUMPS programming lesson "_ID)
 QUIT
TITLE(ID)
 IF ID'?2N QUIT ""
'''
for l in lessons:
    m+=f' IF ID={mstr(l["id"])} QUIT {mstr(l["title"])}\n'
m+=' QUIT ""\n'
write("routines/MIOWEBN.m",m)
