class_name IsoMHistoria
extends Node
## Lo que pasa en cada parte. Cada una tiene su comienzo (_a_...) y lo que hace cuadro a cuadro (_va_...); el orden está en IsoMAjustes.ORDEN.
## j.guarda recuerda lo que ya se rompió: si lo matan, vuelve al comienzo de la parte con eso hecho.

var j: Node
var P := "" ## la parte
var va := 0 ## el paso
var t := 0.0
var amigos: Array = []
var blancos: Array[IsoMBlanco] = []
var tubos: Array[IsoMTubo] = []
var mira_a: Variant = null
var guia: Variant = null
var ojo: Variant = null
var blanco := 0.0
var tinte := Color(1, 1, 1, 0)
var _quieta := false
var _negro := 0.0
var _agua := {}
var _golpes := 0
var _tarda := 0.0
var _aviso := 0.0
var _lat := 0.0
var _arcos: Array = []
var _bultos: Array = []
var _frente := 0.0
var _ecos: IsoMEcos
var _corte := 1.0 ## a dónde va el corte de las luces
var _chocando := false
var _reloj := 0.0
var _musica := ""

func arma(juego: Node) -> void:
	j = juego; var m: ShaderMaterial = j.mundo.material("vidrio"); for q in j.mundo.datos.tubos: var u := IsoMTubo.new(); j.vp.add_child(u); u.arma(j, Vector2(q[0], q[1]), q[2], m); tubos.append(u)
	var a: ShaderMaterial = j.mundo.material("agua"); for c in ["tubos", "membrana", "inundado", "nidos"]: var r: Rect2 = j.mundo.cajas[c]; var n := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = r.size; n.mesh = p; n.material_override = a; n.layers = 3; n.position = Vector3(r.get_center().x, 0.05, r.get_center().y); n.visible = false; j.vp.add_child(n); _agua[c] = {"n": n, "sube": 0.0, "alto": 0.05}
	for x in j.mundo.lug.arcos:
		var l := []; for i in 9: var n := MeshInstance3D.new(); n.mesh = BoxMesh.new(); n.material_override = j.balas._rayas[0].n.material_override; n.layers = 3; n.visible = false; j.vp.add_child(n); l.append(n)
		_arcos.append({"x": float(x), "l": l, "f": 0.0, "va": false, "viva": true})
func _p(k: String, i := -1) -> Vector2: var q: Array = j.mundo.lug[k] if i < 0 else j.mundo.lug[k][i]; return Vector2(q[0], q[1])
func _v(p: Vector2, y := 1.2) -> Vector3: return Vector3(p.x, y, p.y)
func _rotos() -> Array: return j.guarda.get("rotos", [])

# ---------- lo que preguntan los demás ----------
func maneja() -> bool: return false
## Adónde conviene ir agachado: el pasillo de los drones, la sala de los tubos y el pasillo inundado. En lo demás se pelea.
func hay_sigilo() -> bool: return j.titulo <= 0.0 and (P == "escudos" and j.mundo.ahi in ["brecha", "costillas"] or P == "tubo" and va >= 4 or P == "nidos" and j.mundo.ahi == "inundado")
func quieta() -> bool: return _quieta or j.titulo > 0.0
func segura() -> bool: return false
func vuelo() -> Variant: return null
func a_cuidar() -> Iso5Companero: return null
func sin_fal() -> bool: return false
func camina() -> bool: return not (P == "tubo" and va < 4) and not (P == "energia" and va == 9)
func corre() -> bool: return j.tomero != j.des
func freno() -> float: return (0.88 if j.tomero == j.des else 1.0) * (1.0 - 0.28 * _hondo(j.tomero.pos)) * (0.55 if P == "salida" and va >= 4 else 1.0)
func _hondo(p: Vector2) -> float: var c: String = j.mundo.ahi; return _agua[c].sube if _agua.has(c) and c in ["inundado", "nidos"] else 0.0
func zoom() -> int: return 0 if P == "otro" and va in [1, 3] else 2 if P == "tubo" and va < 4 else -1
func oscuro() -> float: return _negro
func miedo() -> float: return 0.75 if P in ["otro", "tubo"] else 0.4 if P == "nidos" else 0.0
func tiembla() -> float: return 1.3 if P == "salida" and va < 4 else 0.0
func noche() -> float: return {"escudos": 0.26, "tubo": 0.19, "nidos": 0.32, "energia": 0.24, "otro": 0.27, "nucleo": 0.24, "salida": 0.22 if va < 4 else 0.25}[P]
func linterna() -> float: return (IsoMAjustes.TAPA_LINTERNA if hay_sigilo() and j.tomero.agachado else 1.0) * _linterna()
func _linterna() -> float: return (0.0 if P == "escudos" and va < 3 or P == "salida" and va >= 4 else 0.9) if j.tomero == j.tom else 0.30 if j.tomero == j.jos and not (P == "salida" and va >= 4) else 0.0
func sombras() -> Array:
	var l := []; for q in j.poseidos + amigos: if q.visible and q.pos.distance_to(j.tomero.pos) < 9.0 and not q is IsoMBlanco: l.append(Vector4(q.pos.x, q.pos.y, 0.3 if q is IsoMDron else 0.21, 1.7))
	return l
func boton_solo() -> String: return "GOLPEAR" if P == "tubo" and va == 1 else ""
func cuenta() -> Array:
	if P == "otro": return [_ecos.prendidos, _ecos._pisan().size(), Color(0.3, 0.28, 0.3), Color("7ad0ff")] if _ecos and _ecos.anda else []
	var l := blancos.filter(func(b): return b.tipo != "ojo"); if l.is_empty() or P == "tubo" and va < 7: return []
	return [l.filter(func(b): return not b.vivo()).size(), l.size(), Color("58d8f0") if l[0].tipo == "corazon" else Color("ffb04c")]
var _sin_nada := 0.0
func perdio() -> void: pass
func _suelta_ecos() -> void: if _ecos: _ecos.queue_free(); _ecos = null
func saltea() -> bool: return false
## Las luces que se mueven: lo que se puede romper, los drones y las descargas.
func luces() -> Array:
	if P == "otro": return _ecos.luces() if _ecos else []
	var l := []; var T: Vector2 = j.tomero.pos; var todo := Rect2(Vector2.ZERO, IsoMMundo.TAM)
	for a in _arcos: if P == "energia" and a.va and absf(a.x - T.x) < 9.0: l.append([Vector3(a.x, 1.3, 24.7), 6.0, Color(0.7, 1.2, 2.0), todo])
	var b := blancos.filter(func(q): return q.vivo() and q.pos.distance_to(T) < 13.0); b.sort_custom(func(x, y): return x.pos.distance_to(T) < y.pos.distance_to(T)); for q in b.slice(0, 3): l.append_array([q.luz()])
	for z in j.poseidos: if z is IsoMDron and z.vivo() and l.size() < 5 and z.pos.distance_to(T) < 12.0: var r: bool = z.estado == "ronda"; var k: Color = Color(1.5, 0.95, 0.42).lerp(Color(2.0, 0.3, 0.15), z.visto) if r else Color(1.0, 0.25, 0.12) if z.estado in ["avisa", "baja", "agarra"] else Color(0.9, 0.55, 0.22); l.append([_v(z.pos + z.mira * (2.6 if r else 0.8), 0.7 if r else 1.4), 3.6 if r else 3.0, k, todo])
	if j.tomero == j.jos: l.append([_v(T + j.jos.mira * 0.6, 1.3), 3.4, Color(0.26, 0.8, 1.0) * (0.7 + 0.8 * j.jos.calor), todo])
	return l
func toca(b: String) -> bool:
	if P == "tubo" and va == 1: if b in ["golpe", "tira", "accion", "salta"]: _golpea_vidrio()
	return P == "tubo" and va < 4
func cerrado(b: IsoMBlanco) -> void: if _aviso <= 0.0: _aviso = 14.0; j.hud.ayuda("Cerrado no le entra. Esperá a que se abra." if b.tipo in ["nido", "ojo"] else "", 4.0)
func _ayuda(compu: String, dedos: String, cuanto := 7.0) -> void: j.hud.ayuda(dedos if j.controles.dedos else compu, cuanto)
func murio(z: Iso5Poseido) -> void:
	if not z is IsoMBlanco: return
	var l := _rotos(); if z.tipo != "ojo": l.append(z.cual); j.guarda["rotos"] = l
	match z.tipo:
		"ancla": _rompio_ancla(z)
		"corazon": _rompio_corazon(z)
		"nido": _rompio_nido(z)
		"conducto": _rompio_conducto(z)
		"ojo": _rompio_ojo()

# ---------- lo común ----------
func empieza(cual: String) -> void:
	P = cual; va = 0; t = 0.0; blancos.clear(); mira_a = null; guia = null; ojo = null; blanco = 0.0; tinte = Color(1, 1, 1, 0); _quieta = false; _negro = 0.0; _suelta_ecos(); _tarda = 0.0; _aviso = 0.0; j.inclina(0.0, true); j._giro_ya = 0.0
	for a in amigos: a.queue_free()
	for q in _bultos: q.n.queue_free()
	amigos.clear(); _bultos.clear(); for a in _arcos: a.viva = true; a.va = false; for n in a.l: n.visible = false
	for k in _agua: _agua[k].sube = 0.0; _agua[k].alto = 0.05
	for u in tubos: u.nuevo()
	for n in j.mundo.puertas: j.mundo.abre(n, false, true)
	for n in ["c_ropa", "c_arma"]: j.mundo.piezas[n].visible = true
	j.mundo.piezas.huellas.visible = true; for q in j.mundo._luces: q.viva = 1.0
	call("_a_" + cual); j.mundo.corte = _corte
func _sigue_musica(m: String, vol := 0.3) -> void: j.son.musica("res://musica/%s.mp3" % m if m else "", vol)
func _pone_blancos(que: String, donde: String, abiertos := true) -> void:
	for i in j.mundo.lug[donde].size(): var b := IsoMBlanco.new(); b.es(j, que, i, _p(donde, i), abiertos); j.suelta_enemigo(b); blancos.append(b); if i in _rotos(): b.roto()
func _dron(p: Vector2, m := Vector2.LEFT, desde := 0.3) -> IsoMDron: var d := IsoMDron.new(); d.nace(j, p, m, desde); j.suelta_enemigo(d); return d
func _rondan(l: Array[Vector2]) -> void: var d := _dron(l[0], (l[1] - l[0]).normalized(), 1.75); d.estado = "ronda"; d.ronda = l
func _drones() -> int: return j.poseidos.filter(func(z): return z is IsoMDron and z.vivo()).size()
func _quedan() -> int: return blancos.filter(func(b): return b.vivo()).size()
func _abre(n: String) -> void: j.mundo.abre(n); j.son.toca("mec-abre", 0.7, j.mundo.puertas[n].medio)
func lugares() -> Array:
	var l := []; var W: IsoMMundo = j.mundo; var puerta := func(n: String, y: Callable) -> void: if not W.puertas[n].abierta: l.append([_v(W.puertas[n].medio, 1.4), 1.7, "ABRIR", y])
	match P:
		"escudos":
			puerta.call("costillas1", func(): _abre("costillas1"); va = maxi(va, 1)); puerta.call("escudos", func(): _abre("escudos"))
		"tubo":
			if va in [4, 5]: puerta.call("membrana1", func(): _abre("membrana1"))
			if va in [4, 5]: puerta.call("ropa", func(): _abre("ropa"))
			if va == 5: l.append([_v(_p("ropa"), 1.4), 1.6, "VESTIRSE", _se_viste])
			if va == 6 and W.piezas.c_arma.visible: l.append([_v(_p("arma"), 1.6), 1.5, "AGARRAR", _agarra_arma])
			if va in [4, 7]: for u in tubos: if u.quien in ["viejo", "medica", "oficinista"] and not j._hechos.has(u.quien) and not u.vacia: l.append([_v(u.pos, 2.2), 1.6, "MIRAR", func(): j.dice(u.quien)])
		"nidos": puerta.call("nidos", func(): _abre("nidos"); if va == 1: va = 2; t = 0.0)
	return l

func avanza(dt: float) -> void:
	t += dt; _aviso -= dt; _reloj += dt; j.mundo.corte = move_toward(j.mundo.corte, _corte, dt * 1.6)
	for u in tubos: u.avanza(dt)
	for k in _agua: var a: Dictionary = _agua[k]; a.n.visible = a.sube > 0.02; a.n.position.y = a.alto; a.n.set_instance_shader_parameter("sube", a.sube)
	if _hondo(j.tomero.pos) > 0.05 and j.tomero.v.length() > 0.3: j.ruido(j.tomero.pos, IsoMAjustes.CHAPOTEA_AGACHADO if j.tomero.agachado else IsoMAjustes.CHAPOTEA * (2.0 if j.tomero.v.length() > 2.5 else 1.0), dt)
	if _hondo(j.tomero.pos) > 0.4 and j.tomero.v.length() > 0.6: _lat -= dt * j.tomero.v.length(); if _lat < 0.0: _lat = 0.9; j.son.toca("chapoteo", 0.4); j.chispas.salta(_v(j.tomero.pos, 0.2), 5, Color("bfeaf6"), 1.6, Vector3.UP, 0.4, 1.3)
	j.son.zumba({"escudos": 0.34 - 0.09 * _rotos().size(), "tubo": 0.10, "nidos": 0.12, "energia": 0.30 - 0.05 * _rotos().size(), "otro": 0.07, "nucleo": 0.36, "salida": 0.0 if va >= 4 else 0.22}[P] * (0.0 if j.titulo > 0.0 or P == "escudos" and va == 3 else 1.0), {"nucleo": 1.25, "salida": 0.7, "energia": 1.0 - 0.06 * _rotos().size()}.get(P, 1.0))
	if j.titulo <= 0.0 and j.tomero == j.tom and j.tom.cartuchos + j.tom.cargada + j.tom.balas <= 2 and not P in ["salida", "otro"]: _sin_nada += dt; if _sin_nada > 2.5: _sin_nada = 0.0; j.tom.cartuchos += 8; j.tom.cambia(false); j.son.toca("casquillo", 0.8); _ayuda("En el fondo del morral quedaban unos cartuchos.", "En el fondo del morral quedaban unos cartuchos.", 4.0)
	if j.titulo <= 0.0: call("_va_" + P, dt)
	elif P == "escudos": mira_a = Vector3(32.4, 0.6, 7.4); ojo = Vector2(32.6, 10.2)

# ---------- 1. Tomero: los escudos ----------
func _a_escudos() -> void:
	_corte = 1.0; j.encarna(j.tom, _p("entra"), Vector2.RIGHT); _pone_blancos("ancla", "anclas"); _sigue_musica("miedo", 0.26)
	if j.titulo > 0.0: return
	for q in [["soldado", Vector2(-1.2, 1.1)], ["voluntaria", Vector2(-1.5, -1.0)], ["pibe", Vector2(-2.4, 0.2)]]: var a := IsoMCompanero.new(); j.vp.add_child(a); a.pone(j, q[0], j.mundo.saca(_p("entra") + q[1] * 0.8, 0.35), Vector2.RIGHT, q[1]); a.sigue = true; a.imita = true; amigos.append(a)
	_rondan([Vector2(22.4, 7.2), Vector2(15.2, 7.2)]); _rondan([Vector2(18.6, 8.9), Vector2(22.4, 8.9), Vector2(15.4, 8.9)])
	j.despues(0.8, func(): j.dice("entra"))
func _va_escudos(dt: float) -> void:
	var x: float = j.tom.pos.x; mira_a = null; ojo = null
	if va == 1 and x > 15.0: va = 2; _ayuda("Mouse derecho apunta, izquierdo tira. Cuando el ojo se pone rojo, corréte de la raya.", "Sostené TIRAR para apuntar. Cuando el ojo se pone rojo, corréte de la raya.")
	if va == 1 and x > 12.0 and not j._hechos.has("sigilo11"): j._hechos["sigilo11"] = true; _ayuda("Los drones rondan. Agachado [C] te ven de más cerca, y el primer tiro lo ponés vos.", "Los drones rondan. Agachado te ven de más cerca, y el primer tiro lo ponés vos.", 6.0)
	if va == 2 and j.mundo.ahi == "escudos":
		_tarda -= dt; if _tarda <= 0.0 and _drones() < 2 + _rotos().size() and _quedan() > 0: _tarda = 5.5; var p: Vector2 = [Vector2(40.4, 5.6), Vector2(39.4, 12.4), Vector2(29, 13.6), Vector2(33, 2.2)].pick_random(); _dron(j.mundo.saca(p, 0.5), Vector2.LEFT, 2.7)
func _rompio_ancla(_z: Iso5Poseido) -> void:
	var n := _rotos().size(); _parpadea()
	if n == 1: j.despues(1.0, func(): j.dice("zumbido"))
	if n == 2: j.despues(1.4, func(): j.son.toca("sordo", 0.6); j.sacude(3.0); j.dice("dos"))
	if n >= 3:
		va = 3; for z in j.poseidos: if z is IsoMDron and z.vivo(): z.pega(99.0, Vector2.RIGHT)
		j.despues(1.1, func(): _corte = 0.0; j.mundo.corte = 0.0; j.son.toca("apagon", 0.9); j.son.musica("", 0.0)); j.despues(2.6, func(): j.dice("apagon"); j.al_callar(func(): j.despues(0.7, j.siguiente)))
func _parpadea() -> void: j.mundo.corte = 0.1

# ---------- 2. Josefa: el tubo ----------
func _a_tubo() -> void:
	_corte = 0.0; _sigue_musica("", 0.0); _golpes = 0; _lat = 0.0; if j.guarda.has("arma"): _con_arma(); return
	_pone_blancos("corazon", "corazones"); j.encarna(j.des, _p("josefa"), Vector2(0.7, 0.7)); if j.guarda.has("salio"): _suelto_ya(); return
	va = 0; _quieta = true; _negro = 1.0; mira_a = _v(_p("josefa") + Vector2(0.3, 0.3), 1.35); ojo = _p("josefa") + Vector2(0.9, 0.9); j.foco = mira_a; j.des.anima("flota"); j.des.position.y = 0.42; j.despues(1.6, func(): va = 1; _quieta = false; _negro = 0.0; _ayuda("Golpeá el vidrio: clic, ESPACIO o E.", "Tocá GOLPEAR."))
func _tubo_de(q: String) -> IsoMTubo: return tubos.filter(func(u): return u.quien == q)[0]
func _golpea_vidrio() -> void:
	if _tarda > 0.0: return
	_tarda = 0.30; _golpes += 1; var u := _tubo_de("josefa"); u.raja = clampf(float(_golpes - 2) / (IsoMAjustes.GOLPES_VIDRIO - 2), 0.0, 1.0); j.son.toca("golpe", 0.35, null, -0.35); j.son.toca("vidrio", 0.12 + 0.03 * _golpes, null, 0.3); j.sacude(1.0 + 0.3 * _golpes); j.des.anima("pelea", 1.8, 0.1)
	if _golpes >= IsoMAjustes.GOLPES_VIDRIO: va = 2; t = 0.0; _quieta = true; j.son.toca("ente-grita-lejos", 1.0); j.sacude(5.0)
func _va_tubo(dt: float) -> void:
	_tarda -= dt; var T: Iso5Tomero = j.tomero
	if va < 4: # adentro del líquido: el corazón, y nada más
		_lat -= dt; if _lat < 0.0: _lat = 1.05 - 0.05 * _golpes; j.son.toca("latido", 0.8)
		if va < 3: T.position = _v(T.pos, 0.42 + sin(t * 1.1) * 0.03); T.encara(Vector2(0.7, 0.7)); if va == 1 and _tarda < -0.5: T.anima("flota", 1.0, 0.5)
		if va == 2: T.anima("pelea", 2.4, 0.1); if t > 1.5: va = 3; t = 0.0; _tubo_de("josefa").rompe(); _tubo_de("josefa").cables.visible = false; T.anima("levanta", 0.9, 0.05, true); _moja("tubos", 0.34); j.guarda["salio"] = true
		if va == 3: T.pos = _p("josefa").lerp(_p("josefa") + Vector2(1.0, 1.0), clampf(t / 0.5, 0.0, 1.0)); T.position = _v(T.pos, maxf(0.0, 0.42 - t * 1.4)); if t > 0.8 and t - dt <= 0.8: j.son.toca("respira", 0.9)
		if va == 3 and t > 2.6: _suelto()
		return
	_agua.tubos.sube = move_toward(_agua.tubos.sube, _moj, dt * 0.25)
	if va == 4 and j.mundo.ahi == "ropa": va = 5
	if va == 8: _faltan_ellos += dt; if _faltan_ellos > IsoMAjustes.LOS_BUSCAN: _faltan_ellos = 0.0; for z in j.poseidos: if z is IsoSPoseido and z.suelto() and not z.sabe: z.viene()
	if va == 8 and not j.poseidos.any(func(z): return not z is IsoMBlanco and z.vivo()): va = 9; _moj = 1.0; j.son.toca("cruje", 0.8); j.sacude(6.0); j.despues(2.2, j.siguiente)
	if va == 7:
		_tarda = minf(_tarda, 6.0); if _tarda <= 0.0 and _drones() < 1 + _rotos().size() and j.mundo.ahi == "tubos": _tarda = 6.0; _llega_uno()
var _moj := 0.0
var _faltan_ellos := 0.0
func _moja(_c: String, cuanto: float) -> void: _moj = cuanto
func _suelto() -> void: va = 4; _quieta = false; mira_a = null; ojo = null; j.des.estado = "libre"; j.des.ahora = ""; j.des.agachado = true; _ronda(); _ayuda("Agachada [C] y detrás de los tubos no te ve. La salida está al este.", "Agachada y detrás de los tubos no te ve. La salida está a la derecha.", 9.0)
func _suelto_ya() -> void: var u := _tubo_de("josefa"); u.rompe(); u.cables.visible = false; j.des.pos = _p("josefa") + Vector2(1.0, 1.0); _moj = 0.34; _agua.tubos.sube = 0.34; _suelto()
func _ronda() -> void: var d := _dron(Vector2(18.6, 27.8), Vector2.LEFT, 1.75); d.estado = "ronda"; var l: Array[Vector2] = [Vector2(17.6, 28.6), Vector2(12.4, 30.6), Vector2(6.4, 29.4), Vector2(6.2, 25.2), Vector2(10.4, 23.8), Vector2(13.8, 23.6), Vector2(17.6, 25.0)]; d.ronda = l
func la_vio(d: IsoMDron) -> void: _quieta = true; j.son.toca("golpe-musica", 0.5); j.des.anima("susto", 1.0, 0.1, true); d.mira = (j.des.pos - d.pos).normalized(); j.balas.avisa(d.pos, j.des.pos, 0.7); j.despues(0.7, func(): j.fogonazo(d.position); j.son.toca("dispara-dron", 0.7); j.des._hiere(9))
func _se_viste() -> void:
	j.son.toca("papel", 0.6); j.des.hacer("toma0", 0.9, func(): j.funde(func(): j.mundo.piezas.c_ropa.visible = false; var p: Vector2 = j.des.pos; j.encarna(j.jos, p, (_p("arma") - p).normalized()); j.jos.arma.scale = Vector3.ZERO; va = 6, 2.4))
func _agarra_arma() -> void:
	j.jos.hacer("toma0", 0.8, _tiene_el_arma)
func _tiene_el_arma() -> void:
	j.mundo.piezas.c_arma.visible = false; j.jos.arma.scale = Vector3.ONE; j.guarda["arma"] = true; j.son.toca("plasma-prende", 0.9); j.destello(_v(_p("arma"), 1.5), Color(0.6, 2.2, 2.8), 9.0, 1.1); for z in j.poseidos.duplicate(): if z is IsoMDron: j.poseidos.erase(z); z.queue_free()
	j.dice("espe"); j.al_callar(_a_la_salida)
func _a_la_salida() -> void:
	va = 7; for n in ["ropa", "membrana1"]: j.mundo.abre(n, true, true)
	_dron(Vector2(26.0, 26.7), Vector2.RIGHT, 1.5); _ayuda("El arma se calienta: tirá de a poco. En la sala de los tubos hay tres bombas.", "El arma se calienta: tirá de a poco. En la sala de los tubos hay tres bombas.", 9.0); _sigue_musica("ente", 0.3)
func _con_arma() -> void:
	if blancos.is_empty(): _pone_blancos("corazon", "corazones")
	var u := _tubo_de("josefa"); u.rompe(); u.cables.visible = false; j.mundo.piezas.c_ropa.visible = false; j.mundo.piezas.c_arma.visible = false; j.encarna(j.jos, Vector2(35.2, 27.6), Vector2.LEFT); j.jos.arma.scale = Vector3.ONE; _moj = 0.34 + 0.2 * _rotos().size(); _agua.tubos.sube = _moj; for i in _rotos(): _vacia(i)
	_a_la_salida()
const DE_CADA := [["joven", "vecino", "muchacho", "obrero"], ["enfermera", "senora", "seniora"], ["vecina", "senior", "viejo", "oficinista", "medica"]]
func _vacia(i: int) -> void: for u in tubos: if u.quien in DE_CADA[i]: u.vacia = true
## Con cada bomba se vacían unos tubos. Algunos de los que estaban adentro se levantan mal.
func _rompio_corazon(z: Iso5Poseido) -> void:
	_vacia(z.cual); _moj += 0.2; var salen: Array = [["muchacho", "poseido"], ["senora", "mujer"], ["vecina", "mujer"]][z.cual]; var mas: Array = [["vecino", "poseido"], ["seniora", "viejita"], ["senior", "gordo"]][z.cual]
	for q in [salen, mas].slice(0, 2 if _rotos().size() > 1 else 1): var u := _tubo_de(q[0]); j.despues(randf_range(1.8, 2.8), _se_levanta.bind(u, q[1], z.pos))
	if _quedan() == 0: _tarda = 1e9; j.son.musica("", 0.0); j.despues(3.4, func(): va = 8)
func _se_levanta(u: IsoMTubo, cual: String, que: Vector2) -> void: if P == "tubo" and not u.roto: u.rompe(); u.cuerpo.visible = false; _salido(cual, u.pos + (j.tomero.pos - u.pos).normalized() * 0.95, _VUELTA).sale_del_tubo(que)
## Llega un dron rondando: si no la ve, no la persigue.
func _llega_uno() -> void:
	var v: Array[Vector2] = _VUELTA.duplicate(); for i in randi() % v.size(): v.append(v.pop_front())
	v.push_front(j.mundo.saca([Vector2(4, 32), Vector2(20, 22.5), Vector2(12, 34)].pick_random(), 0.5)); _rondan(v)
const _VUELTA: Array[Vector2] = [Vector2(17.6, 28.6), Vector2(12.4, 30.6), Vector2(6.4, 29.4), Vector2(6.2, 25.2), Vector2(10.4, 23.8), Vector2(17.6, 25.0)]
## Uno de los que estaban en los tubos. Con una vuelta para dar, camina por ahí.
func _salido(cual: String, p: Vector2, vuelta: Array[Vector2] = []) -> IsoMSalido:
	var m := IsoMSalido.new(); j.suelta_enemigo(m); m.pone(j, cual, j.mundo.saca(p, 0.3), "tubos"); if vuelta: m.ocupa("vaga", p, vuelta)
	return m

# ---------- 3. Tomero: los nidos ----------
func _a_nidos() -> void:
	_corte = 0.28; j.encarna(j.tom, Vector2(47.2, 7.3), Vector2.RIGHT); _pone_blancos("nido", "nidos", false); _sigue_musica("noche", 0.3); _tarda = 0.0
	if _rotos():
		j.mundo.abre("nidos", true, true); va = 2; j.encarna(j.tom, Vector2(62.6, 7.4), Vector2.RIGHT); for k in ["inundado", "nidos"]: _agua[k].sube = 0.85; _agua[k].alto = 0.18
	else: _los_del_agua(); j.son.toca("mec-golpe", 0.9); j.sacude(5.0); j.despues(0.9, func(): j.dice("separa"))
## Los que se levantaron de los tubos y siguieron el agua. Ninguno sabe que él está ahí.
func _los_del_agua() -> void:
	_vino = false; _salido("mujer", Vector2(53.4, 6.4), [Vector2(54.6, 6.3), Vector2(51.8, 8.2)]); _salido("gordo", Vector2(57.0, 8.2)).ocupa("mira", Vector2(57.6, 9.6)); _salido("poseido", Vector2(59.9, 7.0)).ocupa("golpea", Vector2(60.8, 7.0))
## Lo vieron en el pasillo: con el ruido viene un dron.
var _vino := false
func lo_vieron() -> void: if P == "nidos" and va < 2 and not _vino: _vino = true; j.despues(3.0, func(): if P == "nidos" and va < 2: _dron(Vector2(58.4, 6.4)))
func _va_nidos(dt: float) -> void:
	for k in ["inundado", "nidos"]: _agua[k].sube = move_toward(_agua[k].sube, 0.9, dt * 0.09); _agua[k].alto = move_toward(_agua[k].alto, 0.18, dt * 0.012)
	if va == 0 and j.tom.pos.x > 49.0: va = 1; _ayuda("En el agua cada paso se oye. Agachado [C], casi nada.", "En el agua cada paso se oye. Agachado, casi nada.")
	if va == 2 and j.mundo.ahi == "nidos":
		_tarda -= dt; var v := blancos.filter(func(b): return b.vivo())
		if _tarda <= 0.0 and v:
			_tarda = IsoMAjustes.NIDO_ABIERTO + IsoMAjustes.NIDO_CERRADO * v.size() / 4.0 - 1.4; var cerca := v.duplicate(); cerca.shuffle(); var b: IsoMBlanco = cerca[0]; b.pone_abierto(true); j.dice("nidos")
			j.despues(0.8, func(): if P == "nidos" and is_instance_valid(b) and b.vivo() and _drones() < mini(2, _quedan()): _dron(b.pos + (j.tom.pos - b.pos).normalized() * 0.5, (j.tom.pos - b.pos).normalized(), 0.9))
			j.despues(IsoMAjustes.NIDO_ABIERTO, func(): if is_instance_valid(b): b.pone_abierto(false))
func _rompio_nido(_z: Iso5Poseido) -> void:
	_tarda = minf(_tarda, 1.4); if _quedan() > 0: return
	va = 3; for z in j.poseidos: if z is IsoMDron and z.vivo(): z.pega(99.0, Vector2.RIGHT)
	j.despues(1.6, func(): j.son.toca("cruje", 0.9); j.sacude(8.0)); j.despues(3.0, j.siguiente)

# ---------- 4. Josefa: la energía ----------
func _a_energia() -> void:
	_corte = 0.8; _pone_blancos("conducto", "conductos"); var n := _rotos().size(); j.encarna(j.jos, Vector2(43.4 if n == 0 else _p("conductos", _rotos().max()).x, 25.2), Vector2.RIGHT); j.jos.arma.scale = Vector3.ONE; _sigue_musica("ente", 0.3); _tarda = 3.0
	for i in _rotos(): _corta_arco(i)
	j.inclina(IsoMAjustes.INCLINA[n], true); j._giro_ya = j._gira; j.despues(1.0, func(): _ayuda("La descarga se corta sola un momento: pasá ahí. Rompé los cinco conductos.", "La descarga se corta sola un momento: pasá ahí. Rompé los cinco conductos.", 8.0))
func _corta_arco(i: int) -> void: if i > 0: _arcos[i - 1].viva = false; _arcos[i - 1].va = false; for n in _arcos[i - 1].l: n.visible = false
func _va_energia(dt: float) -> void:
	var T: Iso5Tomero = j.tomero; var A := IsoMAjustes.ARCO
	if va == 9: T.position.y += dt * 0.55; T.anima("flota", 1.0, 0.4); T.ap.advance(0); return
	for i in _arcos.size():
		var a: Dictionary = _arcos[i]; if not a.viva: continue
		a.f = fmod(_reloj + i * 0.9, A.x + A.y); var antes: bool = a.va; a.va = a.f < A.x; var falta: float = A.x + A.y - a.f; if a.va and not antes: j.son.toca("descarga", 0.6, Vector2(a.x, T.pos.y))
		var chispea: bool = a.va or falta < 0.4 and randf() < 0.4; var p := Vector3(a.x, 1.35, 21.4); for k in a.l.size(): var q := Vector3(a.x + randf_range(-0.22, 0.22), 1.1 + randf_range(-0.5, 0.5), 21.4 + (k + 1) * 6.7 / 9.0); var n: MeshInstance3D = a.l[k]; n.visible = chispea; n.position = (p + q) / 2.0; n.basis = Basis.looking_at(q - p, Vector3.UP); n.scale = Vector3(0.06, 0.06, p.distance_to(q)) * (1.0 if a.va else 0.35); n.set_instance_shader_parameter("color", Color(0.6, 0.85, 1.0)); p = q
		if a.va and absf(T.pos.x - a.x) < 0.34 and T.alcanzable(): T.revolea(1, Vector2(signf(T.pos.x - a.x) if T.pos.x != a.x else -1.0, 0) * 6.0)
	var g: float = j._giro_ya; if absf(g) > 0.03 and T.estado != "muerto": var d: Vector2 = j.al_suelo(Vector2(signf(g), 0.0)); T.pos = j.mundo.saca(T.pos + d * absf(g) * IsoMAjustes.ARRASTRA * dt, 0.3)
	_tarda -= dt; if _rotos().size() >= 2 and _tarda <= 0.0 and va == 0: _tarda = randf_range(1.5, 2.6); _tira_bulto(clampf(T.pos.x + randf_range(-2.4, 2.4), 43.5, 75.5))
	_mueve_bultos(dt)
func _tira_bulto(x: float) -> void:
	var s: float = 1.0 if j._gira < 0.0 else -1.0; var z := 23.0 if s > 0.0 else 27.6; if absf(x - 50.5) < 0.9 or absf(x - 57.5) < 0.9 or absf(x - 64.5) < 0.9 or absf(x - 71.5) < 0.9: x += 1.2
	j.balas.avisa(Vector2(x, 22.6), Vector2(x, 28.0), 0.8, Color(1.0, 0.5, 0.2), 0.08, 0.05); j.despues(0.8, func(): if P == "energia" and va == 0: var n: MeshInstance3D = j.mundo.copia("t_bulto", Vector3(x, 0, z), null, j.vp); n.rotation.y = PI / 2; _bultos.append({"n": n, "v": s * 5.5, "t": 1.6, "caja": false}); j.son.toca("mec-pisa", 0.5, Vector2(x, z)))
func _mueve_bultos(dt: float) -> void:
	var T: Iso5Tomero = j.tomero
	for q in _bultos.duplicate():
		var n: MeshInstance3D = q.n; q.t -= dt
		if q.caja: # una viga que cae
			if q.t > 0.0: n.position.y = maxf(0.0, n.position.y - q.v * dt); q.v += 26.0 * dt
			if n.position.y <= 0.0 and not q.has("ya"): q["ya"] = true; j.son.toca("mec-golpe", 0.8, Vector2(n.position.x, n.position.z)); j.sacude(5.0); j.chispas.salta(n.position, 18, Color("6a6058"), 2.4, Vector3.UP, 1.2, 2.6, 0.5); if Vector2(n.position.x, n.position.z).distance_to(T.pos) < 0.85 and T.alcanzable(): T.revolea(1, Vector2(1.5, 0))
			continue
		n.position.z = clampf(n.position.z + q.v * dt, 22.6, 28.0); n.rotation.x += 0.0; if T.pos.distance_to(Vector2(n.position.x, n.position.z)) < 0.62 and T.alcanzable() and q.t > 0.3: T.revolea(1, Vector2(0, signf(q.v)) * 4.0)
		if q.t <= 0.0: _bultos.erase(q); j.chispas.salta(n.position + Vector3(0, 0.4, 0), 12, Color("a09484"), 3.0); j.son.toca("golpe", 0.5, Vector2(n.position.x, n.position.z)); n.queue_free()
func _rompio_conducto(z: Iso5Poseido) -> void:
	var n := _rotos().size(); _corta_arco(z.cual); j.inclina(IsoMAjustes.INCLINA[n]); j.son.toca("cruje", 0.9); j.sacude(7.0); _corte = 0.8 - 0.15 * n
	if n == 3: j.despues(1.6, func(): j.son.toca("sordo", 0.9); j.sacude(9.0); j.despues(0.8, func(): j.dice("cae")))
	if n < 5: j.despues(1.2, func(): if P == "energia" and _drones() < 2: _dron(j.mundo.saca(Vector2(minf(j.tomero.pos.x + 5.5, 75.8), 24.0), 0.5), Vector2.LEFT, 2.7)); return
	for d in j.poseidos: if d is IsoMDron and d.vivo(): d.pega(99.0, Vector2.RIGHT)
	j.despues(1.4, func(): va = 9; _quieta = true; _corte = 0.05; j.son.toca("apagon", 0.7)); j.despues(4.6, j.siguiente)

# ---------- 5. Tomero contra Tomero ----------
## No se pelea a los tiros. Las copias repiten lo que él hace un rato después, y con eso se le gana a la nave: hay que pisar varios discos a la vez y Tomero es uno solo.
func _a_otro() -> void:
	_corte = 0.7; j.encarna(j.tom, Vector2(13, 56.4), Vector2.UP); _sigue_musica("", 0.0); var e: int = j.guarda.get("etapa", 0); _ecos = IsoMEcos.new(); j.vp.add_child(_ecos); _ecos.arma(j, e); _ecos.rompio.connect(_rompio_losa)
	if e > 0: va = 2; _ecos.empieza(); _sigue_musica("ramirez", 0.3)
	else: _ecos.copias[0].planta(Vector2(13, 42.6), Vector2.UP)
func _va_otro(dt: float) -> void:
	_ecos.avanza(dt); _lat -= dt; if va < 3 and _lat < 0.0: _lat = 1.25 if va == 0 else 0.8; j.son.toca("latido", 0.45 if va == 0 else 0.3)
	if va == 0 and (j.tom.pos.y < 53.4 or j.tom.pos.distance_to(Vector2(13, 56.4)) > 3.6): va = 1; t = 0.0; _quieta = true; mira_a = Vector3(13, 1.0, 45.5); j.son.toca("cruje", 0.5)
	if va == 1:
		var c := _ecos.copias[0]; if t > 1.2: c.mira = Vector2.from_angle(rotate_toward(c.mira.angle(), (j.tom.pos - c.pos).angle(), dt * 1.7))
		if t > 3.4 and _negro < 0.5: _negro = 1.0; j.negro = 1.0; j.son.toca("apagon", 0.7); c._borra(0.0); c.falta = 1.0; c.visible = false
		if t > 4.6: va = 2; _negro = 0.0; _quieta = false; mira_a = null; _ecos.empieza(); _sigue_musica("ramirez", 0.3); _ayuda("Pisá los dos discos a la vez.", "Pisá los dos discos a la vez."); j.despues(7.5, func(): if P == "otro" and va == 2 and _ecos.etapa == 0: _ayuda("Hace lo mismo que hiciste vos, un rato después.", "Hace lo mismo que hiciste vos, un rato después.", 9.0))
func _rompio_losa(e: int) -> void:
	j.son.toca("cruje", 0.9); j.son.toca("sordo", 0.9); j.sacude(6.0); j.guarda["etapa"] = e; _parpadea()
	if e < IsoMAjustes.ECO.etapas.size(): return
	# ganó: las copias se quedan quietas y se deshacen de a una; él sigue
	va = 3; _quieta = true; j.tom.suelto(); j.balas.borra(); j.son.musica("", 0.0); var l := _ecos.copias; var c: Vector2 = IsoMAjustes.ECO.centro; mira_a = _v(c, 0.9); _corte = 1.0
	for q in l: if q.estado != "borrado": q.frena()
	j.despues(1.2, _ecos.revienta); for i in l.size(): j.despues(2.2 + i * 0.9, func(): if is_instance_valid(l[i]): l[i].termina())
	j.despues(5.4, func(): _corte = 0.9; mira_a = null; _quieta = false; va = 4; j.dice("copias"); j.al_callar(func(): j.despues(1.4, j.siguiente)))

# ---------- 6. El núcleo ----------
## Una vez de cada lado, dos veces: el que tira de un lado hace que se abra del otro. Ninguno lo sabe.
const LADOS := ["j", "t", "j", "t"]
func _a_nucleo() -> void: _corte = 0.5; _sigue_musica("horda", 0.32); _lado(j.guarda.get("lado", 0))
func _lado(i: int) -> void:
	va = i; t = 0.0; j.guarda["lado"] = i; for z in j.poseidos: z.queue_free()
	j.poseidos.clear(); blancos.clear(); j.balas.borra(); var de_j: bool = LADOS[i] == "j"; var v: int = j.tomero.vida; if de_j: j.encarna(j.jos, Vector2(34.5, 56.4), Vector2.UP); j.jos.arma.scale = Vector3.ONE
	else: j.encarna(j.tom, Vector2(52.6, 42.4), Vector2.LEFT)
	j.tomero.vida = maxi(v, 4); j.jos.calor = 0.0; var b := IsoMBlanco.new(); b.es(j, "ojo", 0, _p("ojoj" if de_j else "ojot"), false); j.suelta_enemigo(b); blancos.append(b); _tarda = 2.0; _aviso = 1.6; _frente = 0.0
func _va_nucleo(dt: float) -> void:
	if blancos.is_empty() or not blancos[0].vivo(): return
	var b := blancos[0]; _tarda -= dt; _aviso = maxf(_aviso, 0.01); var T: Iso5Tomero = j.tomero
	if _tarda <= 0.0:
		if b.estado == "cerrado": _tarda = IsoMAjustes.NUCLEO_ABIERTO; j.son.toca("plasma" if j.tomero == j.tom else "escopeta", 0.22, null, -0.4); j.son.toca("sordo", 0.7); j.sacude(4.0); b.pone_abierto(true) # el golpe viene del otro lado
		else: _tarda = 2.6; b.pone_abierto(false)
	_frente -= dt; if _frente > 0.0 or t < 1.4: return
	_frente = IsoMAjustes.RAFAGA_CADA * (1.0 if va < 2 else 0.85); var a := (T.pos - b.pos).angle(); var y := Vector3(b.pos.x, 1.3, b.pos.y); j.son.toca("dispara-dron", 0.5, b.pos, -0.3); _golpes += 1
	if _golpes % 3 == 2:
		for i in 9: var h := a + (i - 4) * 0.27; if i % 4 != 2: _bola(y, h, 4.4)
	elif _golpes % 3 == 1:
		for i in 3: j.despues(i * 0.16, func(): if is_instance_valid(b) and b.vivo(): _bola(y, (T.pos - b.pos).angle(), 6.6))
	else: for i in 5: _bola(y, a + (i - 2) * 0.42, 5.2)
func _bola(y: Vector3, h: float, v: float) -> void: var d := Vector2.from_angle(h); j.balas.tira(y + Vector3(d.x, 0, d.y) * 1.5, d * v, false, 1.0, 0.3)
func _rompio_ojo() -> void:
	_quieta = true; j.balas.borra(); if va < LADOS.size() - 1: j.guarda["lado"] = va + 1; j.despues(0.9, func(): j.funde(func(): _quieta = false; _lado(va + 1), 3.2)); return
	for i in 6: j.despues(i * 0.3, func(): j.son.toca("revienta", 0.7); j.sacude(9.0); j.destello(_v(_p("ojot") + Vector2(randf_range(-1, 2), randf_range(-1, 2)), 1.6), Color(4.0, 2.2, 0.8), 13.0, 0.5))
	_enciende = 0.001; j.despues(2.4, func(): _enciende = 0.0; j.siguiente())
var _enciende := 0.0

# ---------- 7. La salida ----------
func _a_salida() -> void: _corte = 0.35; _sigue_musica("horda", 0.32); _corredor(j.guarda.get("quien", "t"))
func _corredor(q: String) -> void:
	va = 0 if q == "t" else 1; t = 0.0; _quieta = false; j.guarda["quien"] = q; _frente = 53.5; _tarda = 1.6; for b in _bultos: b.n.queue_free()
	_bultos.clear(); if q == "t": j.encarna(j.tom, Vector2(59.2, 38.2), Vector2.RIGHT); j.despues(0.4, func(): j.dice("salgan"))
	else: j.encarna(j.jos, Vector2(59.2, 50.2), Vector2.RIGHT); j.jos.arma.scale = Vector3.ONE
	_ayuda("¡Corré! [SHIFT]", "¡Corré! La palanca a fondo.", 4.0)
func _va_salida(dt: float) -> void:
	var T: Iso5Tomero = j.tomero; if va >= 4: _va_nieve(dt); return
	if va >= 2: return
	var z := 38.2 if va == 0 else 50.2; _frente += dt * IsoMAjustes.DERRUMBE * (1.35 if T.pos.x - _frente > 7.0 else 1.0); _mueve_bultos(dt); _tarda -= dt; _lat -= dt
	if _lat < 0.0: _lat = 0.22; _viga(Vector2(_frente + randf_range(-1.4, 0.2), z + randf_range(-1.8, 1.8)), 0.0); j.chispas.salta(Vector3(_frente, 0.6, z + randf_range(-2, 2)), 10, Color("7a7068"), 2.2, Vector3(0.8, 0.8, 0), 1.3, 3.0, 0.2)
	if _tarda <= 0.0: _tarda = randf_range(1.0, 1.5); _viga(j.mundo.saca(Vector2(T.pos.x + 2.4 + T.v.x * 0.55, clampf(T.pos.y + randf_range(-0.8, 0.8), z - 1.7, z + 1.7)), 0.4), 0.7)
	if T.pos.x < _frente + 0.3 and T.estado != "muerto": T._hiere(9)
	if T.pos.x > 77.6: var sale := _corredor.bind("j") if va == 0 else Callable(_nieve); va = 2; _quieta = true; j.funde(sale, 1.8)
func _viga(p: Vector2, avisa: float) -> void:
	if avisa > 0.0: j.balas.avisa(p - Vector2(0, 0.8), p + Vector2(0, 0.8), avisa, Color(1.0, 0.45, 0.2), 0.06, 0.09); j.despues(avisa, func(): if P == "salida" and va < 2: _viga(p, 0.0)); return
	var n: MeshInstance3D = j.mundo.copia("t_viga", _v(p, 3.0), null, j.vp); n.rotation.y = randf_range(-0.5, 0.5); n.scale = Vector3.ONE * 0.6; _bultos.append({"n": n, "v": 5.0, "t": 2.0, "caja": true})
## Afuera. Sale Josefa; en la nieve hay huellas que van para otro lado.
func _nieve() -> void:
	va = 4; t = 0.0; for b in _bultos: b.n.queue_free()
	_bultos.clear(); j.encarna(j.jos, Vector2(31.4, 70.6), Vector2.LEFT); j.jos.arma.scale = Vector3.ONE; blanco = 1.0; _quieta = true; guia = Vector2(21.6, 69.9); j.hud._ayuda_t = 0.0; _sigue_musica("", 0.0)
func _va_nieve(dt: float) -> void:
	var T: Iso5Tomero = j.tomero; _lat += dt * 55.0
	while _lat > 1.0: _lat -= 1.0; var p: Vector3 = j.foco + Vector3(randf_range(-11, 11), randf_range(0.5, 4.0), randf_range(-8, 8)); j.chispas.vuela(p, Vector3(-1.9, -0.9, 0.7) * randf_range(0.7, 1.3), Color("e4ecf8"))
	if T.pos.distance_to(Vector2(21.6, 69.9)) < 0.5 and va == 4: va = 5; t = 0.0; guia = null
	if va == 5: T.mira = Vector2.from_angle(rotate_toward(T.mira.angle(), (Vector2(19.6, 74.0) - T.pos).angle(), dt * 1.2)); mira_a = _v(T.pos.lerp(Vector2(19.8, 74.0), smoothstep(1.6, 5.0, t)), 0.6)
	if va == 5 and t > 6.4: tinte = Color(0.80, 0.85, 0.93, clampf((t - 6.4) / 2.6, 0.0, 1.0)); if t > 9.2 and j.final_t <= 0.0: j.termina()
