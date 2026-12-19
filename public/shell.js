/* Progressive SSR navigation: ordinary links stay authoritative. */
(function(){
'use strict';
if(!window.fetch||!window.DOMParser||!window.history.pushState||!window.AbortController)return;
var main=document.getElementById('main');if(!main)return;
var paths=/^\/(?:$|(?:learn|developers|miows|playground|start|guide|examples|about|academy|reference|engineering|utilities|docs|lab|privacy|search)(?:\/[^/]+)*)$/;
var allowed=new Set(['/public/academy.js','/public/engineering.js','/public/lab.js','/public/learn.js','/public/playground.js?v=2']);
var registry=new Map(),pendingScripts=new Map(),initialized=new WeakMap();
function currentScripts(root){return Array.from(root.querySelectorAll('script[src], [data-mio-script]')).map(function(s){return s.getAttribute('data-mio-script')||s.getAttribute('src');});}
function activate(src){
 var root=document.getElementById('main'),init=registry.get(src);
 if(!root||!init||!currentScripts(root).includes(src))return;
 var used=initialized.get(root)||new Set();if(used.has(src))return;used.add(src);initialized.set(root,used);init();
}
window.MIOPage={register:function(src,init){if(!allowed.has(src)||registry.has(src))return;registry.set(src,init);activate(src);}};
function load(src){
 if(registry.has(src)){activate(src);return Promise.resolve();}
 if(pendingScripts.has(src))return pendingScripts.get(src).then(function(){activate(src);});
 var p=new Promise(function(resolve,reject){var s=document.createElement('script');s.src=src;s.async=true;s.onload=function(){if(registry.has(src))resolve();else reject(Error('Missing page initializer'));};s.onerror=function(){pendingScripts.delete(src);s.remove();reject(Error('Page script failed'));};document.head.append(s);});
 pendingScripts.set(src,p);return p;
}
var activeURL=new URL(location.href),controller=null,pendingURL=null,serial=0,scrollTimer=0;
function canUse(url){return url.origin===location.origin&&/^https?:$/.test(url.protocol)&&paths.test(url.pathname)&&!url.pathname.startsWith('/lab/')&&!url.pathname.startsWith('/playground/')&&!/^\/examples\/live\/(?:hello|rest)(?:\/|$)/.test(url.pathname);}
function samePage(a,b){return a.pathname===b.pathname&&a.search===b.search;}
function saveScroll(){
 if(!samePage(new URL(location.href),activeURL))return;
 try{history.replaceState(Object.assign({},history.state,{mio:true,y:window.scrollY}), '', location.href);}catch(e){}
}
try{history.scrollRestoration='manual';saveScroll();}catch(e){}
window.addEventListener('scroll',function(){if(scrollTimer)return;scrollTimer=requestAnimationFrame(function(){scrollTimer=0;if(!controller)saveScroll();});},{passive:true});
var headFields=['meta[name="description"]','link[rel="canonical"]','meta[name="robots"]','meta[property="og:url"]','meta[property="og:title"]','meta[property="og:description"]','meta[name="twitter:title"]','meta[name="twitter:description"]'];
function updateHead(doc){
 document.title=doc.title;
 headFields.forEach(function(sel){var old=document.head.querySelector(sel),next=doc.head.querySelector(sel);if(next){var copy=document.importNode(next,true);if(old)old.replaceWith(copy);else document.head.append(copy);}else if(old)old.remove();});
}
function targetScroll(url,state,focus){
 var target=null;try{if(url.hash)target=document.getElementById(decodeURIComponent(url.hash.slice(1)));}catch(e){}
 if(focus){var node=target||main;if(node===main||node.hasAttribute('tabindex'))node.focus({preventScroll:true});else{node.setAttribute('tabindex','-1');node.focus({preventScroll:true});}}
 if(state&&typeof state.y==='number')window.scrollTo(0,state.y);else if(target)target.scrollIntoView();else window.scrollTo(0,0);
}
function setBusy(b){main.setAttribute('aria-busy',String(b));document.documentElement.classList.toggle('mio-loading',b);}
async function navigate(url,mode,state){
 var ticket=++serial;if(controller)controller.abort();var abort=new AbortController();controller=abort;pendingURL=url.href;
 if(mode==='push')saveScroll();setBusy(true);
 var timer=setTimeout(function(){abort.abort();},10000);
 try{
  var response=await fetch(url.href,{headers:{Accept:'text/html'},credentials:'same-origin',signal:abort.signal});
  if(ticket!==serial)return;
  if(!response.ok||!response.headers.get('Content-Type')?.toLowerCase().includes('text/html')||!samePage(new URL(response.url),url)||new URL(response.url).origin!==location.origin)throw Error('Use native navigation');
  var doc=new DOMParser().parseFromString(await response.text(),'text/html'),incoming=doc.querySelector('main#main');
  if(ticket!==serial)return;
  if(!incoming||doc.querySelectorAll('main').length!==1||!doc.title||!doc.head.querySelector('meta[name="description"]')||!doc.querySelector('.mast'))throw Error('Not a portal page');
  var sources=[];
  incoming.querySelectorAll('script').forEach(function(s){var src=s.getAttribute('src');if(!allowed.has(src)||s.textContent.trim())throw Error('Unsupported page script');sources.push(src);var marker=doc.createElement('template');marker.setAttribute('data-mio-script',src);s.replaceWith(marker);});
  if(mode==='push')history.pushState({mio:true,y:0},'',url.href);
  document.dispatchEvent(new Event('mio:before-swap'));
  var replacement=document.importNode(incoming,true);main.replaceWith(replacement);main=replacement;activeURL=new URL(url.href);updateHead(doc);
  // The document is usable as soon as the SSR markup has been installed.
  // Optional page scripts must not delay first-click focus and visibility.
  if(window.MIOInitDocs)window.MIOInitDocs();
  targetScroll(url,mode==='pop'?state:null,true);saveScroll();
  setBusy(false);
  await Promise.all(sources.map(load));
  if(ticket!==serial)return;
  saveScroll();
 }catch(e){
  if(ticket!==serial)return;
  // A regular request is the fallback for errors, redirects, unknown markup or scripts.
  if(mode==='pop')location.replace(url.href);else location.assign(url.href);
 }finally{clearTimeout(timer);if(ticket===serial){controller=null;pendingURL=null;setBusy(false);}}
}
document.addEventListener('click',function(e){
 if(e.defaultPrevented||e.button!==0||e.metaKey||e.ctrlKey||e.shiftKey||e.altKey)return;
 var a=e.target.closest&&e.target.closest('a[href]');if(!a||a.hasAttribute('download')||(a.target&&a.target.toLowerCase()!=='_self')||a.rel.split(/\s+/).includes('external'))return;
 var url=new URL(a.href,location.href);if(!canUse(url))return;
 // Repeated taps on the pending destination cannot restart or reload it.
 if(controller&&pendingURL===url.href){e.preventDefault();return;}
 if(samePage(url,new URL(location.href)))return;
 e.preventDefault();navigate(url,'push',null);
});
window.addEventListener('popstate',function(e){
 var url=new URL(location.href);if(!canUse(url)){location.reload();return;}
 if(samePage(url,activeURL)){if(controller){serial++;controller.abort();controller=null;pendingURL=null;setBusy(false);}activeURL=url;targetScroll(url,e.state,false);return;}
 navigate(url,'pop',e.state);
});
window.addEventListener('hashchange',function(){if(samePage(new URL(location.href),activeURL)){activeURL=new URL(location.href);saveScroll();}});
}());
