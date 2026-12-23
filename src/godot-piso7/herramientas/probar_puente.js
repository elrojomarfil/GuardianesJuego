// Prueba la unión del piso 7 en Godot con js.html: empieza el Cap. 3, baja al 6, vuelve a subir y simula que Godot se cae.
//   python3 -m http.server 8123   y   node src/godot-piso7/herramientas/probar_puente.js carpeta   (con Playwright)
const {chromium}=require('playwright');(async()=>{
 const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--autoplay-policy=document-user-activation-required']});
 const c=await b.newContext({viewport:{width:900,height:405},hasTouch:true,isMobile:true});const p=await c.newPage();const err=[];
 p.on('pageerror',e=>err.push('ERR '+e.message));p.on('console',m=>{if(m.type()==='error')err.push(m.text().slice(0,200))});
 const D=process.argv[2]||'salida';require('fs').mkdirSync(D,{recursive:true});const t0=Date.now();const l=(...a)=>console.log(((Date.now()-t0)/1000).toFixed(1),...a);
 const q=process.argv[3]||'';
 await p.goto('http://localhost:8123/js.html'+q);await p.waitForFunction('typeof started!=="undefined"&&document.querySelector("#toca .ay").textContent!==""');await p.waitForTimeout(1500);
 await p.touchscreen.tap(450,200);await p.waitForTimeout(800);
 await p.evaluate(()=>begin(3));l('begin');
 await p.waitForTimeout(2500);await p.screenshot({path:D+'/1-titulo.png'});l('estado',await p.evaluate(()=>[PISO7.estado,PISO7.avance,UI.mode]));
 if(q.includes('piso7=js')){await p.waitForFunction('UI.dlg',null,{timeout:60000});await p.screenshot({path:D+'/js.png'});l('js',await p.evaluate(()=>[UI.room,UI.mode,document.querySelectorAll('iframe').length]));l(err);return b.close()}
 await p.waitForFunction('document.body.classList.contains("piso7")',null,{timeout:100000});l('adentro');
 await p.waitForFunction("PISO7.ultimo",null,{timeout:60000});await p.screenshot({path:D+'/2-pieza.png'});
 l('guarda',await p.evaluate(()=>[PISO7.ultimo,AC&&AC.state,PISO7.activo]));
 // como si ya hubiera pasado todo: aparece en la escalera
 await p.evaluate(()=>{piso7Pone({...PISO7.ultimo,apagado:true,linterna:true,pistola:true,armada:true,balas:21,llaves:true,puerta_b:true,puerta_a:true,banio:true,etapa:'muerto',piso6:true,vida:4,vidas:2,visto:{tutorial:true,deptoVigilador:true,cadaver:1300}});PISO7.entrada.como='escalera';piso7Abre()});
 await p.waitForTimeout(6000);await p.screenshot({path:D+'/3-escalera.png'});
 for(let i=0;i<12&&await p.evaluate(()=>PISO7.activo);i++){await p.keyboard.press('KeyZ');await p.waitForTimeout(700);await p.keyboard.press('ArrowUp');await p.waitForTimeout(1500)}
 l('salió',await p.evaluate(()=>[PISO7.activo,UI.mode,ESC.on,P.ammo,P.hp,VIDAS,C3.guard,MUT.modo,AC&&AC.state]));
 await p.waitForTimeout(2500);await p.screenshot({path:D+'/4-baja.png'});
 await p.evaluate(()=>{ESC.pt=999});await p.waitForTimeout(3000);await p.screenshot({path:D+'/5-piso6.png'});l('zona',await p.evaluate(()=>[C3.zona,UI.mode,UI.dlg&&UI.dlg.lines]));
 await p.evaluate(()=>{UI.dlg=null;UI.mode=null;P.ammo=5;INV.barreta=true;escalera('sube',c3LlegaPiso7,['7','6'])});await p.waitForTimeout(500);await p.evaluate(()=>{ESC.pt=999});
 await p.waitForTimeout(8000);await p.screenshot({path:D+'/6-vuelve.png'});l('vuelve',await p.evaluate(()=>[PISO7.activo,PISO7.ultimo.balas,PISO7.ultimo.barreta,PISO7.ultimo.etapa]));
 await p.touchscreen.tap(490,20);await p.waitForTimeout(1500);await p.screenshot({path:D+'/7-pausa.png'});
 // se cae Godot: sigue el de antes
 await p.evaluate(()=>piso7Falla());await p.waitForTimeout(2500);await p.screenshot({path:D+'/8-falla.png'});l('falla',await p.evaluate(()=>[PISO7.estado,UI.mode,C3.zona,P.ammo,AC.state]));
 l(err);await b.close()})().catch(e=>{console.log(e);process.exit(1)})
