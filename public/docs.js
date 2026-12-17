(function(){
'use strict';
function init(){
 var path=location.pathname;
 document.querySelectorAll('.mast nav a, .docnav a').forEach(function(a){
  var href=a.getAttribute('href');a.removeAttribute('aria-current');
  if(href===path)a.setAttribute('aria-current','page');
  else if(a.closest('.mast')&&href!=='/'&&(path.indexOf(href+'/')===0||(href==='/guide'&&(path.indexOf('/docs/')===0||path==='/search'))))a.setAttribute('aria-current','location');
 });
 var build=document.querySelector('.nav-build');if(build)build.toggleAttribute('data-active',!!build.querySelector('[aria-current]'));
 if(!navigator.clipboard)return;
 document.querySelectorAll('.docbody pre:not(.utility-output)').forEach(function(pre){
  if(pre.dataset.copyBound)return;pre.dataset.copyBound='1';
  var b=document.createElement('button');b.type='button';b.className='copy-code';b.setAttribute('aria-label','Copy code block');b.textContent='Copy code';pre.before(b);
  b.addEventListener('click',function(){navigator.clipboard.writeText(pre.textContent).then(function(){b.textContent='Copied';},function(){b.textContent='Copy failed';});});
 });
}
window.MIOInitDocs=init;init();
}());
