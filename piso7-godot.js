// El piso 7 del Cap. 3 hecho en Godot (carpeta godot/, fuentes en src/godot-piso7/), adentro del juego.
// Va en un marco encima de la página: así no se pierde la pantalla completa ni el sonido, y el resto del juego queda esperando abajo.
// Lo que Josefa tiene y lo que ya pasó va y vuelve en un JSON (los campos de src/godot-piso7/scripts/partida.gd).
// El piso 7 de antes sigue entero: con ?piso7=js en la dirección, y solo, si Godot no anda en ese celu.
'use strict';
const PISO7 = {
  url: 'godot/index.html', trabado: 45, // segundos sin que avance la carga: se sigue con el piso de antes
  estado: 'no', activo: false, marco: null, avance: 0, avanzo: 0, entrada: null, ultimo: null, cartel: null, listoFn: null,
  quiere: !/[?&](piso7=js|2d)\b/.test(location.search) && (() => { try { const g = document.createElement('canvas').getContext('webgl2'); const si = !!g && typeof WebAssembly === 'object'; g && g.getExtension('WEBGL_lose_context')?.loseContext(); return si; } catch (e) { return false; } })(),
};
const P7ETAPA = { nada: 'nada', golpeado: 'toco', adentro: 'adentro', bano: 'encerrado', vivo: 'vivo', muerto: 'muerto' };

/** Baja los archivos de antemano, sin apuro, para que al llegar al Cap. 3 ya estén en el celu. */
function piso7Baja() {
  if (!PISO7.quiere || PISO7.bajando || navigator.connection?.saveData) return; PISO7.bajando = true;
  for (const f of ['index.js', 'index.wasm', 'datos.wasm']) fetch('godot/' + f, { priority: 'low' }).then(r => r.arrayBuffer()).catch(() => { });
}
/** Arranca Godot en el marco, escondido. */
function piso7Carga() {
  if (!PISO7.quiere || PISO7.estado !== 'no') return; PISO7.estado = 'carga'; PISO7.avanzo = performance.now();
  const f = PISO7.marco = document.createElement('iframe'); f.id = 'piso7'; f.allow = 'autoplay; fullscreen'; f.title = 'Piso 7'; f.src = PISO7.url;
  f.addEventListener('load', () => { try { f.contentDocument.getElementById('canvas').addEventListener('webglcontextlost', piso7Falla); } catch (e) { piso7Falla(); } });
  document.body.appendChild(f); PISO7.reloj = setInterval(piso7Mira, 250);
}
function piso7Mira() { // cuánto va cargando, y si se trabó
  let d; try { d = PISO7.marco.contentDocument; } catch (e) { return piso7Falla(); }
  const b = d && d.getElementById('status-progress'), n = d && d.getElementById('status-notice');
  if (n && n.style.display === 'block') return piso7Falla();
  const a = b && b.max > 0 ? b.value / b.max : 0; if (a > PISO7.avance) { PISO7.avance = a; PISO7.avanzo = performance.now(); }
  if (document.hidden) PISO7.avanzo = performance.now();
  if (performance.now() - PISO7.avanzo > PISO7.trabado * 1000) return piso7Falla();
  if (PISO7.cartel) PISO7.cartel.textContent = piso7Cartel();
}
const piso7Cartel = () => PISO7.avance >= 1 ? 'PREPARANDO EL PISO 7' : `CARGANDO ${Math.round(PISO7.avance * 100)} %`;
const piso7Cargando = () => PISO7.estado === 'carga';
function piso7Falla() {
  if (PISO7.estado === 'falla') return; const jugaba = PISO7.activo && !PISO7.cartel, e = PISO7.entrada;
  PISO7.estado = 'falla'; PISO7.quiere = false; clearInterval(PISO7.reloj); piso7Tapa(false); PISO7.marco?.remove(); PISO7.marco = null;
  if (!PISO7.activo) return; piso7Suelta();
  if (jugaba && PISO7.ultimo) { piso7Pone(PISO7.ultimo); return piso7Sigue(); } // el navegador cortó los gráficos en medio del juego
  if (e) e.si_no();
}
/** Con lo último que se supo, el piso 7 de antes sigue desde el lugar más parecido. */
function piso7Sigue() {
  UI.dlg = null; UI.menu = null; UI.fade = 1;
  if (!C3.apagado || !INV.linterna) return Object.assign(UI, { mode: 'room', room: 'piezaJosefa', sel: 0, bake: null });
  Object.assign(UI, { mode: null, room: null }); C3.zona = 'piso'; c3Pone(C3.door7B ? 502 : 52, 1);
}
function piso7Tapa(si) { // el cartel de carga
  if (!si) { PISO7.cartel?.parentNode.remove(); PISO7.cartel = null; return; }
  const t = document.createElement('div'); t.id = 'p7carga'; t.innerHTML = '<div></div>'; document.body.appendChild(t); PISO7.cartel = t.firstChild; PISO7.cartel.textContent = piso7Cartel();
}
/** Se puede pasar por Godot: Espe solo sabe andar en los pisos de siempre. */
const piso7Va = () => PISO7.quiere && !LU.on;
/** Entra al piso 7. como: 'inicio' (la pieza de Josefa) o 'escalera'. si_no: cómo sigue el juego si Godot no arranca. */
function piso7Entra(como, si_no) {
  if (!piso7Va()) return si_no();
  piso7Carga(); PISO7.entrada = { como, si_no }; PISO7.activo = true; PISO7.ultimo = null; UI.mode = 'piso7';
  JOY.on = false; ACT.held = false; for (const k in keys) keys[k] = false; if (AC) AC.suspend();
  if (PISO7.estado === 'lista') piso7Abre(); else piso7Tapa(true);
}
function piso7Abre() {
  piso7Tapa(false); document.body.classList.add('piso7'); const w = PISO7.marco.contentWindow;
  w.piso7Entra(JSON.stringify({ ...piso7Lleva(), entra: PISO7.entrada.como, musica: MUS.on })); PISO7.marco.focus(); w.document.getElementById('canvas').focus();
}
function piso7Suelta() { PISO7.activo = false; document.body.classList.remove('piso7'); window.focus(); if (AC && !document.hidden) AC.resume(); }

// ---------- lo que llama Godot ----------
window.piso7Listo = () => { PISO7.estado = 'lista'; clearInterval(PISO7.reloj); if (PISO7.activo) piso7Abre(); };
window.piso7Guarda = s => { PISO7.ultimo = JSON.parse(s); };
window.piso7Sale = s => { piso7Pone(JSON.parse(s)); piso7Suelta(); UI.mode = null; UI.room = null; C3.zona = 'piso'; c3Pone(890, 1); escalera('baja', c3LlegaPiso6); };

// ---------- lo que va y lo que vuelve ----------
function piso7Lleva() {
  const H = C3.hecho, T = {}; for (const k of ['vgPistola', 'vgCargador', 'vgPilas']) T[k] = !!UI.taken[k]; if (INV.pistola) T.vgPistola = true;
  return { vidas: VIDAS, vida: P.hp, balas: P.ammo, armada: !!(P.gun && !P.rev), bateria: C3.bat, pilas: INV.pilas, botiquines: INV.botiquin, linterna: INV.linterna, pistola: INV.pistola, barreta: INV.barreta, llaves: !!INV.llaves,
    apagado: C3.apagado, puerta_b: C3.door7B, puerta_a: C3.door7A, banio: !!C3.bano || ['vivo', 'muerto'].includes(C3.guard), piso6: C3.piso6, etapa: P7ETAPA[C3.guard] || 'nada',
    hecho: { botiquin: !!H.botiquin, agua: !!H.agua, pilas: !!H.pilas }, tomado: T, visto: { deptoVigilador: !!UI.seen.deptoVigilador, tutorial: !!TUTO.seen.pistola, cadaver: MUT.zona === '7A' && MUT.modo === 'cadaver' ? MUT.x : C3.cadaver7 || 1400 } };
}
function piso7Pone(d) {
  VIDAS = d.vidas; Object.assign(P, { hp: Math.max(1, d.vida), ammo: d.balas, gun: d.armada, rev: false, dead: false, st: 'quieto', aiming: false, prone: false, combo: -1, y: 0, vy: 0 });
  Object.assign(INV, { pilas: d.pilas, botiquin: d.botiquines, linterna: d.linterna, pistola: d.pistola, barreta: d.barreta, llaves: d.llaves });
  const guard = Object.keys(P7ETAPA).find(k => P7ETAPA[k] === d.etapa), antes = C3.guard;
  if (d.apagado && !C3.apagado) C3.apT = time - 20;
  Object.assign(C3, { bat: d.bateria, apagado: d.apagado, door7B: d.puerta_b, door7A: d.puerta_a, bano: d.banio, guard, visto: guard === 'vivo' || guard === 'muerto', pelea: guard === 'vivo', cadaver7: d.visto.cadaver });
  Object.assign(C3.hecho, { botiquin: d.hecho.botiquin, agua: d.hecho.agua, pilas: d.hecho.pilas, llaves: d.llaves });
  Object.assign(UI.taken, d.tomado); if (d.visto.deptoVigilador) UI.seen.deptoVigilador = true; if (d.visto.tutorial) TUTO.seen.pistola = true;
  if (guard === 'vivo') { Object.assign(MUT, { zona: '7A', w0: 1000, w1: 1560, on: true, modo: 'piso', y: FEET, hp: CFG.cap3.mutado.hp, hit: 0, pego: false, voz: 0 }); mutReset(); }
  else if (guard === 'muerto' && antes !== 'muerto') Object.assign(MUT, { zona: '7A', w0: 1000, w1: 1560, on: true, modo: 'cadaver', x: d.visto.cadaver, y: FEET, t: 9, face: -1, hp: 0 });
}
