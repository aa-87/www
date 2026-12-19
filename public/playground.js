(function(init){if(window.MIOPage)window.MIOPage.register("/public/playground.js?v=2",init);else init();}(function(){
'use strict';
var root=document.getElementById('main');if(!root||!root.querySelector('[data-play="template"]')||root.dataset.playReady)return;
root.dataset.playReady='1';
var $=function(id){return root.querySelector('#'+id);};
var presets={
 welcome:['<h1>{{title}}</h1>\n{{#user}}<p>Hi {{name}}.</p>{{/user}}\n<ul>\n{{#items}}<li>{{.}}</li>{{/items}}\n{{^items}}<li>(empty)</li>{{/items}}\n</ul>',{title:'Hello, MIOWS!',user:{name:'M Developer'},items:['one','two','three']}],
 invoice:['<h2>Invoice #{{invoice.number}}</h2>\n<p>Bill to: {{customer.name}}</p>\n{{#lines}}{{name}} x {{qty}} = ${{price}}\n{{/lines}}Total: ${{invoice.total}}',{invoice:{number:'1007',total:'128.75'},customer:{name:'Acme Co'},lines:[{name:'Widget',qty:2,price:'24.99'},{name:'Service',qty:1,price:'78.77'}]}],
 status:['<h2>Status</h2>\n{{#services}}{{name}}: {{#ok}}OK{{/ok}}{{^ok}}DOWN{{/ok}}\n{{/services}}',{services:[{name:'API',ok:true},{name:'Auth',ok:true},{name:'Billing',ok:false}]}],
 escape:['Escaped: {{value}}\nRaw: {{{value}}}\nMissing: {{missing}}',{value:'<b>Native M</b>'}],
 delimiters:['{{= <% %> =}}Hello, <%name%>!',{name:'Ada'}],
 release:['Release {{version}}\n{{#sections}}{{title}}\n{{#items}}- {{.}}\n{{/items}}{{/sections}}',{version:'1.0',sections:[{title:'Added',items:['Live console','JSON tools']},{title:'Fixed',items:['Navigation']}] }]
};
var requests=new Map(),disposed=false,socket=null,wsTimer=null,wsAbort=null,wsBusy=false;
function pretty(v){return JSON.stringify(v,null,2);}
function category(op){return op.split('-')[0];}
function state(cat,message){$('play-'+cat+'-status').textContent=message;}
function result(cat,message){$('play-'+cat+'-output').textContent=message;}
function ascii(s,max){return s.length<=max&&/^[\x09\x0a\x0d\x20-\x7e]*$/.test(s);}
function busy(cat,yes){root.querySelectorAll('[data-play-run]').forEach(function(b){if(category(b.dataset.playRun)===cat)b.disabled=yes;});root.querySelectorAll('[data-play-reset]').forEach(function(b){if(b.dataset.playReset===cat)b.disabled=yes;});if(cat==='template')$('play-preset').disabled=yes;if(cat==='jwt'){ $('play-jwt-expired').disabled=yes;$('play-jwt-tamper').disabled=yes;}}
function loadPreset(){var v=presets[$('play-preset').value];$('play-template').value=v[0];$('play-context').value=pretty(v[1]);result('template','Run to inspect rendered text.');state('template','Ready');}
function reset(cat){if(cat==='template'){loadPreset();return;}if(cat==='json'){$('play-json-input').value=$('play-json-input').defaultValue;result(cat,'Select a codec operation.');}else{$('play-jwt-payload').value=$('play-jwt-payload').defaultValue;$('play-jwt-token').value='';result(cat,'Sign or verify a demonstration token.');}state(cat,'Ready');}
async function run(op){
 var cat=category(op);if(requests.has(cat)||disposed)return;
 var input=op==='template'?$('play-template').value:cat==='json'?$('play-json-input').value:op==='jwt-sign'?$('play-jwt-payload').value:$('play-jwt-token').value;
 var max=op==='template'?2048:op==='jwt-sign'?1024:op==='jwt-verify'?2048:4096;
 var form=new URLSearchParams();form.set('input',input);
 if(!ascii(input,max)){state(cat,'Use ASCII test data within the stated size limit.');return;}
 if(op==='template'){var c=$('play-context').value;if(!ascii(c,4096)){state(cat,'Context must be ASCII and at most 4096 bytes.');return;}form.set('context',c);}
 if(cat==='jwt'&&op==='jwt-sign')$('play-jwt-token').value='';
 var abort=new AbortController();requests.set(cat,abort);busy(cat,true);state(cat,'Running native operation...');result(cat,'Waiting for server...');
 var timer=setTimeout(function(){abort.abort();},10000);
 try{
  var res=await fetch('/playground/run/'+op,{method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},body:form.toString(),cache:'no-store',credentials:'same-origin',signal:abort.signal});
  var msg=await res.text();if(disposed||requests.get(cat)!==abort)return;
  if(res.ok&&op==='jwt-sign'){$('play-jwt-token').value=msg;result(cat,'Token generated on the server. Select Verify token to check its signature and time claims.');}
  else result(cat,msg.slice(0,24576)||'(empty output)');
  state(cat,res.ok?'Completed · HTTP '+res.status:'Rejected · HTTP '+res.status);
 }catch(e){if(!disposed&&requests.get(cat)===abort){state(cat,'Request failed');result(cat,'No native response received. Check connectivity and retry.');}}
 finally{clearTimeout(timer);if(requests.get(cat)===abort){requests.delete(cat);if(!disposed)busy(cat,false);}}
}
async function copy(value,cat){try{await navigator.clipboard.writeText(value);if(!disposed)state(cat,'Copied');}catch(e){if(!disposed)state(cat,'Clipboard unavailable; select and copy the text.');}}
function wsState(message){state('ws',message);}
function wsLog(message){var el=$('play-ws-output');if(el.textContent==='No connection yet.')el.textContent='';el.textContent=(el.textContent+message+'\n').slice(-12000);el.scrollTop=el.scrollHeight;}
function wsControls(active,open){
 wsBusy=active;$('play-ws-server').disabled=active;$('play-ws-connect').disabled=active;$('play-ws-send').disabled=!open;$('play-ws-close').disabled=!active;
}
function clearWSTimer(){if(wsTimer)clearTimeout(wsTimer);wsTimer=null;}
function finishWS(){clearWSTimer();socket=null;if(!disposed)wsControls(false,false);}
function stopWS(){if(wsAbort){wsAbort.abort();wsAbort=null;}if(socket){var old=socket;socket=null;try{old.close(1000,'User disconnected');}catch(e){}}finishWS();}
var builtIn=new URL('/playground/socket',location.href);builtIn.protocol=location.protocol==='https:'?'wss:':'ws:';
$('play-ws-server').value=builtIn.href;
function validateWSURL(input){
 if(input.length>2048||!/^wss?:\/\//i.test(input))return null;
 try{var url=new URL(input);if(!/^wss?:$/.test(url.protocol)||url.username||url.password||url.href.includes('#')||(location.protocol==='https:'&&url.protocol!=='wss:'))return null;return url;}catch(e){return null;}
}
function disconnectWS(reason){
 if(!wsBusy||disposed)return;
 wsLog('> DISCONNECT');if(wsAbort||!socket){stopWS();wsState('Disconnected');return;}
 var conn=socket;clearWSTimer();wsControls(true,false);$('play-ws-close').disabled=true;wsState('Disconnecting...');
 try{conn.close(1000,reason||'User disconnected');}catch(e){stopWS();wsState('Disconnected');return;}
 wsTimer=setTimeout(function(){if(socket===conn){stopWS();wsState('Disconnected');}},3000);
}
async function wsConnect(){
 if(wsBusy||disposed)return;
 var url=validateWSURL($('play-ws-server').value.trim());if(!url){wsState('Enter a valid ws:// or wss:// URL (wss:// on HTTPS), without credentials or a fragment.');return;}
 // No backend relay or availability fetch for custom endpoints.
 wsControls(true,false);var gate=new AbortController();wsAbort=gate;
 var timer=setTimeout(function(){gate.abort();},5000);
 try{
  if(url.origin===builtIn.origin&&url.pathname===builtIn.pathname){
   wsState('Checking availability...');
   var res=await fetch('/playground/socket-status',{cache:'no-store',credentials:'same-origin',signal:gate.signal});var status=(await res.text()).trim();
   if(disposed||wsAbort!==gate)return;
   if(!res.ok||status!=='enabled'){wsState('Disabled by operator');wsLog('! Built-in WebSocket is unavailable. Configure the trusted origin on the server, or enter another trusted endpoint.');finishWS();return;}
  }
  if(disposed||wsAbort!==gate)return;
  var conn=new WebSocket(url.href);socket=conn;wsAbort=null;wsState('Connecting...');wsLog('> CONNECT '+url.origin+url.pathname);
  wsTimer=setTimeout(function(){if(socket===conn){wsLog('! Connection timed out');wsState('Timed out');stopWS();}},8000);
  conn.onopen=function(){if(disposed||socket!==conn)return;clearWSTimer();wsLog('< OPEN');wsState('Connected');wsControls(true,true);wsTimer=setTimeout(function(){if(socket===conn){wsLog('! 60-second session limit');disconnectWS('Session time limit');}},60000);};
  conn.onmessage=function(e){if(disposed||socket!==conn)return;wsLog('< '+(typeof e.data==='string'?e.data.slice(0,1024):'[Binary message]'));};
  conn.onerror=function(){if(!disposed&&socket===conn){wsLog('! Connection error');wsState('Connection failed');$('play-ws-send').disabled=true;}};
  conn.onclose=function(e){if(disposed||socket!==conn)return;wsLog('< CLOSE '+e.code+(e.reason?' '+e.reason:''));wsState(e.code===1000?'Closed normally':'Closed ('+e.code+')');finishWS();};
 }catch(e){if(!disposed&&wsAbort===gate){wsState('Connection unavailable');wsLog('! Unable to connect or check availability.');finishWS();}}
 finally{clearTimeout(timer);if(wsAbort===gate)wsAbort=null;}
}
function wsSend(){
 if(disposed||!socket||socket.readyState!==WebSocket.OPEN)return;
 var message=$('play-ws-message').value;if(!message||!ascii(message,256)){wsState('Enter 1–256 printable ASCII bytes.');return;}
 if(socket.bufferedAmount>4096){wsState('Send buffer is full; wait and retry.');return;}
 try{socket.send(message);wsLog('> '+message);wsState('Connected');}catch(e){wsState('Message could not be sent');}
}
root.querySelectorAll('[data-play-run]').forEach(function(b){b.addEventListener('click',function(){run(b.dataset.playRun);});});
root.querySelectorAll('[data-play-reset]').forEach(function(b){b.addEventListener('click',function(){reset(b.dataset.playReset);});});
root.querySelectorAll('[data-play-copy]').forEach(function(b){b.addEventListener('click',function(){var cat=b.dataset.playCopy;copy($('play-'+cat+'-output').textContent,cat);});});
$('play-preset').addEventListener('change',loadPreset);
$('play-jwt-copy').addEventListener('click',function(){copy($('play-jwt-token').value,'jwt');});
$('play-jwt-expired').addEventListener('click',function(){$('play-jwt-payload').value=pretty({sub:'demo',exp:1});state('jwt','Expired fixture loaded; sign and verify it.');});
$('play-jwt-tamper').addEventListener('click',function(){
 var parts=$('play-jwt-token').value.split('.');if(parts.length!==3){state('jwt','Sign a token first.');return;}
 var p=btoa(JSON.stringify({sub:'tampered',role:'changed'})).replace(/\+/g,'-').replace(/\//g,'_').replace(/=+$/,'');
 parts[1]=p;$('play-jwt-token').value=parts.join('.');state('jwt','Payload changed without signing again. Select Verify.');
});
$('play-ws-connect').addEventListener('click',wsConnect);
$('play-ws-send').addEventListener('click',wsSend);
$('play-ws-close').addEventListener('click',function(){disconnectWS();});
$('play-ws-clear').addEventListener('click',function(){$('play-ws-output').textContent='No connection yet.';});
function cancelRequests(){requests.forEach(function(a,cat){a.abort();busy(cat,false);state(cat,'Request cancelled');});requests.clear();var wasOpen=wsBusy;stopWS();if(wasOpen&&!disposed)wsState('Disconnected');}
function onHide(e){if(e.persisted)cancelRequests();else dispose();}
function dispose(){disposed=true;cancelRequests();document.removeEventListener('mio:before-swap',dispose);window.removeEventListener('pagehide',onHide);}
document.addEventListener('mio:before-swap',dispose,{once:true});
window.addEventListener('pagehide',onHide);
}));
