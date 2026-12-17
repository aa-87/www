'use strict';
// This test intentionally writes fictional data. Never run on a production DB.
const fs=require('node:fs'),os=require('node:os'),path=require('node:path'),{spawnSync}=require('node:child_process'),assert=require('node:assert/strict');
const lessons=require('../content/learn-curriculum.json').lessons;
if(process.env.MIO_LEARNING_DATABASE!=='YES'||!process.env.ydb_gbldir||!process.env.ydb_dist)throw Error('Configure a disposable database and set MIO_LEARNING_DATABASE=YES.');
const dir=fs.mkdtempSync(path.join(os.tmpdir(),'mio-learn-'));
const exe=path.join(process.env.ydb_dist,'yottadb'),env={...process.env,ydb_routines:dir,gtmroutines:dir};
const project=fs.readFileSync(path.join(__dirname,'../public/learn/SSTJOURNAL.m.txt'),'utf8');
let passed=0;
function run(lines,expected,input=''){
 const name='MIOVERIFY';
 const source=[name,...lines,' QUIT'].join('\n')+'\n';
 for(const f of fs.readdirSync(dir))fs.unlinkSync(path.join(dir,f));
 fs.writeFileSync(path.join(dir,name+'.m'),source);
 fs.writeFileSync(path.join(dir,'SSTJOURNAL.m'),project+'\n');
 const r=spawnSync(exe,['-run','^'+name],{cwd:dir,env,input,encoding:'utf8',timeout:10000,maxBuffer:1024*1024});
 if(r.error||r.status!==0||/%(?:YDB|GTM)-[EF]-/.test(r.stderr||''))throw Error('YottaDB execution failed: '+(r.error||r.stderr||r.stdout)+'\n'+source);
 assert.equal(r.stdout.replace(/\r\n/g,'\n').trimEnd(),expected.trimEnd(),source);passed++;
}
try{
 // READ prompt echo is device-dependent; provide explicit input.
 for(const l of lessons){
  const id=Number(l.id);
  if([6,18,19,20].includes(id))continue;
  const code=l.code;
  const routine=code.length>1&&code[1].startsWith(' ');
  run(routine?code.slice(1):code.map(s=>' '+s),l.frames.at(-1).output);
 }
 run([' READ name',' WRITE name,!'],'Alex','Alex\n');
 run(lessons[17].code.map(s=>' '+s),lessons[17].frames.at(-1).output);
 run(lessons[18].code.map(s=>' '+s),lessons[18].frames.at(-1).output);
 run(lessons[19].code.slice(1),lessons[19].frames.at(-1).output);
 run([' WRITE $$save^SSTJOURNAL("J901","A","B",0),!'],'Saved');
 run([' WRITE $$save^SSTJOURNAL("J901","X","Y",0),!',' WRITE $$read^SSTJOURNAL("J901"),!'],'Already exists\nA|B');
 run([' WRITE $$save^SSTJOURNAL("J901","","B",1),!',' WRITE $$read^SSTJOURNAL("J901"),!'],'Invalid title\nA|B');
 run([' WRITE $$save^SSTJOURNAL("J901","C","D",1),!'],'Saved');
 run([' WRITE $$read^SSTJOURNAL("J901"),!',' WRITE $$remove^SSTJOURNAL("J901"),!',' WRITE $$read^SSTJOURNAL("J901"),!'],'C|D\nDeleted\nMissing');
 console.log('PASS: '+passed+' native beginner lesson and journal checks');
}finally{fs.rmSync(dir,{recursive:true,force:true});}
