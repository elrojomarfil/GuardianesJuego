// Graba los sonidos del edificio tal como los toca index.html: las grabaciones de Cris (sonidos/*.mp3) y los sintetizados,
// con el volumen, la reverberación, el eco y el compresor del juego. En la web, Godot no aplica efectos a los sonidos: por eso van grabados.
//   desde la raíz del repo:  python3 -m http.server 8123   y   node src/godot-piso7/herramientas/grabar_sonidos.js   (con Playwright y ffmpeg)
//   con nombres al final, graba solo esos: … grabar_sonidos.js muerde respira
const {chromium}=require('playwright'),fs=require('fs'),path=require('path'),{execFileSync}=require('child_process');
const D=path.join(__dirname,'../sonidos'),T=fs.mkdtempSync('/tmp/graba-');
const pedazo=(n,dur,o)=>i=>`snd('${n}',{off:${i}*Math.max(0,SND['${n}'].duration-${dur+.1})/RN,dur:${dur},${o}})`;
// nombre: [segundos, cuántas variantes, código que lo toca]. Con más de una variante, Godot elige al azar y no repite la última.
const L={
 pistola:[6,1,"sfx('pistola')"],casquillo:[2,1,"snd('casquillo',{vol:.35})"],
 'puerta-abre':[4,1,"sfx('door')"],'puerta-cierra':[4,1,"sfx('doorClose')"],'puerta-cerrada':[4,1,"sfx('cerrada')"],papel:[4,1,"sfx('papel')"],
 ascensor:[12,1,'ascensorToca()'],hueco:[7,3,'ruidoAscensor(CFG.cap4.ascensor.vol[0])'],
 'mutado-ataca':[12,1,"snd('mutado-ataca',{vol:1})"],'mutado-muere':[8,1,"mutVoz('muere')"],
 'mutado-chilla':[5,6,pedazo('mutado-grune',1.2,'vol:1.1,rate:1.02,rev:.35')],'mutado-sisea':[5,4,pedazo('mutado-grune',.7,'vol:.8,rate:1.25,rev:.45')],
 'mutado-paso':[1,8,i=>`snd('pasos-corre',{off:${i}*CFG.sonidos.pasoCorre,dur:.16,vol:.35,rate:1.9})`],
 'paso-camina':[4,6,i=>`snd('pasos-camina',{off:${i}*CFG.sonidos.pasoCamina,dur:CFG.sonidos.pasoCamina*.95,vol:CFG.sonidos.volCamina,rev:.08})`],
 'paso-corre':[4,8,i=>`snd('pasos-corre',{off:${i}*CFG.sonidos.pasoCorre,dur:CFG.sonidos.pasoCorre*.95,vol:CFG.sonidos.volCorre,rev:.08})`],
 'pasos-escalera':[2,4,i=>`snd('pasos-casa',{off:[.1,.4,.25,.85][${i}]*(SND['pasos-casa'].duration-1.2),dur:.28,vol:CFG.cap3.escalera.volPasos,rev:.45})`],
 pisa:[1,3,"sfx('step')"],aire:[1,4,"sfx('whoosh')"],impacto:[1,4,"sfx('hit')"],golpe:[1.5,4,"sfx('thud')"],herida:[1,2,"sfx('hurt')"],
 amartilla:[3,2,"sfx('pump')"],vacia:[1,1,"sfx('empty')"],agarra:[1,1,"sfx('item')"],clic:[1,1,"sfx('click')"],elige:[1,1,"sfx('sel')"],toca:[2,1,"sfx('knock')"],
 portazo:[2,1,"sfx('slam')"],apagon:[4,1,"sfx('apagon')"],'golpe-musica':[3,1,"sfx('golpeMusica')"],revienta:[3,1,"sfx('boom')"],salpica:[3,1,"sfx('splash')"],
 muerde:[3,3,i=>`snd('zombi-muerde',{off:${i}*Math.max(0,SND['zombi-muerde'].duration-CFG.sonidos.zombi.mordida)/RN,dur:CFG.sonidos.zombi.mordida,vol:CFG.sonidos.zombi.volMuerde,rev:.1})`],
 respira:[6,1,"snd('josefa-respira',{vol:CFG.cap4.bajada.respira.vol})"],
 grune:[8,1,"snd('zombi-normal',{vol:CFG.sonidos.zombi.vol,rev:.2})"],muere:[4,1,"snd('zombi-moribundo',{vol:CFG.sonidos.zombi.volMuere,rev:.2,dur:1.4})"],deshace:[3,1,"sfx('die')"],
 nelida:[5,5,pedazo('zombi-nelida',2.2,'vol:.6,rev:.3')],'nelida-lejos':[13,1,"snd('zombi-nelida',{dur:9,vol:CFG.sonidos.zombi.vol*.8,rev:.5})"],
 gordo:[6,1,"snd('zombi-gordo',{vol:CFG.sonidos.zombi.vol,rate:CFG.sonidos.zombi.rateGordo,rev:.2})"],chapoteo:[2,4,"sfx('chapoteo')"],
 comiendo:[14,1,"snd('zombi-comiendo',{vol:1})"],marido:[14,1,"snd('marido-muere',{vol:1})"],
 'miedo-fx':[20,1,"snd('miedo-fx',{vol:CFG.cap4.bajada.ramirez.volFx})"],'mutado-pasos':[1.5,4,pedazo('mutado-pasos',.6,'vol:CFG.cap4.bajada.ramirez.volPasos')],
 rejilla:[2,1,"sfx('rejilla')"],'rejilla-tira':[2,1,"sfx('rejillaTira')"],
 revolver:[4,1,"snd('revolver')"],'revolver-equipa':[4,1,"snd('revolver-equipa')"],
 monstruo:[5,3,i=>`snd('mutado-grune',{off:${i}*Math.max(0,SND['mutado-grune'].duration-1.3)/RN,dur:1.2,vol:1.2,rate:.6,rev:.7,echo:.3})`],
 'grito-mujer':[4,2,i=>`snd('grito-mujer',{off:CFG.cap4.bajada.gritosMujer[${i}][0],dur:CFG.cap4.bajada.gritosMujer[${i}][1],vol:CFG.cap4.bajada.volGritos})`],
 'grito-hombre':[8,1,"snd('grito-hombre',{vol:CFG.cap4.bajada.volGritos})"],'llanto-bebe':[12,1,"snd('llanto-bebe',{vol:CFG.cap4.bajada.volGritos})"],
 'grito-lejos':[8,2,i=>i?"snd('grito-hombre',{vol:CFG.cap4.bajada.volGritos*.25*.7,lp:1400})":"snd('grito-mujer',{off:0,dur:2.2,vol:CFG.cap4.bajada.volGritos*.25*.7,lp:1400})"],
 solloza:[10,1,"snd('mujer-solloza',{off:CFG.cap4.bajada.solloza.desde,dur:CFG.cap4.bajada.solloza.dura,vol:CFG.cap4.bajada.solloza.vol})"],
 rubia:[14,1,"snd('mujer-edificio-grita',{off:RUBIA.grito.off,vol:CFG.cap4.bajada.volGritos*RUBIA.grito.vol})"],acido:[6,1,"snd('acido',{vol:CFG.cap4.bajada.ramirez.acido.vol})"],
 // los Caps. 1 y 2: el Tomero, la acequia y el Ente
 escopeta:[6,1,"sfx('shot')"],manivela:[3,2,"sfx('crank')"],compuerta:[4,1,"sfx('gate');sfx('flow')"],radio:[1,1,"sfx('radio')"],
 nafta:[4,1,"sfx('flow')"],'avioneta-tose':[2,1,"snd('avioneta-arranca',{dur:1.5,vol:2})"],'avioneta-arranca':[14,1,"snd('avioneta-arranca',{vol:2.2})"],'avioneta-vuela':[24,1,"snd('avioneta-vuela',{vol:.8})"],
 casa:[5,1,"sfx('casa')"],
 'ente-grita':[12,1,"sfx('scream')"],'ente-grita-lejos':[12,1,"sfx('screamFar')"],'ente-muere':[10,1,"sfx('enteMuere')"],'ente-pasos':[5,2,"sfx('entePasos')"],'ente-ruge':[2.5,1,"sfx('roar')"],
 'ente-escupe':[1.5,2,"sfx('spit')"],quema:[2,1,"sfx('sizzle')"],'ente-carga':[2,1,"sfx('beam')"],'ente-rayo':[1.5,1,"sfx('beamfire')"],
 fondo:[29,1,'fondo()'],_musica:[20,1,"musicaPrueba()"],
};
(async()=>{
 const solo=process.argv.slice(2);
 if(!solo.length)for(const f of fs.readdirSync(D))if(/\.ogg$/.test(f))fs.unlinkSync(path.join(D,f));
 const todos=Object.entries(L).filter(([n])=>!solo.length||solo.includes(n));await Promise.all([0,1,2].map(k=>graba(todos.filter((_,i)=>i%3===k),k)));fs.rmSync(T,{recursive:true});
})().catch(e=>{console.log(e);process.exit(1)});
async function graba(lista,k){
 const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']}),p=await b.newPage();
 await p.goto('http://localhost:8123/index.html');await p.waitForFunction('typeof startAudio==="function"');await p.mouse.click(400,300);
 await p.waitForFunction('typeof SND==="object"&&Object.keys(SND).length>=37&&MUS.buf.miedo&&MUS.buf.ramirez',null,{timeout:60000});
 await p.evaluate(()=>{window.requestAnimationFrame=()=>0;window.SIN=AC;AC.suspend();
  // la misma cadena de startAudio(), sin conexión: master, compresor, reverberación y eco. El fondo (viento y acequia) solo se graba en «fondo»
  window.graba=async(cod,seg)=>{const Offline=OfflineAudioContext,O=new Offline(2,(seg+1)*44100,44100),ctx=window.AudioContext,wk=window.webkitAudioContext,st=window.setTimeout,lm=loadMusic,ls=loadSounds;
   const conFondo=cod==='fondo()';loadMusic=()=>{};loadSounds=()=>{};window.AudioContext=function(){return O};AC=null;startAudio();window.AudioContext=ctx;loadMusic=lm;loadSounds=ls;
   if(!conFondo){master.disconnect();master=O.createGain();master.gain.value=.55;const c=O.createDynamicsCompressor();c.threshold.value=-10;c.knee.value=8;c.ratio.value=6;c.attack.value=.002;c.release.value=.25;master.connect(c);c.connect(O.destination);makeFxBuses()}
   window.setTimeout=(f,ms)=>{O.suspend(1+ms/1000).then(()=>{f();O.resume()});return 0};
   window.fondo=()=>{};window.musicaPrueba=()=>{const s=O.createBufferSource(),g=O.createGain();s.buffer=MUS.buf.miedo;g.gain.value=MUS.vol;s.connect(g);g.connect(master);s.start(0,30)};
   O.suspend(1).then(()=>{(0,eval)(cod);O.resume()}); // al segundo: el compresor necesita un momento para acomodarse
   const r=await O.startRendering();window.setTimeout=st;
   const n=r.length-44100,o=new Float32Array(n*2),l=r.getChannelData(0).subarray(44100),d=r.getChannelData(1).subarray(44100);for(let i=0;i<n;i++){o[2*i]=l[i];o[2*i+1]=d[i]}
   let s='';const u=new Uint8Array(o.buffer);for(let i=0;i<u.length;i+=32768)s+=String.fromCharCode.apply(null,u.subarray(i,i+32768));return btoa(s)};
 });
 const cruda=await p.evaluate(()=>{const x=MUS.buf.miedo.getChannelData(0);let s=0;for(let i=0;i<20*MUS.buf.miedo.sampleRate;i++)s+=x[30*MUS.buf.miedo.sampleRate+i]**2;return Math.sqrt(s/20/MUS.buf.miedo.sampleRate)});
 for(const [n,[seg,cuantas,cod]] of lista)for(let i=0;i<cuantas;i++){
  const c=(typeof cod==='function'?cod(i):cod).replace(/RN/g,Math.max(1,cuantas-1));
  let a=new Float32Array(new Uint8Array(Buffer.from(await p.evaluate(([c,s])=>graba(c,s),[c,seg]),'base64')).buffer);
  if(n==='_musica'){let s=0;for(let k=0;k<a.length;k+=2)s+=a[k]**2;console.log('volumen de la música en ajustes.gd:',(Math.sqrt(s/(a.length/2))/cruda).toFixed(3));continue}
  if(n==='fondo'){const f=2*44100*2,d=2*44100*2,l=25*44100*2,o=a.slice(d,d+l);for(let k=0;k<f;k++){const q=(k>>1)/(f/2);o[k]=o[k]*Math.sqrt(q)+a[d+l+k]*Math.sqrt(1-q)}a=o} // 25 s: dos vueltas del viento, sin corte
  let pico=0;for(const v of a)pico=Math.max(pico,Math.abs(v));if(pico<1e-4)throw Error(n+' no suena');
  let fin=a.length;if(n!=='fondo'){while(fin>2&&Math.abs(a[fin-1])<pico*.0015)fin--;fin+=fin%2;const z=Math.min(fin,1764);for(let j=0;j<z;j++)a[fin-1-j]*=j/z} // sin la cola que ya no se oye
  const nombre=cuantas>1?`${n}-${i}`:n,w=path.join(T,k+'.f32');fs.writeFileSync(w,Buffer.from(a.buffer,0,fin*4));
  execFileSync('ffmpeg',['-v','error','-y','-f','f32le','-ar','44100','-ac','2','-i',w,'-c:a','libvorbis','-q:a','4',path.join(D,nombre+'.ogg')]);
  console.log(nombre.padEnd(18),'pico',pico.toFixed(2),(fin/88200).toFixed(2)+' s');
 }
 await b.close();
}
