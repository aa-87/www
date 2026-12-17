(function(init){if(window.MIOPage)window.MIOPage.register("/public/engineering.js",init);else init();}(function(){'use strict';
var items=Array.from(document.querySelectorAll('[data-readiness]')),key='mio-readiness-v1',stored=true;
if(!items.length)return;
var count=document.getElementById('readiness-count'),bar=document.getElementById('readiness-bar'),reset=document.getElementById('readiness-reset'),copy=document.getElementById('readiness-copy'),note=document.getElementById('readiness-storage'),feedback=document.getElementById('readiness-feedback');
function read(){try{var raw=JSON.parse(localStorage.getItem(key)||'[]');if(!Array.isArray(raw))raw=[];items.forEach(function(x){x.checked=raw.indexOf(x.dataset.readiness)>=0;});}catch(e){stored=false;}}
function update(){var n=items.filter(function(x){return x.checked;}).length;count.textContent=n+' of '+items.length+' controls reviewed (self-reported)';bar.value=n;reset.disabled=n===0;if(!stored)note.textContent='Storage unavailable; changes remain on this page only.';}
function save(){try{localStorage.setItem(key,JSON.stringify(items.filter(function(x){return x.checked;}).map(function(x){return x.dataset.readiness;})));}catch(e){stored=false;}update();}
read();update();reset.hidden=false;items.forEach(function(x){x.addEventListener('change',save);});reset.addEventListener('click',function(){if(!window.confirm('Reset this browser’s readiness checklist?'))return;items.forEach(function(x){x.checked=false;});save();});
if(navigator.clipboard){copy.hidden=false;copy.addEventListener('click',function(){var summary=['MIOWS deployment self-assessment — not certification',count.textContent].concat(items.map(function(x){return (x.checked?'[x] ':'[ ] ')+x.parentElement.querySelector('strong').textContent;})).join('\n');navigator.clipboard.writeText(summary).then(function(){feedback.textContent='Review summary copied.';},function(){feedback.textContent='Clipboard unavailable.';});});}
function onStorage(e){if(e.key===key||e.key===null){read();update();}}
window.addEventListener('storage',onStorage);
document.addEventListener('mio:before-swap',function(){window.removeEventListener('storage',onStorage);},{once:true});
}));
