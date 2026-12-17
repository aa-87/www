(function(init){if(window.MIOPage)window.MIOPage.register("/public/academy.js",init);else init();}(function(){
'use strict';
var modules=[{"id":"foundations","lessons":["install","startup","configuration","registration","handler"]},{"id":"http-routing","lessons":["methods","parameters","precedence","query","headers","body","responses"]},{"id":"ssr","lessons":["render","interpolation","escaping","sections","lists","partials","inheritance","cache"]},{"id":"data-apps","lessons":["tree","json","forms","crud","pagination","redirects"]},{"id":"realtime","lessons":["upgrade","message","persistent","counter","limits","client"]},{"id":"security","lessons":["trust","api-keys","rbac","jwt","origins","template-safety","resource-limits","error-disclosure"]},{"id":"internals","lessons":["lifecycle","init","trie","streaming","regression"]},{"id":"production","lessons":["proxy","static","operations","release","capstone"]}],ids=modules.reduce(function(a,m){return a.concat(m.lessons);},[]),key='mio-academy-progress-v1',done=new Set(),available=true;
function read(){try{var value=JSON.parse(localStorage.getItem(key)||'[]');done=new Set(Array.isArray(value)?value.filter(function(id){return ids.indexOf(id)>=0;}):[]);}catch(e){available=false;}}
function save(){try{localStorage.setItem(key,JSON.stringify(ids.filter(function(id){return done.has(id);})));}catch(e){available=false;}}
function el(id){return document.getElementById(id);}
function update(){
 var count=ids.filter(function(id){return done.has(id);}).length,p=el('academy-progress-text'),bar=el('academy-progress-bar'),resume=el('academy-resume'),reset=el('academy-reset'),note=el('academy-storage-note');
 if(p)p.textContent=count+' of '+ids.length+' lessons completed';
 if(bar)bar.value=count;
 if(resume){var next=ids.find(function(id){return !done.has(id);});resume.href=next?'/academy/'+next:'/academy#module-foundations';resume.textContent=next?(count?'Continue learning →':'Start first lesson →'):'Review curriculum →';}
 if(reset){reset.hidden=false;reset.disabled=count===0;}
 if(note&&!available)note.textContent='Browser storage unavailable; progress is only retained on this page.';
 document.querySelectorAll('[data-module-progress]').forEach(function(node){var m=modules.find(function(x){return x.id===node.dataset.moduleProgress;});if(m)node.textContent=m.lessons.filter(function(id){return done.has(id);}).length+' of '+m.lessons.length+' completed';});
 document.querySelectorAll('[data-lesson-link]').forEach(function(a){var yes=done.has(a.dataset.lessonLink);a.classList.toggle('is-complete',yes);a.querySelector('.lesson-state').textContent=yes?'✓':'→';if(yes)a.setAttribute('aria-label',a.textContent.trim()+' Completed');else a.removeAttribute('aria-label');});
 var lesson=document.querySelector('[data-lesson]'),button=el('academy-complete'),status=el('academy-lesson-status');
 if(lesson&&button){var id=lesson.dataset.lesson,yes=done.has(id);button.hidden=ids.indexOf(id)<0;button.setAttribute('aria-pressed',String(yes));button.textContent=yes?'Completed — undo':'Mark lesson complete';if(status)status.textContent=(yes?'Lesson marked complete.':'Completion is self-reported.')+(!available?' Browser storage unavailable.':'');}
}
read();update();
var button=el('academy-complete'),lesson=document.querySelector('[data-lesson]');if(button&&lesson)button.addEventListener('click',function(){var id=lesson.dataset.lesson;if(ids.indexOf(id)<0)return;read();if(done.has(id))done.delete(id);else done.add(id);save();update();});
var reset=el('academy-reset');if(reset)reset.addEventListener('click',function(){if(!window.confirm('Reset all academy progress on this browser?'))return;done.clear();save();update();});
function onStorage(e){if(e.key===key||e.key===null){read();update();}}
window.addEventListener('storage',onStorage);
document.addEventListener('mio:before-swap',function(){window.removeEventListener('storage',onStorage);},{once:true});
}));
