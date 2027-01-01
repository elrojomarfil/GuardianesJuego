## 
class_name IsoVEnte
extends Node3D
## El Ente, "El Titiritero", atravesado en el callejón: un parásito que camina sobre tentáculos y lleva colgado al que fue su huésped. La masa y el huésped son poses (datos/titiritero.bin, de herramientas/titiritero.py) que se cambian como cuadros; el ojo gira de verdad, el huésped se hamaca y los tentáculos se arman acá.
## Hace lo mismo que en el juego publicado: ácido, rayo alto (agacharse), rayo que barre el piso (correrse), golpe con un tentáculo, y agarrar del pie o de la cintura.

const RAICES := [Vector3(0.78, 3.0, 0.62), Vector3(0.2, 2.95, 0.95), Vector3(-0.55, 3.0, 0.82), Vector3(0.9, 3.0, -0.32), Vector3(0.0, 3.05, -0.9), Vector3(-0.95, 3.05, -0.15)]
const PIES := [Vector2(3.2, 2.4), Vector2(0.9, 3.5), Vector2(-2.0, 2.9), Vector2(3.1, -1.7), Vector2(-0.2, -2.6), Vector2(-3.4, -1.2)]
const HOMBROS := [Vector3(0.75, 3.7, 0.05), Vector3(-0.1, 3.75, -0.5), Vector3(-0.6, 3.75, 0.35)]
const TRAMOS := 15
const OJO := Vector3(0.346, 3.35, 0.629)
const BOCA := Vector3(0.955, 3.03, -0.035)
const CUELGA := Vector3(0.672, 2.75, 0.742) ## de dónde cuelga el huésped
const ECHADO := 1.15 ## cuánto más abajo está la masa mientras duerme
const VE_EL_OJO := 0.64 ## cuánto queda siempre la pupila hacia la cámara, de 0 a 1

var j: Node
var pos := Vector2.ZERO
var vida := 40.0
var modo := "dormido" ## dormido, quieto, herido, escupe, rayo, golpe, agarra, tiene, muere, muerto
var t := 0.0
var mojado := false
var patas: Array = []
var brazos: Array = []
var _casa := Vector2.ZERO
var _cd := 2.5
var _brazo := -1
var _anterior := ""
var _hizo := false
var _bajo := false
var _de_la_cintura := false
var _cerrado := 0.0
var _duele := 0.0
var _golpe := 0.0
var _rumbo := 0.0 ## el rayo: hacia dónde
var _punta_rayo := Vector3.ZERO
var _gira := 0.0
var _paso_t := 0.0
var _revento := false
var _malla := {}
var _cuerpo: MeshInstance3D
var _huesped: MeshInstance3D
var _hamaca := Vector2.ZERO ## cuánto está corrido el huésped de la vertical, y a qué velocidad
var _hamaca_v := Vector2.ZERO
var _antes := Vector2.ZERO
var _baja := 0.0 ## cuánto está echado: de 0 a 1
var _ojo: MeshInstance3D
var _parpado: MeshInstance3D
var _puntas: Array[MeshInstance3D] = []
var _segs: MultiMesh
var _mat_tramos: ShaderMaterial ## el mismo, pero sabe que los tentáculos van de a pedazos
var _rayo: MeshInstance3D
var _marca: MeshInstance3D
var _marca2: MeshInstance3D
var _luz: OmniLight3D
var _mat: ShaderMaterial
var _verde: StandardMaterial3D
var _acido: Array = []
var _charcos: Array = []
var _pedazos: Array = []
var _segmento: ArrayMesh

func arma(juego: Node, p: Vector2) -> void:
	j = juego; _casa = p; pos = p; var ind: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://iso_valle/datos/titiritero.json")); var b := FileAccess.get_file_as_bytes("res://iso_valle/datos/titiritero.bin").decompress_dynamic(-1, FileAccess.COMPRESSION_GZIP)
	_mat = ShaderMaterial.new(); _mat.shader = load("res://iso_valle/shaders/ente.gdshader")
	for n: String in ind:
		var q: Array = ind[n]; var nv := int(q[1]); var o := int(q[0]); var a := []; a.resize(Mesh.ARRAY_MAX)
		var vs := b.slice(o, o + nv * 12).to_vector3_array(); o += nv * 12; var ns := b.slice(o, o + nv * 12).to_vector3_array(); o += nv * 12; var cs := b.slice(o, o + nv * 16).to_color_array(); o += nv * 16
		a[Mesh.ARRAY_VERTEX] = vs; a[Mesh.ARRAY_NORMAL] = ns; a[Mesh.ARRAY_COLOR] = cs; a[Mesh.ARRAY_INDEX] = b.slice(o, o + int(q[2]) * 12).to_int32_array(); var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); _malla[n] = m
	_cuerpo = _pone_malla(_malla.quieto_0); _huesped = _pone_malla(_malla.huesped_0); _ojo = _pone_malla(_malla.ojo); _parpado = _pone_malla(_malla.parpado_0); for i in 9: _puntas.append(_pone_malla(_malla.punta if i < 6 else _malla.pinza_0))
	_segs = MultiMesh.new(); _segs.transform_format = MultiMesh.TRANSFORM_3D; _segs.mesh = _malla.seg; _segs.instance_count = TRAMOS * 9; var mm := MultiMeshInstance3D.new(); mm.multimesh = _segs; _mat_tramos = _mat.duplicate(); _mat_tramos.set_shader_parameter("tramos", float(TRAMOS)); _mat_tramos.set_shader_parameter("paso", 0.42); mm.material_override = _mat_tramos; mm.custom_aabb = AABB(Vector3(-20, -2, -20), Vector3(40, 14, 40)); add_child(mm)
	_verde = StandardMaterial3D.new(); _verde.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; _verde.albedo_color = Color("7dffa4"); _rayo = _pone_malla(_caja(1.0)); _rayo.material_override = _verde; _rayo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mm2 := ShaderMaterial.new(); mm2.shader = load("res://iso_valle/shaders/marca.gdshader"); for k in 2: var c := PlaneMesh.new(); c.size = Vector2.ONE; var o := _pone_malla(c); o.material_override = mm2; o.top_level = true; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.visible = false; _marca = _marca2; _marca2 = o
	_luz = OmniLight3D.new(); _luz.light_color = Color("5dff9a"); _luz.omni_range = 9.0; add_child(_luz); revive()
func _caja(s: float) -> BoxMesh: var c := BoxMesh.new(); c.size = Vector3.ONE * s; return c
func _pone_malla(m: Mesh) -> MeshInstance3D: var o := MeshInstance3D.new(); o.mesh = m; o.material_override = _mat; o.extra_cull_margin = 4.0; add_child(o); return o

## De cero: dormido y entero.
func revive() -> void:
	vida = IsoVAjustes.ENTE.vida; mojado = false; modo = "dormido"; t = 0.0; patas.clear(); brazos.clear(); pos = _casa; _limpia(); _revento = false; visible = true; _anterior = ""; _baja = 1.0; _antes = pos; _hamaca = Vector2.ZERO; _hamaca_v = Vector2.ZERO
	for i in 6: patas.append({"vida": IsoVAjustes.ENTE.pata, "viva": true, "pie": _casa + PIES[i], "de": _casa + PIES[i], "a": _casa + PIES[i], "k": 1.0, "corto": 0.0, "golpe": 0.0})
	for i in 3: brazos.append({"vida": IsoVAjustes.ENTE.brazo, "p": Vector3.ZERO, "modo": "suelto", "t": 0.0, "a": Vector2.ZERO, "largo": 1.0, "golpe": 0.0}); brazos[i].p = _suelto(i)
## Tomero vuelve a empezar al lado: el Ente queda como estaba, lastimado y despierto.
func espera() -> void: _limpia(); if vivo() and modo != "dormido": _pone("quieto"); _cd = 2.5
func _limpia() -> void:
	for l in [_acido, _charcos, _pedazos]: for q in l: q.o.queue_free()
	_acido.clear(); _charcos.clear(); _pedazos.clear(); _brazo = -1
	for b in brazos: if b.modo != "cortado": b.modo = "suelto"; b.t = 0.0
func muerto_ya() -> void: _gira = 0.0; vida = 0.0; modo = "muerto"; t = 9.0; mojado = true; for p in patas: p.viva = false; p.corto = 1.0
func vivo() -> bool: return modo not in ["muere", "muerto"]
func despierto() -> bool: return vivo() and modo != "dormido"
func _pone(m: String) -> void: modo = m; t = 0.0; _hizo = false
func _furia() -> float: return 0.55 + 0.45 * vida / IsoVAjustes.ENTE.vida
func _al_mundo(p: Vector3) -> Vector3: return _cuerpo.global_transform * p
func ojo() -> Vector3: return _al_mundo(OJO)
func en_suelo(p: Vector3) -> Vector2: return Vector2(p.x, p.z)
func despierta() -> void:
	if modo != "dormido": return
	_pone("quieto"); _cd = 2.2; if j.historia.presenta(): return
	j.son.toca("ente-grita", 1.0); j.sacude(7.0); j.historia.desperto()
## Vuelve de la cinemática: el primer ataque espera a que arranque la música de la pelea.
func presentado(falta: float) -> void: _cd = maxf(2.2, falta + 0.6); j.sacude(5.0)

# ---------- lo que le hacen ----------
func _salpica(p: Vector3, n: int) -> void: j.chispas.salta(p, n, Color("58ff86"), 3.4, Vector3.UP * 0.8, 0.9, 1.9, 8.0)
func _dist(a: Vector2, d: Vector2, p: Vector2) -> Vector2: var k := (p - a).dot(d); return Vector2(k, (a + d * k).distance_to(p))
## Un tiro. Devuelve si le dio a algo. Primero lo que está más cerca: un tentáculo cruzado, el ojo o el cuerpo.
func tiro(a: Vector2, d: Vector2, abre: float, hasta: float) -> bool:
	if not vivo(): return false
	var l := a.distance_to(pos); if l > IsoVAjustes.ALCANCE + 2.5 or d.dot((pos - a).normalized()) < 0.3: return false
	var ancho := func(k: float, r: float) -> float: return r + tan(deg_to_rad(abre)) * k * 0.5
	for i in 3:
		var b: Dictionary = brazos[i]; if b.modo not in ["clavado", "arrastra", "alza", "va"]: continue
		var q := _dist(a, d, en_suelo(b.p)); if q.x > -0.5 and q.x < minf(hasta, l) and q.y < ancho.call(q.x, 0.55): _le_pega_a(b, b.p); return true
	var o := en_suelo(ojo()); var q := _dist(a, d, o); var al_ojo: bool = q.x > 0.0 and q.y < ancho.call(q.x, 1.0 if _juntando() else 0.72)
	if not al_ojo or q.y > 0.55:
		for i in 6:
			var p: Dictionary = patas[i]; if not p.viva: continue
			var w := _dist(a, d, p.pie); if w.x > 0.0 and w.x < hasta and w.y < 0.4 and (not al_ojo or w.y < q.y): despierta(); _le_pega_a(p, Vector3(p.pie.x, 0.5, p.pie.y)); return true
	if al_ojo and _cerrado <= 0.0: _al_ojo(q.x); return true
	var c := _dist(a, d, pos); if c.x > 0.0 and c.y < ancho.call(c.x, 1.9): _al_cuerpo(IsoVAjustes.ENTE.cuerpo, Vector3(pos.x, 2.9, pos.y) + Vector3(-d.x, 0, -d.y) * 1.3, 10); return true
	return false
## De cerca: a los golpes. Al brazo que tenga más a mano, o al cuerpo.
func de_cerca(a: Vector2, r: float) -> bool:
	if not vivo(): return false
	for b in brazos: if b.modo in ["clavado", "arrastra"] and en_suelo(b.p).distance_to(a) < r + 0.6: _le_pega_a(b, b.p); return true
	for p in patas: if p.viva and (p.pie as Vector2).distance_to(a) < r: despierta(); _le_pega_a(p, Vector3(p.pie.x, 0.6, p.pie.y)); return true
	if a.distance_to(pos) < r + 1.7: _al_cuerpo(IsoVAjustes.ENTE.cuerpo * 0.7, Vector3(a.x, 1.3, a.y).lerp(Vector3(pos.x, 1.6, pos.y), 0.6), 8); return true
	return false
func _juntando() -> bool: return modo == "rayo" and t < IsoVAjustes.ENTE.rayo_carga
func _al_ojo(l: float) -> void:
	despierta(); var antes := vida; _cerrado = IsoVAjustes.ENTE.ojo_cierra; _duele = 0.6; j.son.toca("ente-ruge", 0.9, pos)
	if _juntando(): vida -= IsoVAjustes.ENTE.ojo_carga; _pone("herido"); _cd = IsoVAjustes.ENTE.cd * 1.4; _salpica(ojo(), 60); j.son.toca("revienta", 0.9, pos); j.sacude(6.0); j.hud.cartel("¡LE REVENTASTE EL RAYO EN EL OJO!")
	else: vida -= IsoVAjustes.ENTE.ojo * (1.0 if l < 5.0 else IsoVAjustes.ENTE.ojo_lejos); _salpica(ojo(), 34); j.sacude(3.0); if modo == "quieto": _pone("herido")
	_golpe = 1.0; _pierde(antes)
func _al_cuerpo(d: float, p: Vector3, n: int) -> void:
	despierta(); var antes := vida; vida -= d; _golpe = 0.6; _salpica(p, n); j.son.toca("impacto", 0.7, pos)
	if modo == "quieto": _pone("herido")
	_pierde(antes)
func _le_pega_a(q: Dictionary, p: Vector3) -> void:
	q.vida -= 1; q.golpe = 1.0; _salpica(p, 12); j.son.toca("impacto", 0.7, en_suelo(p)); if q.vida <= 0: corta(q, p, false)
func _pierde(antes: float) -> void: ## cada tanto que pierde vida se le cae una pata
	for c: float in IsoVAjustes.ENTE.cortes: if antes > c and vida <= c: _corta_una()
	if vida <= 0.0: _muere()
func _corta_una() -> void: for p in patas: if p.viva: corta(p, Vector3(p.pie.x, 0.5, p.pie.y), true); return
func corta(q: Dictionary, p: Vector3, gratis: bool) -> void:
	if (q.has("viva") and not q.viva) or q.get("modo", "") == "cortado": return
	if q.has("viva"): q.viva = false
	else: var tenia: bool = q.modo in ["arrastra", "alza"]; q.modo = "cortado"; q.t = 0.0; if tenia: lo_suelta()
	for i in 3: var o := MeshInstance3D.new(); o.mesh = _malla.seg; o.material_override = _mat; o.top_level = true; add_child(o); _pedazos.append({"o": o, "p": p + Vector3(randf_range(-0.3, 0.3), 0.25 * i, randf_range(-0.3, 0.3)), "v": Vector3(randf_range(0.5, 3.4), randf_range(3.5, 6.0), randf_range(-1.5, 2.0)), "g": randf() * 6.0, "s": randf_range(0.22, 0.32), "t": 7.0})
	_salpica(p, 34); j.son.toca("ente-ruge", 0.8, pos); j.son.toca("salpica", 0.9, en_suelo(p)); j.sacude(4.0)
	if not gratis: var antes := vida; vida -= IsoVAjustes.ENTE.corte; _pierde(antes)
## La crecida le pega de lleno: le arranca dos patas. Una sola vez.
func ola() -> void:
	if mojado or not vivo(): return
	mojado = true; despierta(); var antes := vida; vida -= IsoVAjustes.ENTE.ola; _corta_una(); _corta_una(); _golpe = 1.0; j.sacude(8.0); j.chispas.salta(Vector3(pos.x + 1.5, 0.6, pos.y + 3.4), 90, Color("b8d4d8"), 6.0, Vector3(-0.3, 1.0, -0.4), 1.1, 2.2, 9.0); j.son.toca("chapoteo", 1.0); j.son.toca("ente-ruge", 1.0)
	if modo in ["tiene", "agarra"]: lo_suelta()
	_pone("herido"); _cd = 2.0; _pierde(antes)
func _muere() -> void:
	if modo in ["muere", "muerto"]: return
	if modo == "tiene": lo_suelta()
	vida = 0.0; _pone("muere"); _rayo.visible = false; for q in _acido: q.o.queue_free()
	_acido.clear(); j.son.musica("", 0.0); j.son.toca("ente-muere", 1.0); j.sacude(8.0); j.historia.cayo_el_ente()

# ---------- agarrar ----------
func se_zafo() -> void: ## si tenía cartuchos, de un escopetazo a quemarropa; si no, a los tirones
	if _brazo < 0: return
	var b: Dictionary = brazos[_brazo]
	if j.tomero.armado() and j.tomero.cargada > 0:
		j.tomero.cargada -= 1; j.son.toca("escopeta", 0.9); j.fogonazo(b.p); corta(b, b.p, false)
		if not vivo(): return
	else: b.modo = "suelto"; b.t = 0.0; _salpica(b.p, 8)
	_brazo = -1; _pone("herido"); _cd = IsoVAjustes.ENTE.cd * _furia() + 0.6
func lo_suelta() -> void:
	if _brazo >= 0 and brazos[_brazo].modo != "cortado": brazos[_brazo].modo = "suelto"; brazos[_brazo].t = 0.0
	_brazo = -1; if modo in ["tiene", "agarra"]: _pone("quieto"); _cd = IsoVAjustes.ENTE.cd
	if j.tomero.estado == "colgado": j.tomero.cae_del_ente()

# ---------- un cuadro ----------
func avanza(dt: float) -> void:
	t += dt; _cerrado = 0.0 if modo == "rayo" else maxf(0.0, _cerrado - dt); _golpe = maxf(0.0, _golpe - dt * 5.0); _duele = maxf(0.0, _duele - dt)
	var T: IsoVTomero = j.tomero; var l := T.pos.distance_to(pos); visible = l < 60.0 or modo == "muere"
	if not visible: return
	_suelto_se_mueve(dt); _rayo.visible = false; _marca.visible = false; _marca2.visible = false; _luz.light_energy = 0.5 + 0.2 * sin(t * 2.0) if vivo() else 0.0; _luz.position = _cuerpo.transform * (OJO + Vector3(0.6, 0, 0.8))
	match modo:
		"dormido": if T.estado != "muerto" and (l < IsoVAjustes.ENTE.despierta or l < IsoVAjustes.ENTE.se_ve and j.historia.lo_ve()): despierta()
		"herido": if t > 0.35: _pone("quieto")
		"quieto": _camina(dt); if _cd <= 0.0 and l < IsoVAjustes.ENTE.alcance and T.estado not in ["muerto", "colgado"]: _ataca(l)
		"escupe":
			if not _hizo and t > 0.42: _hizo = true; _escupe()
			if t > 0.95: _termina()
		"rayo": _tira_rayo()
		"golpe": _aplasta()
		"agarra": _se_tira(dt)
		"tiene": _lo_tiene(dt)
		"muere":
			if t > 1.75 and not _revento: _revento = true; j.son.toca("revienta", 1.0); _salpica(ojo(), 110); j.sacude(9.0)
			if fmod(t, 0.3) < dt: _salpica(Vector3(pos.x, 1.6, pos.y) + Vector3(randf_range(-1.6, 1.6), 0, randf_range(-0.5, 1.4)), 12)
			for i in 6: if patas[i].viva and t > 0.4 + i * 0.3: corta(patas[i], Vector3(patas[i].pie.x, 0.5, patas[i].pie.y), true)
			for i in 3: if brazos[i].modo != "cortado" and t > 0.7 + i * 0.5: brazos[i].modo = "cortado"; brazos[i].t = 0.0
			if t > 4.0: modo = "muerto"
	_dibuja(dt)
func _camina(dt: float) -> void:
	_cd -= dt; var T: IsoVTomero = j.tomero; var meta := Vector2(clampf(T.pos.x - 4.6, _casa.x, _casa.x + 3.3), clampf(lerpf(_casa.y, T.pos.y, 0.3), _casa.y - 1.0, _casa.y + 0.5)); var d := meta - pos
	if _cd > 0.55 and d.length() > 0.1: pos += d.normalized() * minf(d.length(), IsoVAjustes.ENTE.vel * dt); _paso_t -= dt; if _paso_t <= 0.0: _paso_t = 1.55; j.son.toca("ente-pasos", 0.8, pos)
func _termina() -> void: _pone("quieto"); _cd = IsoVAjustes.ENTE.cd * _furia()
func _brazo_libre() -> int:
	for i in 3: if brazos[i].modo == "suelto": return i
	return -1
## Elige: de cerca usa los brazos; de lejos, el ácido o el rayo. No repite dos veces seguidas lo mismo.
func _ataca(l: float) -> void:
	var o := ["escupe", "bajo", "alto"]
	if _brazo_libre() >= 0:
		if l < IsoVAjustes.ENTE.agarra: o.append_array(["pie", "pie", "cintura", "cintura"])
		if l < IsoVAjustes.ENTE.golpe: o.append_array(["golpe", "golpe"])
	o = o.filter(func(q: String) -> bool: return q != _anterior); var que: String = o.pick_random(); _anterior = que; ataca_con(que)
func ataca_con(que: String) -> void:
	match que:
		"escupe": _pone("escupe")
		"bajo", "alto": _pone("rayo"); _bajo = que == "bajo"; j.son.toca("ente-carga", 0.9, pos); j.historia.avisa("rayo")
		_:
			_brazo = _brazo_libre(); if _brazo < 0: return
			var b: Dictionary = brazos[_brazo]; b.t = 0.0; b.a = j.tomero.pos; _de_la_cintura = que == "cintura"; b.modo = "amaga"; _pone("golpe" if que == "golpe" else "agarra"); if que != "golpe": j.historia.avisa("agarre")
func _escupe() -> void:
	j.son.toca("ente-escupe", 0.9, pos); var n := 3 if vida < IsoVAjustes.ENTE.vida * 0.5 else 2 if vida < IsoVAjustes.ENTE.vida * 0.8 else 1; var b := _al_mundo(BOCA); var T: IsoVTomero = j.tomero; var lado := (T.pos - pos).normalized().orthogonal()
	for k in n:
		var a := T.pos + T.v * 0.35 + lado * (k - (n - 1) / 2.0) * 1.5; var s := clampf(a.distance_to(en_suelo(b)) / 7.5, 0.7, 1.35); var o := MeshInstance3D.new(); var e := SphereMesh.new(); e.radius = 0.2; e.height = 0.4; e.radial_segments = 8; e.rings = 4; o.mesh = e; o.material_override = _verde; o.top_level = true; add_child(o); o.position = b
		_acido.append({"o": o, "v": Vector3((a.x - b.x) / s, (0.1 - b.y) / s + 0.5 * IsoVAjustes.ENTE.acido_g * s, (a.y - b.z) / s), "a": a})
func _tira_rayo() -> void:
	var E: Dictionary = IsoVAjustes.ENTE; var o := ojo(); var T: IsoVTomero = j.tomero; var os := en_suelo(o)
	if t < E.rayo_carga:
		if t < E.rayo_carga - 0.35: _rumbo = lerp_angle(_rumbo, (T.pos - os).angle(), 0.2) if t > 0.1 else (T.pos - os).angle()
		_luz.light_energy = 0.6 + 2.6 * t / E.rayo_carga; if randf() < 0.8: var g := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized() * 1.4; j.chispas.salta(o + g, 1, Color("9effb8"), 3.2, -g.normalized(), 0.34, 1.4, 0.0)
		var d := Vector2.from_angle(_rumbo); var k: float = t / E.rayo_carga; _marca_en(_marca, os + d * 7.6, Vector2(12.5, 0.34 if not _bajo else 0.9), _rumbo, k, Color("60ff90") if _bajo else Color("ff6a50")); return
	if t > E.rayo_carga + E.rayo_dura: if t > E.rayo_carga + E.rayo_dura + 0.35: _termina(); _cd *= 1.1
	if t > E.rayo_carga + E.rayo_dura or modo != "rayo": return
	if not _revento_sonido: _revento_sonido = true; j.son.toca("ente-rayo", 1.0, pos); j.despues(1.2, func(): _revento_sonido = false)
	var k: float = (t - E.rayo_carga) / E.rayo_dura; var d := Vector2.from_angle(_rumbo); var f: Vector2; var y := 1.35
	if _bajo: f = os + d * (1.4 + 12.4 * k); y = 0.05; j.chispas.salta(Vector3(f.x, 0.1, f.y), 4, Color("b4ffc8"), 2.6, Vector3.UP, 0.5, 1.5, 6.0)
	else: f = os + d * 15.0 * j.mundo.corta(os + d * 3.0, os + d * 15.0, 1.6); f = f if f.distance_to(os) > 4.0 else os + d * 4.0
	_punta_rayo = Vector3(f.x, y, f.y); var m := (o + _punta_rayo) / 2.0; var v := _punta_rayo - o; _rayo.visible = true; _rayo.global_transform = Transform3D(Basis.looking_at(v.normalized()) * Basis().scaled(Vector3(0.2 + 0.08 * sin(t * 60.0), 0.2, v.length())), m); _luz.light_energy = 3.4; _luz.position = to_local(o.lerp(_punta_rayo, 0.75) + Vector3(0, 0.8, 0)); j.sacude(1.6)
	if _hizo or T.estado == "muerto": return
	var w := _dist(os, d, T.pos); var toca := T.pos.distance_to(f) < 0.85 if _bajo else w.x > 0.0 and w.x < os.distance_to(f) and w.y < 0.42 and not T.agachado
	if toca and T.alcanzable(): _hizo = true; T.hiere(E.rayo_dano); T.quema = 1.0
var _revento_sonido := false
func _marca_en(o: MeshInstance3D, p: Vector2, tam: Vector2, ang: float, k: float, c: Color) -> void: o.visible = true; o.global_transform = Transform3D(Basis(Vector3.UP, -ang) * Basis().scaled(Vector3(tam.x, 1, tam.y)), Vector3(p.x, 0.09, p.y)); o.set_instance_shader_parameter("tinta", c); o.set_instance_shader_parameter("k", k)
## Levanta un tentáculo y lo deja caer donde estaba.
func _aplasta() -> void:
	var b: Dictionary = brazos[_brazo] if _brazo >= 0 else {}; if b.is_empty() or b.modo == "cortado": _brazo = -1; _termina(); return
	var T: IsoVTomero = j.tomero
	if b.modo == "amaga":
		b.a = (b.a as Vector2).lerp(T.pos, 0.06); b.a = pos + (b.a - pos).limit_length(5.0); _marca_en(_marca, b.a, Vector2.ONE * 2.1, 0.0, t / IsoVAjustes.ENTE.amaga, Color("ff6a50")); if t > IsoVAjustes.ENTE.amaga: b.modo = "cae"; b.t = 0.0; j.son.toca("aire", 0.9, b.a)
	elif b.modo == "cae" and b.t > 0.13:
		b.modo = "clavado"; b.t = 0.0; j.sacude(5.0); j.son.toca("golpe", 1.0, b.a); j.chispas.salta(Vector3(b.a.x, 0.1, b.a.y), 26, Color("8a7458"), 3.0, Vector3.UP, 0.6, 1.8, 6.0); if T.pos.distance_to(b.a) < 1.05 and T.alcanzable(): T.hiere(2)
	elif b.modo == "clavado" and b.t > 0.75: b.modo = "suelto"; _brazo = -1; _termina()
## Se tira a agarrarlo: del pie o de la cintura (esa se esquiva también agachándose).
func _se_tira(_dt: float) -> void:
	var b: Dictionary = brazos[_brazo] if _brazo >= 0 else {}; if b.is_empty() or b.modo == "cortado": _brazo = -1; _termina(); return
	var T: IsoVTomero = j.tomero
	if b.modo == "amaga":
		if t < IsoVAjustes.ENTE.amaga * 0.75: b.a = T.pos
		var d: Vector2 = b.a - pos; _marca_en(_marca, pos + d * 0.5, Vector2(d.length(), 0.5), d.angle(), t / IsoVAjustes.ENTE.amaga, Color("ffb050") if _de_la_cintura else Color("ff6a50")); _marca_en(_marca2, b.a, Vector2.ONE * 1.3, 0.0, t / IsoVAjustes.ENTE.amaga, Color("ff6a50"))
		if t > IsoVAjustes.ENTE.amaga: b.modo = "va"; b.t = 0.0; b.a = pos + d + d.normalized() * 0.5; j.son.toca("aire", 0.9, b.a)
	elif b.modo == "va":
		if not _hizo and en_suelo(b.p).distance_to(T.pos) < 0.7: if T.alcanzable() and not (_de_la_cintura and T.agachado): _lo_agarra(b); return
		if en_suelo(b.p).distance_to(b.a) < 0.25 and b.t > 0.25 or b.t > 0.8: b.modo = "clavado"; b.t = 0.0
	elif b.modo == "clavado" and b.t > 0.55: b.modo = "suelto"; _brazo = -1; _termina()
func _lo_agarra(b: Dictionary) -> void: b.modo = "alza" if _de_la_cintura else "arrastra"; b.t = 0.0; _pone("tiene"); j.tomero.lo_agarra_el_ente(self, _de_la_cintura); j.son.toca("ente-ruge", 0.7, pos); j.son.toca("agarra", 0.9)
## Lo tiene: lo arrastra hasta la boca o lo revolea en el aire.
func _lo_tiene(dt: float) -> void:
	var T: IsoVTomero = j.tomero; var b: Dictionary = brazos[_brazo] if _brazo >= 0 else {}; if b.is_empty() or T.estado != "colgado": lo_suelta(); return
	var d := pos - T.pos; var frente := Vector2(pos.x + 2.6, pos.y + 1.4)
	if b.modo == "arrastra":
		T.pos += (frente - T.pos).normalized() * IsoVAjustes.ENTE.arrastra * (0.6 + 0.6 * absf(sin(t * 4.0))) * dt; T.en_el_aire = 0.0; if randf() < 0.4: j.chispas.salta(Vector3(T.pos.x, 0.1, T.pos.y), 2, Color("8a7458"), 1.4, Vector3.UP, 0.5, 1.6, 4.0)
		if T.pos.distance_to(frente) < 0.35: j.son.toca("muerde", 1.0); _lastima()
	else:
		var k := smoothstep(0.0, 0.7, t); T.en_el_aire = 1.7 * k + sin(t * 5.0) * 0.2 * k; T.pos = T.pos.lerp(pos + Vector2(3.6 + sin(t * 2.3) * 0.9, 2.2 + cos(t * 1.9)), minf(1.0, dt * 2.0)); if t > IsoVAjustes.ENTE.alza: j.son.toca("golpe", 1.0); _lastima()
	if d.length() > 30.0: lo_suelta()
func _lastima() -> void: var T: IsoVTomero = j.tomero; var b: Dictionary = brazos[_brazo]; b.modo = "suelto"; b.t = 0.0; _brazo = -1; _pone("quieto"); _cd = IsoVAjustes.ENTE.cd + 0.8; T.cae_del_ente(); T.hiere(2)

func _suelto_se_mueve(dt: float) -> void:
	var T: IsoVTomero = j.tomero
	for q in _acido.duplicate():
		q.v.y -= IsoVAjustes.ENTE.acido_g * dt; q.o.position += q.v * dt; var p: Vector3 = q.o.position; if randf() < 0.4: j.chispas.salta(p, 1, Color("58ff86"), 0.5, Vector3.DOWN, 0.4, 1.4, 4.0)
		if p.distance_to(T.position + Vector3(0, 1.0, 0)) < 0.6 and T.alcanzable(): T.hiere(1); T.quema = 0.8; q.o.queue_free(); _acido.erase(q); j.son.toca("quema", 0.8); continue
		if p.y < 0.12:
			q.o.queue_free(); _acido.erase(q); var o := MeshInstance3D.new(); var c := CylinderMesh.new(); c.top_radius = 0.85; c.bottom_radius = 0.95; c.height = 0.03; c.radial_segments = 11; o.mesh = c; o.material_override = _verde; o.top_level = true; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o); o.position = Vector3(p.x, j.mundo.piso(p.x, p.z) + 0.03, p.z); _charcos.append({"o": o, "t": IsoVAjustes.ENTE.charco, "q": 0.0}); _salpica(p, 14); j.son.toca("salpica", 0.7, en_suelo(p))
	for q in _charcos.duplicate():
		q.t -= dt; q.q -= dt; var k := clampf(q.t / 0.8, 0.0, 1.0); q.o.scale = Vector3(k, 1, k * 0.85); if q.t <= 0.0: q.o.queue_free(); _charcos.erase(q); continue
		if randf() < dt * 7.0: j.chispas.salta(q.o.position + Vector3(randf_range(-0.6, 0.6), 0.05, randf_range(-0.5, 0.5)), 1, Color("a8ffc0"), 1.0, Vector3.UP, 0.5, 1.2, 0.0)
		if q.q <= 0.0 and en_suelo(q.o.position).distance_to(T.pos) < 0.85 * k and T.alcanzable(): q.q = IsoVAjustes.ENTE.quema * 2.0; T.quema = 0.7; j.son.toca("quema", 0.8); T.hiere(1)
	for q in _pedazos.duplicate():
		q.t -= dt; q.v.y -= 12.0 * dt; q.p += q.v * dt; q.g += dt * 6.0; if q.p.y < 0.2: q.p.y = 0.2; q.v = Vector3(q.v.x * 0.4, absf(q.v.y) * 0.3 if absf(q.v.y) > 1.5 else 0.0, q.v.z * 0.4)
		q.o.global_transform = Transform3D(Basis(Vector3(0.6, 0.8, 0).normalized(), q.g if q.v.length() > 0.2 else 1.0).scaled(Vector3(q.s * 1.6, q.s, q.s) * minf(1.0, q.t)), q.p); if q.t <= 0.0: q.o.queue_free(); _pedazos.erase(q)

# ---------- cómo se ve ----------
## Mira a Tomero, pero nunca tanto que desde la cámara no se le vea la pupila: es adonde hay que tirarle.
func _a_la_vista(v: Vector3) -> Vector3: var c: Vector3 = j.cam.basis.z; var k := v.dot(c); return v if k > VE_EL_OJO else c * VE_EL_OJO + (v - c * k).normalized() * sqrt(1.0 - VE_EL_OJO * VE_EL_OJO)
func _suelto(i: int) -> Vector3: var T: Vector2 = j.tomero.pos - pos; var a := clampf(T.angle(), -0.9, 1.3) if T.length() < 40.0 else 0.4; var s := t * 1.3 + i * 2.1; return Vector3(pos.x, 0, pos.y) + Vector3(cos(a + (i - 1) * 0.75) * (2.5 + 0.35 * sin(s)), 2.9 + 0.7 * sin(s * 0.83) + i * 0.35, sin(a + (i - 1) * 0.75) * (2.5 + 0.35 * cos(s)))
func _dibuja(dt: float) -> void:
	position = Vector3(pos.x, 0, pos.y); _mat.set_shader_parameter("golpe", _golpe); _mat_tramos.set_shader_parameter("golpe", _golpe); var T: IsoVTomero = j.tomero; var pose := "quieto_%d" % [0, 1, 0, 2][int(t * 2.4) % 4]
	match modo:
		"escupe": pose = "escupe_%d" % clampi(int(t / 0.17), 0, 3)
		"rayo": pose = "carga_%d" % (0 if t < 0.3 else 1 + int(t * 7.0) % 2)
		"herido": pose = "herido_%d" % (0 if t < 0.22 else 1)
		"tiene": pose = "escupe_%d" % (1 + int(t * 4.0) % 2)
		"muere", "muerto": pose = "muere_%d" % clampi(int((t - 0.6) / 0.55), 0, 5)
	_cuerpo.mesh = _malla[pose]; var hacia := clampf(angle_difference(deg_to_rad(52), (T.pos - pos).angle()), -1.0, 0.5) if vivo() and modo != "dormido" else -0.25; _gira = lerp_angle(_gira, -hacia * 0.75, minf(1.0, dt * 2.0)); _cuerpo.rotation.y = _gira; _mece(dt)
	var roto := not vivo(); _ojo.visible = not roto; _parpado.visible = not roto
	if not roto:
		var o := OJO; _ojo.transform = _cuerpo.transform * Transform3D(Basis(), o); var m := T.position + Vector3(0, 1.2, 0) if modo != "dormido" else ojo() + Vector3(2, -3, 4)
		if modo == "rayo": var d := Vector2.from_angle(_rumbo) * 6.0; m = Vector3(pos.x + d.x, 0.8, pos.y + d.y)
		var v := (m - _ojo.global_position).normalized(); if modo != "dormido": v = _a_la_vista(v)
		_ojo.global_basis = Basis.looking_at(-v, Vector3.UP); var c = _malla.parpado_2 as Mesh if _cerrado > 0.25 or modo == "dormido" and fmod(t, 6.0) < 5.0 or fmod(t, 4.7) < 0.12 else _malla.parpado_1 if _cerrado > 0.0 or modo == "dormido" else _malla.parpado_0; _parpado.mesh = c; _parpado.transform = _cuerpo.transform * Transform3D(Basis(), o)
	for i in 6: _pata(i, dt)
	for i in 3: _mueve_brazo(i, dt)
## La masa se balancea sobre las patas; el huésped cuelga de los cordones y llega tarde a todo, como un peso muerto.
func _mece(dt: float) -> void:
	_baja = move_toward(_baja, 1.0 if modo == "dormido" else 0.0, dt * 1.1); var sacude_ := _golpe * 0.09; var atras := 0.28 * clampf(1.0 - t / 0.35, 0.0, 1.0) if modo == "herido" else -0.12 if modo == "escupe" and t > 0.42 and t < 0.7 else 0.0
	_cuerpo.position = Vector3(-atras, -ECHADO * smoothstep(0.0, 1.0, _baja) + (0.06 * sin(t * 2.0) if modo != "dormido" else 0.03 * sin(t * 0.9)), -atras) if vivo() else Vector3.ZERO
	_cuerpo.position += Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * sacude_; var v := (pos - _antes) / maxf(dt, 0.001); _antes = pos
	var tira := Vector2(0.16 * sin(t * 1.1), 0.12 * sin(t * 1.7)) - v * 0.25 + Vector2.ONE * (_golpe * 0.9); _hamaca_v += ((tira - _hamaca) * 14.0 - _hamaca_v * 1.5) * dt; _hamaca += _hamaca_v * dt; _hamaca = _hamaca.limit_length(0.9)
	_huesped.visible = true; var pose := 3 if modo == "dormido" or _baja > 0.6 else 2 if modo in ["herido", "muere"] or modo == "rayo" and t < IsoVAjustes.ENTE.rayo_carga else 1 if modo in ["escupe", "agarra", "golpe", "tiene"] else 0; _huesped.mesh = _malla["huesped_%d" % pose]
	if vivo() or t < 1.9: # colgado
		var h := _hamaca * (0.0 if _baja > 0.6 else 1.0); _huesped.transform = _cuerpo.transform * Transform3D(Basis(Vector3(1, 0, 0), h.y * 0.5) * Basis(Vector3(0, 0, 1), -h.x * 0.5), CUELGA) * Transform3D(Basis(), -CUELGA)
	else: # al morir el Ente se le cortan los cordones y cae de boca
		_huesped.mesh = _malla.huesped_0; var k := minf(1.0, (t - 1.9) / 0.55); k *= k; _huesped.transform = Transform3D(Basis(Vector3(0.7071, 0, -0.7071), 1.5 * k), Vector3(1.15, 0.16 * k, 1.15)) * Transform3D(Basis(), Vector3(-0.75, 0, -0.75))
func _pata(i: int, dt: float) -> void:
	var p: Dictionary = patas[i]; p.golpe = maxf(0.0, p.golpe - dt * 4.0); if not p.viva: p.corto = minf(1.0, p.corto + dt * 3.0)
	var casa: Vector2 = pos + PIES[i]; if p.k >= 1.0 and (p.pie as Vector2).distance_to(casa) > 0.7: p.de = p.pie; p.a = casa + (casa - p.pie) * 0.5; p.k = 0.0
	if p.k < 1.0: p.k = minf(1.0, p.k + dt * 2.6); p.pie = (p.de as Vector2).lerp(p.a, smoothstep(0.0, 1.0, p.k))
	var a := _al_mundo(RAICES[i]); var f := Vector3(p.pie.x, 0.12 + sin(p.k * PI) * 0.6, p.pie.y); var alto := 1.5 + 0.25 * sin(t * 1.7 + i * 1.3); if not vivo(): alto = 0.4
	var largo := 1.0 - 0.62 * float(p.corto); var hacia := Vector3(f.x - a.x, 0, f.z - a.z).normalized(); var c1 := a + hacia * 1.5 + Vector3(0, alto * 0.75, 0); var c2 := f + Vector3(0, maxf(0.5, a.y * 0.62) * (1.0 if vivo() else 0.3), 0) + hacia * 0.25; _tentaculo(i, a, c1, c2, f, largo, 0.33, 0.12, p.viva, 0)
func _mueve_brazo(i: int, dt: float) -> void:
	var b: Dictionary = brazos[i]; b.t += dt; b.golpe = maxf(0.0, b.golpe - dt * 4.0); var T: IsoVTomero = j.tomero; var meta := _suelto(i); var vel := 5.0; var a := Vector3(b.a.x, 0.25, b.a.y)
	match b.modo:
		"amaga": meta = Vector3(pos.x, 0, pos.y).lerp(a, 0.5) + Vector3(0, 4.6 if modo == "golpe" else 3.0, 0) + Vector3(randf_range(-0.05, 0.05), 0, 0); vel = 9.0
		"cae": meta = a; vel = 45.0
		"va": meta = a + Vector3(0, 0.95 if _de_la_cintura else 0.0, 0); vel = 17.0
		"clavado": meta = a; vel = 20.0
		"arrastra", "alza": meta = T.position + Vector3(0, 0.15 if b.modo == "arrastra" else 1.0, 0); vel = 60.0
		"cortado": b.largo = move_toward(b.largo, 0.35, dt * 3.0); if b.t > IsoVAjustes.ENTE.brazo_crece and vivo(): b.modo = "suelto"; b.vida = IsoVAjustes.ENTE.brazo
	if b.modo != "cortado": b.largo = move_toward(b.largo, 1.0, dt * 1.2)
	if not vivo(): meta = Vector3(pos.x + 2.5, 0.3, pos.y + i - 1.0)
	b.p = (b.p as Vector3).move_toward(meta, vel * dt); var r := _al_mundo(HOMBROS[i]); var d: Vector3 = b.p - r; var sube := clampf(2.2 - d.length() * 0.18, 0.4, 2.0) if vivo() else 0.2; var onda := Vector3(0, 0, 0.35 * sin(t * 2.2 + i * 2.0)); _tentaculo(6 + i, r, r + d * 0.3 + Vector3(0, sube, 0) + onda, r + d * 0.72 + Vector3(0, sube * 0.7, 0) - onda, b.p, b.largo, 0.24, 0.12, b.modo != "cortado", 1 if b.modo in ["amaga", "va", "cae"] else 0)
## Un tentáculo: bolas aplastadas a lo largo de una curva, y la garra en la punta.
func _tentaculo(n: int, a: Vector3, b: Vector3, c: Vector3, d: Vector3, largo: float, r0: float, r1: float, punta: bool, abre: int) -> void:
	var antes := a; var paso := a.distance_to(d) * 1.12 * largo / TRAMOS; var o := global_position; var u := Vector3.RIGHT
	for k in TRAMOS:
		var s := (k + 1.0) / TRAMOS * largo; var p := a.bezier_interpolate(b, c, d, s); u = (p - antes).normalized() if p.distance_to(antes) > 0.001 else u; var r := lerpf(r0, r1, pow(s, 0.8)) * (1.0 + 0.06 * sin(k * 1.9 + t * 4.0)); var z := u.cross(Vector3.UP); z = z.normalized() if z.length() > 0.01 else Vector3.FORWARD; var y := z.cross(u)
		_segs.set_instance_transform(n * TRAMOS + k, Transform3D(Basis(u * maxf(r * 1.05, paso * 0.95), y * r, z * r), (p + antes) * 0.5 - o)); antes = p
	var q := _puntas[n]; q.visible = punta; if punta and n >= 6: q.mesh = _malla["pinza_%d" % abre]
	if punta: var z := (-u).cross(Vector3.UP); z = z.normalized() if z.length() > 0.01 else Vector3.FORWARD; var e := r1 / 0.13; q.transform = Transform3D(Basis(-u, z.cross(-u), z).scaled(Vector3.ONE * e), antes + u * 0.1 - o)
