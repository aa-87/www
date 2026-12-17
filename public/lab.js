(function(init){if(window.MIOPage)window.MIOPage.register("/public/lab.js",init);else init();}(function(){
'use strict';
var fixtures={"template":{"variable":["Hello, {{name}}!","S DATA(\"name\")=\"M Developer\""],"escape":["<p>{{name}}</p>","S DATA(\"name\")=\"<b>Alex</b>\""],"section":["{{#user}}Hello {{name}}{{/user}}","S DATA(\"user\",\"name\")=\"Alex\""],"inverted":["{{^items}}No items{{/items}}","; No items node"],"list":["{{#items}}{{.}}; {{/items}}","S DATA(\"items\",1)=\"Alpha\",DATA(\"items\",2)=\"Beta\""]},"route":{"literal":["GET /lab/sample/users/me","D GET^MIO(\"/lab/sample/users/me\",\"SAMPLE^MIOWEBL\")"],"parameter":["GET /lab/sample/users/42","D GET^MIO(\"/lab/sample/users/:id\",\"SAMPLE^MIOWEBL\")"],"wildcard":["GET /lab/sample/files/a/b","D GET^MIO(\"/lab/sample/*rest\",\"SAMPLE^MIOWEBL\")"],"miss":["GET /lab/no-fixture","; No matching fixture"]},"http":{"ok":["GET /lab/run?demo=http&case=ok","D JSON^MIO(.DEV,.CONF,.CTX,.OBJ,200)"],"missing":["GET /lab/run?demo=http&case=missing","D JSON^MIO(.DEV,.CONF,.CTX,.OBJ,404)"],"invalid":["GET /lab/run?demo=http&case=invalid","D JSON^MIO(.DEV,.CONF,.CTX,.OBJ,400)"]},"tree":{"both":["A(\"Alex\") = active; children age, city","W $DATA(A(\"Alex\"))"],"children":["A(\"Sam\",\"age\") = 41","W $DATA(A(\"Sam\"))"],"value":["A(\"Alex\",\"age\") = 30","W $DATA(A(\"Alex\",\"age\"))"],"missing":["A(\"Unknown\") is undefined","W $DATA(A(\"Unknown\"))"],"order":["A(\"Alex\",\"age\"), A(\"Alex\",\"city\")","S K=\"\" F  S K=$O(A(\"Alex\",K)) Q:K=\"\"  W K,!"]},"json":{"scalar":["OBJ(\"name\") = Alex","S OBJ(\"name\")=\"Alex\",OBJ(\"role\")=\"developer\""],"nested":["OBJ(\"user\",\"name\") = Alex","S OBJ(\"user\",\"name\")=\"Alex\",OBJ(\"user\",\"role\")=\"developer\""],"list":["OBJ(\"items\",1), OBJ(\"items\",2)","S OBJ(\"items\",1)=\"Alpha\",OBJ(\"items\",2)=\"Beta\""]}};
var cleanup=new Set();
document.addEventListener('mio:before-swap',function(){cleanup.forEach(function(fn){fn();});cleanup.clear();},{once:true});
function put(el,value){el.textContent=value;}
document.querySelectorAll('[data-demo]').forEach(function(panel){
 var demo=panel.dataset.demo,select=panel.querySelector('select'),run=panel.querySelector('.lab-run'),status=panel.querySelector('.lab-status'),output=panel.querySelector('.lab-output');
 function update(){var f=fixtures[demo][select.value];if(!f)return;put(panel.querySelector('.lab-input code'),f[0]);put(panel.querySelector('.lab-code code'),f[1]);put(status,'Ready');put(output,'Run to inspect the native result.');}
 select.addEventListener('change',update);
 run.addEventListener('click',async function(){
  var value=select.value;if(!Object.prototype.hasOwnProperty.call(fixtures[demo],value))return;
  run.disabled=true;select.disabled=true;put(status,'Running on MIOWS…');
  var controller=new AbortController(),timer=setTimeout(function(){controller.abort();},8000);
  var cancel=function(){clearTimeout(timer);controller.abort();};cleanup.add(cancel);
  try{
   var res=await fetch('/lab/run?demo='+encodeURIComponent(demo)+'&case='+encodeURIComponent(value),{cache:'no-store',signal:controller.signal});
   var body=await res.text();
   if(demo==='http'){var lines=['HTTP '+res.status+' '+res.statusText];['content-type','content-length','cache-control','etag'].forEach(function(h){var v=res.headers.get(h);if(v!==null)lines.push(h+': '+v);});body=lines.join('\n')+'\n\n'+body;}
   put(output,body.slice(0,16384));put(status,'HTTP '+res.status+(res.ok?' · Native response':' · Error response'));
  }catch(e){put(status,'Request failed or timed out');put(output,'Check the server connection and try again.');}
  finally{clearTimeout(timer);cleanup.delete(cancel);run.disabled=false;select.disabled=false;}
 });
});
var wsButton=document.getElementById('lab-ws-run'),wsStatus=document.getElementById('lab-ws-status'),wsOut=document.getElementById('lab-ws-output');
if(wsButton)wsButton.addEventListener('click',async function(){
 wsButton.disabled=true;put(wsStatus,'Checking availability…');put(wsOut,'');
 var sock,timer,finished=false,lines=[];
 function log(s){lines.push(s);put(wsOut,lines.join('\n'));}
 function finish(s){if(finished)return;finished=true;cleanup.delete(cancel);clearTimeout(timer);put(wsStatus,s);wsButton.disabled=false;if(sock&&(sock.readyState===0||sock.readyState===1))sock.close();}
 var controller=new AbortController();var cancel=function(){controller.abort();finish('Navigation canceled');};cleanup.add(cancel);timer=setTimeout(function(){controller.abort();finish('Connection timed out');},8000);
 try{
  var r=await fetch('/lab/run?demo=ws&case=status',{cache:'no-store',signal:controller.signal});
  if(!r.ok)throw Error('Availability failed');
  if((await r.text()).trim()!=='enabled'){finish('Disabled by the server operator');return;}
  if(finished)return;
  sock=new WebSocket((location.protocol==='https:'?'wss://':'ws://')+location.host+'/lab/socket');
  sock.onopen=function(){if(finished)return;log('Connected');sock.send('ping');log('→ ping');};
  sock.onmessage=function(e){if(finished)return;log('← '+String(e.data).slice(0,1024));};
  sock.onerror=function(){finish('WebSocket failed; verify proxy and configured origin');};
  sock.onclose=function(e){if(finished)return;log('Closed: '+e.code);finish(e.code===1000&&lines.indexOf('← pong from MIOWS')>=0?'Round trip complete':'Connection closed');};
 }catch(e){finish('WebSocket unavailable');}
});
var flow=Array.from(document.querySelectorAll('#lab-flow li')),step=document.getElementById('lab-step'),i=0;
var explanations=['The client sends an HTTP request.','The listener accepts a connection.','MIOHTTP parses and validates the request.','The server resolves a route and applies middleware and policies.','A registered M routine handles application logic.','A response helper returns text, JSON or rendered HTML.'];
function show(){flow.forEach(function(el,j){el.classList.toggle('active',j===i);if(j===i)el.setAttribute('aria-current','step');else el.removeAttribute('aria-current');});put(step,(i+1)+' / '+flow.length+' — '+explanations[i]);document.getElementById('lab-prev').disabled=i===0;document.getElementById('lab-next').disabled=i===flow.length-1;}
if(flow.length){document.getElementById('lab-prev').addEventListener('click',function(){if(i>0)i--;show();});document.getElementById('lab-next').addEventListener('click',function(){if(i<flow.length-1)i++;show();});show();}
}));
