// Toca cada sonido en la versión web ya exportada y mide lo que sale por el parlante: si suena y de qué lado.
//   python3 -m http.server 8123   y   node src/godot-piso7/herramientas/probar_sonidos.js   (con Playwright)
// Usa window.piso7Suena(nombre, lado, volumen), que existe solo con ?prueba en la dirección.
const {chromium}=require('playwright');(async()=>{
 const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--autoplay-policy=no-user-gesture-required']});
 const p=await b.newPage({viewport:{width:480,height:216}}),err=[];p.on('pageerror',e=>err.push(e.message));p.on('console',m=>{if(m.type()==='error')err.push(m.text().slice(0,300))});
 await p.addInitScript(()=>{const con=AudioNode.prototype.connect;AudioNode.prototype.connect=function(d,...r){ // un medidor antes del parlante
  if(d instanceof AudioDestinationNode){const c=d.context;if(!c._m){const s=c.createChannelSplitter(2),l=c.createAnalyser(),q=c.createAnalyser();l.fftSize=q.fftSize=32768;con.call(s,l,0);con.call(s,q,1);c._m=s;window.medidor=[l,q]}con.call(this,c._m)}return con.call(this,d,...r)};
  window.pico=()=>window.medidor.map(a=>{const x=new Float32Array(32768);a.getFloatTimeDomainData(x);let m=0;for(const v of x)m=Math.max(m,Math.abs(v));return m})});
 await p.goto('http://localhost:8123/godot/index.html?prueba');await p.waitForFunction('window.piso7Suena',null,{timeout:60000});await p.waitForTimeout(3000);
 const nombres=JSON.parse(await p.evaluate(()=>window.piso7Sonidos));
 // los más bajitos se piden cinco veces más fuerte, para que el viento de fondo no los tape en la medición
 const mide=(n,lado)=>p.evaluate(async([n,lado])=>{piso7Suena(n,lado,/^(clic|vacia|elige|pisa|aire|paso-camina|mutado-paso|agarra)$/.test(n)?5:1);let m=[0,0];for(let i=0;i<12&&Math.max(...m)<.09;i++){await new Promise(r=>setTimeout(r,150));m=pico()}await new Promise(r=>setTimeout(r,150));m=pico().map((v,i)=>Math.max(v,m[i]));piso7Suena('calla',0,1);await new Promise(r=>setTimeout(r,850));return m},[n,lado]);
 console.log('de fondo',(await mide('nada',0)).map(v=>v.toFixed(3)));let mal=0;
 for(const n of nombres){const m=await mide(n,0);const ok=Math.max(...m)>.09||n==='fondo'&&m[0]>.02;mal+=!ok;console.log(ok?'  bien ':'  FALLA',n.padEnd(16),m.map(v=>v.toFixed(3)).join(' '))}
 for(const l of [-1,1]){const m=await mide('pistola',l),ok=l<0?m[0]>m[1]*3:m[1]>m[0]*3;mal+=!ok;console.log(ok?'  bien ':'  FALLA','pistola lado',l,m.map(v=>v.toFixed(3)).join(' '))}
 console.log(mal?mal+' fallas':'todo bien',err);await b.close();process.exit(mal)})().catch(e=>{console.log(e);process.exit(1)});
