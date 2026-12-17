(function(init){if(window.MIOPage)window.MIOPage.register("/public/learn.js",init);else init();}(function(){
'use strict';
var key='mio-learn-progress-v1',ids=Array.from({length:50},function(_,i){return String(i+1).padStart(2,'0');}),done=new Set(),available=true;
var root=document.getElementById('main');
if(!root)return;
var $=function(s){return root.querySelector(s);},all=function(s){return Array.from(root.querySelectorAll(s));};
function read(){try{var v=JSON.parse(localStorage.getItem(key)||'[]');done=new Set(Array.isArray(v)?v.filter(function(id){return ids.includes(id);}):[]);}catch(e){available=false;}}
function save(){try{localStorage.setItem(key,JSON.stringify(Array.from(done)));}catch(e){available=false;}}
var lesson=$('[data-learn-lesson]'),id=lesson&&lesson.dataset.learnLesson,button=$('[data-learn-complete]');
function update(){
 var count=$('[data-learn-count]'),bar=$('[data-learn-bar]'),resume=$('[data-learn-resume]'),reset=$('[data-learn-reset]'),storage=$('[data-learn-storage]'),status=$('[data-learn-lesson-status]');
 if(count)count.textContent=done.size+' of 50 lessons completed';if(bar){bar.value=done.size;bar.hidden=false;}
 if(resume){var next=ids.find(function(n){return !done.has(n);});resume.href=next?'/learn/lesson/'+next:'/developers';resume.textContent=next?(done.size?'Resume lesson ':'Start lesson ')+next+' →':'Continue to Developer Center →';}
 if(reset)reset.hidden=false;
 if(storage)storage.textContent=available?'Progress stays in this browser. No account required.':'Browser storage unavailable; completion is temporary.';
 all('[data-learn-module]').forEach(function(el){var start=(Number(el.dataset.learnModule)-1)*10;el.textContent=ids.slice(start,start+10).filter(function(n){return done.has(n);}).length+' of 10 completed';});
 all('[data-learn-link]').forEach(function(a){var yes=done.has(a.dataset.learnLink);a.querySelector('[data-learn-state]').textContent=yes?'✓':'→';a.setAttribute('aria-label',a.textContent.trim()+(yes?' completed':''));});
 if(button&&ids.includes(id)){var yes=done.has(id);button.hidden=false;button.setAttribute('aria-pressed',String(yes));button.textContent=yes?'Completed — undo':'Mark lesson complete';if(status)status.textContent=(yes?'Lesson completed.':'Completion is self-reported.')+(available?'':' Browser storage unavailable.');}
}
read();update();
if(button&&ids.includes(id))button.addEventListener('click',function(){if(available)read();if(done.has(id))done.delete(id);else done.add(id);save();update();});
var reset=$('[data-learn-reset]');if(reset)reset.addEventListener('click',function(){if(confirm('Reset Learn MUMPS progress in this browser?')){done.clear();save();update();}});
function changed(e){if(e.key===key||e.key===null){read();update();}}
window.addEventListener('storage',changed);
document.addEventListener('mio:before-swap',function(){window.removeEventListener('storage',changed);},{once:true});
var frames=all('[data-learn-frame]'),lines=all('[data-learn-line]'),controls=$('[data-learn-step-controls]'),prev=$('[data-learn-prev]'),next=$('[data-learn-next]'),step=$('[data-learn-step-status]'),i=0;
function show(){frames.forEach(function(f,j){f.hidden=i!==j;f.open=i===j;});var line=frames[i].dataset.learnLineIndex;lines.forEach(function(l){l.classList.toggle('active',l.dataset.learnLine===line);});step.textContent='Step '+(i+1)+' / '+frames.length;prev.disabled=i===0;next.disabled=i===frames.length-1;}
if(frames.length&&controls){controls.hidden=false;prev.addEventListener('click',function(){if(i>0){i--;show();}});next.addEventListener('click',function(){if(i+1<frames.length){i++;show();}});show();}
}));
