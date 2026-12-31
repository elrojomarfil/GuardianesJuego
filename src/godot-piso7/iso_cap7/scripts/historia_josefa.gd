class_name Iso7HistoriaJosefa
extends Iso6Historia
## Cap. 7, C7-01 a C7-05. Josefa y Espe escapan de la iglesia por Necochea y las encuentran los voluntarios que habían ido con Tomero, en dos autos. Van en el de atrás; frente a la plaza San Martín unos drones atacan al de adelante, Josefa baja a pelear y una luz se la lleva. Espe sigue con ellos.
## El encuentro, la pelea, que desaparezca y que Espe se salve son de Cris (2026-12-31). Los diálogos, el sol en el vidrio y la linterna en el asfalto son propuesta.
## va: 0 en la calle, 1 llegan los autos, 2 andando, 3 el ataque, 4 la pelea, 5 la luz, 6 se van.

const HAY := [["poseido", Vector2(-55, -124.5)], ["mujer", Vector2(-41, -119.5)], ["gordo", Vector2(-27, -125)]]
const DETRAS := [["poseido", Vector2(-73.5, -134)], ["mujer", Vector2(-72.4, -134.6)], ["poseido", Vector2(-74.6, -134.4)]] ## los que salen atrás de ellas por la puerta del costado
const PARAN := Vector2(11.5, -124.0) ## dónde frena el de adelante, antes de la esquina
const ATACAN := Vector2(1.3, -45.0) ## dónde queda, frente a la plaza
const A_LA_ESQUINA := -9.0 ## la x de Necochea en que aparecen las luces
const PUERTAS := {"voluntaria": [0, Vector2(0.1, 1.35)], "chofer": [0, Vector2(0.3, -1.35)], "pibe": [1, Vector2(-0.6, 1.35)], "soldado": [1, Vector2(0.3, 1.35)]} ## por dónde sube y baja cada uno: qué auto, a lo largo y de qué lado
const PELEAN := {"voluntaria": Vector2(2.6, 2.2), "chofer": Vector2(0.8, -2.4), "pibe": Vector2(-3.4, -2.2), "soldado": Vector2(-3.2, 2.4)} ## alrededor del auto de adelante
var autos: Iso7Autos
var ellos := {}
var linterna: Node3D
var _tanda := 0
var _espera_ := 0.0
var _apaga := 0.0 ## 0 a 1: lo que se apagó todo alrededor de la luz
var _haz: MeshInstance3D
var _haz_luz: SpotLight3D
var _haz_mat: ShaderMaterial
var _nave: Iso7Dron
var _borra: ShaderMaterial
var _luz_t := -1.0
var _mano: OmniLight3D
var _titila := 0.0

func arma(juego: Node) -> void:
	super(juego); _espe(); autos = Iso7Autos.new(j); for q in PUERTAS: var c := Iso7Gente.new(); j.vp.add_child(c); c.pone(j, q, Vector2(9000, 9000)); amigos.append(c); ellos[q] = c; c.visible = false
	linterna = Node3D.new(); j.vp.add_child(linterna); var m := MeshInstance3D.new(); var b := CylinderMesh.new(); b.top_radius = 0.05; b.bottom_radius = 0.035; b.height = 0.26; b.radial_segments = 6; m.mesh = b; var k := StandardMaterial3D.new(); k.albedo_color = Color("7a2420"); m.material_override = k; m.rotation_degrees.z = -90; linterna.add_child(m)
	var f := SpotLight3D.new(); f.light_color = Color("ffdf9c"); f.light_energy = 11.0; f.spot_range = 7.5; f.spot_angle = 26.0; f.spot_attenuation = 0.7; f.position = Vector3(0.1, 0.16, 0); f.rotation_degrees = Vector3(-7, -90, 0); linterna.add_child(f); var o := OmniLight3D.new(); o.light_color = Color("ffdf9c"); o.light_energy = 1.2; o.omni_range = 1.6; o.position = Vector3(0.22, 0.12, 0); linterna.add_child(o)
	_haz = MeshInstance3D.new(); var c2 := CylinderMesh.new(); c2.top_radius = 0.45; c2.bottom_radius = 1.25; c2.height = 1.0; c2.cap_top = false; c2.cap_bottom = false; c2.radial_segments = 24; _haz.mesh = c2; _haz_mat = ShaderMaterial.new(); _haz_mat.shader = load("res://iso_cap7/shaders/haz.gdshader"); _haz.material_override = _haz_mat; _haz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; j.vp.add_child(_haz)
	_haz_luz = SpotLight3D.new(); _haz_luz.light_color = Color("bfe2ff"); _haz_luz.spot_range = 14.0; _haz_luz.spot_angle = 13.0; _haz_luz.spot_attenuation = 0.3; _haz_luz.rotation_degrees.x = -90; j.vp.add_child(_haz_luz)
	_borra = ShaderMaterial.new(); _borra.shader = load("res://iso_cap7/shaders/se_la_lleva.gdshader"); _mano = OmniLight3D.new(); _mano.light_color = Color("ffdf9c"); _mano.omni_range = 5.0; j.vp.add_child(_mano); _limpia()
func _limpia() -> void:
	linterna.visible = false; _haz.visible = false; _haz_luz.visible = false; _mano.visible = false; _luz_t = -1.0; _apaga = 0.0; _titila = 0.0; j.josefa.visible = true; for m in j.josefa.mallas: m.material_override = Iso6Cuerpo._mat
	if is_instance_valid(_nave): _nave.queue_free()
	_nave = null; if j.vidrio: j.vidrio.cierra()

func desde(cual: int) -> Dictionary:
	var g := {"pos": j.mundo.saca(j.mundo.lugar2("costado") + Vector2(0, 2.0), 0.35), "mira": Vector2(1, 0), "va": cual, "hechos": {}, "muertos": {}, "lleva": {"pistola": false, "con_revolver": true, "cargada": 0, "balas": 0, "tambor": Iso6Ajustes.TAMBOR, "balas38": Iso6Ajustes.MINIMAS38, "botiquin": 1}}
	if cual == 4: g.pos = Vector2(-1.6, -55.0); g.mira = Vector2(0, 1); g.hechos = {"c7Voluntaria": true, "c7Baja": true}; g.lleva.balas38 += Iso7Ajustes.CAJA38
	return g
func acomoda(donde: int) -> void:
	super(donde); _limpia(); autos.guarda(); j.lluvia.cuanta = 0.0; _tanda = 0; _espera_ = 0.0
	for q in ellos: ellos[q].visible = false; ellos[q].sigue = false; ellos[q].planta(Vector2(9000, 9000))
	if donde == 0:
		_con_espe(); for i in HAY.size(): if not j._muertos.has(i): j.nuevo(HAY[i][0], HAY[i][1], "calle", i)
	else:
		espe.visible = false; espe.sigue = false; autos.pone(0, autos.en(ATACAN)); autos.pone(1, autos.en(ATACAN) - Iso7Ajustes.AUTO_ENTRE); _roto(); _bajan_a_pelear(true); _espera_ = 1.2; j.despues(0.6, func(): j.hud.cartel("LOS DRONES"))
	_luz_del_dia(0.0); if donde == 0: j.despues(5.6 if j._negro > 0.5 and not _hecho("primera") else 0.7, func(): if va == 0: j.hud.cartel("CALLE NECOCHEA"))
func sale() -> void: super(); autos.guarda()

func _luz_del_dia(_dt: float) -> void:
	var h: Dictionary = Iso6Ajustes.NOCHE_LUZ; var D: Dictionary = Iso6HistoriaEspana.DE_DIA; var n := Iso7Ajustes.ALBA; var M: Iso6Mundo = j.mundo; var k := 1.0 - 0.62 * _apaga; M.sol.light_color = h.sol.lerp(D.sol, n); M.sol.light_energy = lerpf(h.fuerza, 0.82, n) * k; M.ambiente.ambient_light_color = h.sombra.lerp(D.sombra, n); M.ambiente.ambient_light_energy = lerpf(h.sombra_fuerza, 0.84, n) * k
	M.faroles = (1.0 - 0.75 * n) * (1.0 - _apaga); M.final.set_shader_parameter("color_sol", h.aire.lerp(D.aire, n) * k); M.final.set_shader_parameter("color_bruma", h.bruma.lerp(D.bruma, n) * k)
func lugares() -> Array: return []
func amigos_vivos() -> Array: return ellos.values()

func avanza(dt: float) -> void:
	super(dt); autos.avanza(dt); _luz_del_dia(dt); _con_luz(dt); _se_rompio(dt); if j._muerto > 0.0 or j.acaba > 0.0: return
	var T: Iso6Josefa = j.josefa; j.son.musica({0: "res://musica/miedo.mp3", 1: "res://musica/encuentro.mp3", 2: "res://musica/encuentro.mp3", 3: "", 4: "res://musica/horda.mp3"}.get(va, ""), 0.32)
	match va:
		0:
			if quieta(): return
			if not _hecho("primera"): j._hechos.primera = true; j.hud.ayuda("Palanca izquierda: caminar. Sostené TIRAR para apuntar y soltá para disparar." if j.controles.dedos else "WASD: caminar. SHIFT: correr. Clic derecho: apuntar. Clic: tirar, o golpear si no apunta. ESPACIO: empujar.", 8.0)
			if not _hecho("detras") and _t > 6.0 or T.pos.x > -64.0 and not _hecho("detras"): _salen_atras()
			_esperala(); if T.pos.x > A_LA_ESQUINA: _llegan()
		1: _frenan(dt)
		2: _andan()
		4: _pelea(dt)
## Los que las venían corriendo adentro salen por la misma puerta.
func _salen_atras() -> void:
	j._hechos.detras = true; j.son.toca("portazos", 0.7, DETRAS[0][1]); for i in DETRAS.size(): j.nuevo(DETRAS[i][0], DETRAS[i][1], "detras", "d%d" % i).viene()

# ---------- C7-01, los voluntarios ----------
func _llegan() -> void:
	va = 1; _t = 0.0; _para(); _quieta = false; _escena = true; var s := autos.en(PARAN); autos.pone(0, s - 44.0, s); autos.pone(1, s - 44.0 - Iso7Ajustes.AUTO_ENTRE, s - Iso7Ajustes.AUTO_ENTRE)
	guia = j.mundo.saca(Vector2(4.4, -122.4), 0.4); apurada = true; mira_a = Vector3(10.0, 0.8, -122.5); j.despues(1.0, func(): j.son.toca("respira", 0.4))
func _frenan(_dt: float) -> void:
	if j.josefa.pos.distance_to(Vector2(4.4, -122.4)) < 0.8: guia = null; if not j.hud.hablando(): j.josefa.mira = Vector2(1, -0.12).normalized()
	if _hecho("bajaron") or not autos.parado(0) or autos.l[0].s < autos.en(PARAN) - 1.0 or _t < 3.0: return
	j._hechos.bajaron = true; espe.sigue = false; espe.anda(j.mundo.saca(Vector2(3.5, -121.0), 0.3), func(): espe.mira = Vector2(1, -0.2).normalized())
	_baja("soldado", func(c): c.anda(j.mundo.saca(Vector2(7.6, -119.6), 0.3), func(): c.mira = Vector2(-1, 0.05); _limpian(c)))
	j.despues(0.8, func(): _baja("voluntaria", func(c): c.anda(j.mundo.saca(Vector2(6.0, -122.0), 0.3), func(): c.mira = Vector2(-1, 0.1).normalized())))
	j.despues(1.2, func(): _baja("chofer", func(c): c.mira = Vector2(-1, 0.3).normalized())); _cuando(func(): return ellos.voluntaria.visible and ellos.voluntaria.quieto() and guia == null and j.poseidos.all(func(z): return not z.vivo() or z.pos.distance_to(j.josefa.pos) > 15.0), _se_encuentran, 9.0)
func _baja(q: String, luego: Callable) -> void: var c: Iso7Gente = ellos[q]; c.visible = true; c.apura = 2.6; c.planta(j.mundo.saca(autos.al_lado(PUERTAS[q][0], PUERTAS[q][1]), 0.3), autos.mira(0)); c.armado(true); j.son.toca("puerta-abre", 0.5, c.pos); luego.call(c)
## El soldado voltea a los que venían atrás de ellas.
func _limpian(c: Iso7Gente) -> void:
	var l: Array = j.poseidos.filter(func(z): return z.vivo() and z.pos.distance_to(c.pos) < 30.0 and z.pos.distance_to(j.josefa.pos) < 24.0 and not z.estado == "quieto"); l.sort_custom(func(a, b): return a.pos.distance_to(c.pos) < b.pos.distance_to(c.pos)); c.hace = "apunta"
	if l.is_empty() or va != 1: return
	c.fal(l[0], 9.0); j.despues(0.55, func(): if va == 1 and not j.hud.hablando(): _limpian(c))
func _cuando(que: Callable, luego: Callable, tope: float) -> void: var v := va; j.despues(0.15, func(): if va == v: if que.call() or tope <= 0.0: luego.call() else: _cuando(que, luego, tope - 0.15))
func _se_encuentran() -> void:
	guia = null; for z in j.poseidos: if z.vivo() and z.pos.distance_to(j.josefa.pos) < 26.0 and z.estado != "quieto": z.estado = "quieto"; z._calma()
	var v: Iso7Gente = ellos.voluntaria; j.josefa.mira = (v.pos - j.josefa.pos).normalized(); espe.mira = (v.pos - espe.pos).normalized(); v.mira = (espe.pos - v.pos).normalized(); v.hace = "habla"; ellos.soldado.hace = "quieto"; mira_a = Vector3(5.6, 0.9, -121.6); j.dice("c7Voluntaria", false); j.al_callar(_suben)
## Cada uno a su puerta. Espe y Josefa, al de atrás.
func _suben() -> void:
	ellos.voluntaria.hace = "quieto"; for q in ellos: if ellos[q].visible: _al_auto(ellos[q], PUERTAS[q][0], PUERTAS[q][1], {"voluntaria": 0.9, "chofer": 0.2, "soldado": 1.4}.get(q, 0.0))
	_al_auto(espe, 1, Vector2(-0.6, 1.45), 0.3); var p := autos.al_lado(1, Vector2(-0.9, 1.6)); j.despues(0.5, func(): if va == 1: guia = j.mundo.saca(p, 0.3))
	_cuando(func(): return not espe.visible and j.josefa.pos.distance_to(p) < 0.9 and ellos.values().all(func(c): return not c.visible), _arrancan, 12.0)
func _al_auto(c: Iso6Companero, i: int, q: Vector2, tarda: float) -> void: var p := autos.al_lado(i, q); j.despues(tarda, func(): c.apura = 2.0; c.sigue = false; c.anda(j.mundo.saca(p, 0.25), func(): c.visible = false; j.son.toca("puerta-cierra", 0.5, c.pos, 0.35)); j.despues(7.0, func(): if c.visible and va in [1, 6]: c.visible = false))
func _arrancan() -> void:
	guia = null; for c in ellos.values() + [espe]: c.visible = false
	j.josefa.visible = false; j.son.toca("puerta-cierra", 0.55); va = 2; _t = 0.0; var s := autos.en(ATACAN); autos.va(0, s); j.despues(0.6, func(): if va == 2: autos.va(1, s - Iso7Ajustes.AUTO_ENTRE))

# ---------- C7-02, el auto de atrás ----------
func _andan() -> void:
	var p := autos.pos(1); mira_a = Vector3(p.x, 0.8, p.y) + Vector3(autos.mira(1).x, 0, autos.mira(1).y) * 3.0; j.josefa.pos = p
	if _t > 3.6 and not _hecho("sol"): j._hechos.sol = true; j.vidrio.abre(_los_drones)
	elif _hecho("sol") and j.vidrio.t > 1.2 and j.vidrio.t < 1.4: for i in 2: autos.pone(i, autos.en(Vector2(1.3, -79)) - i * Iso7Ajustes.AUTO_ENTRE, 999.0); autos.l[i].v = 0.0; autos.l[i].meta = autos.l[i].s; autos.estorba(i, false) # mientras se mira el vidrio esperan más adelante, para no llegar antes

# ---------- C7-03, los drones ----------
func _los_drones() -> void:
	va = 3; _t = 0.0; var s := autos.en(ATACAN); for i in 2: autos.va(i, s - i * Iso7Ajustes.AUTO_ENTRE); autos.l[i].v = Iso7Ajustes.AUTO_VEL
	mira_a = Vector3(0.8, 1.2, -48.5); j.foco = mira_a; j.son.toca("dron", 0.6)
	for i in 2: var d := _dron(Vector2(9.0 + i * 3.0, -40.0 + i * 5.0)); d.set_meta("va", Vector2(1.8 - i * 3.4, -43.4 + i * 1.2)); d.estado = "quieto"; d.alto = 9.0 + i * 2.0; _escolta(d, 0.0)
	j.despues(3.0, _le_dan); j.despues(3.5, _le_dan); j.despues(3.9, func(): _le_dan(); _roto())
	_cuando(func(): return autos.parado(0) and autos.parado(1) and _t > 6.2, func(): j.dice("c7Baja", false); j.al_callar(_josefa_baja), 9.0)
func _escolta(d: Iso7Dron, t: float) -> void:
	if va != 3 or not is_instance_valid(d): return
	var a: Vector2 = d.get_meta("va"); d.pos = d.pos.lerp(a, 0.045); d.alto = lerpf(d.alto, 3.4, 0.04); d.foco = d.foco.lerp(autos.pos(0), 0.2); d._rojo = clampf(t - 1.6, 0.0, 1.0); j.despues(0.033, _escolta.bind(d, t + 0.033))
func _le_dan() -> void:
	if va != 3: return
	for z in j.poseidos: if z is Iso7Dron: z.foco = autos.pos(0) + autos.mira(0) * randf_range(0.6, 1.6); z.blanco = j.josefa; z._rayo()
	j.sacude(4.0); j.son.toca("choque", 0.7, autos.pos(0)); j.son.toca("vidrio", 0.6, autos.pos(0))
func _roto() -> void:
	var a: Dictionary = autos.l[0]; a.ladeo = 0.16; a.tope = 2.4; autos._acomoda(a); if a.v < 0.05: autos.estorba(0, true)
	_titila = 1.0
## El auto que quedó: las luces se van apagando, y echa humo.
func _se_rompio(dt: float) -> void:
	if _titila <= 0.0: return
	var a: Dictionary = autos.l[0]; var f := 1.0 if va < 4 and _t < 6.0 else 0.35; a.faros.light_energy = 14.0 * f * (0.25 if fmod(j.mundo.reloj * 0.9, 1.0) > 0.7 or sin(j.mundo.reloj * 37.0) > 0.6 else 1.0); a.luz.light_energy = 1.4 * f
	if randf() < dt * 7.0: var p := autos.al_lado(0, Vector2(1.5, randf_range(-0.5, 0.5))); j.chispas.salta(Vector3(p.x, 1.1, p.y), 1, Color(0.42, 0.44, 0.5), 0.8, Vector3.UP, 1.3, 1.9, -0.7); if randf() < 0.16: j.chispas.salta(Vector3(p.x, 1.0, p.y), 5, Color("ffc070"), 2.4, Vector3.UP, 0.4, 1.2)
func _dron(p: Vector2) -> Iso7Dron: var d := Iso7Dron.new(); j.vp.add_child(d); d.pone(j, "dron", p, "drones"); j.poseidos.append(d); return d
func _josefa_baja() -> void:
	j.josefa.visible = true; var p: Vector2 = j.mundo.saca(autos.al_lado(1, Vector2(-0.6, 1.5)), 0.3); j.josefa.pos = p; j.josefa.position = Vector3(p.x, j.mundo.piso(p.x, p.y), p.y); j.josefa.mira = Vector2(0, 1); j.son.toca("puerta-abre", 0.6); j.josefa.balas38 += Iso7Ajustes.CAJA38; va = 4; mira_a = null; _escena = false; _quieta = false; _bajan_a_pelear(false); j.guarda(4); j.hud.cartel("%d BALAS DEL .38" % Iso7Ajustes.CAJA38)
	for z in j.poseidos: if z is Iso7Dron: z.estado = "ronda"; z.t = 0.0
	_tanda = 1; _espera_ = 0.0
func _bajan_a_pelear(ya: bool) -> void:
	for q in PELEAN:
		var c: Iso7Gente = ellos[q]; var a: Vector2 = j.mundo.saca(autos.al_lado(0, PELEAN[q]), 0.35); c.visible = true; c.armado(true); c.pelea = true; c.planta(a if ya else j.mundo.saca(autos.al_lado(PUERTAS[q][0], PUERTAS[q][1]), 0.3), Vector2(0, 1)); c.sigue = true; c.hasta = a; c.lugar = Vector2.ZERO
func _pelea(dt: float) -> void:
	var vivos: int = j.poseidos.filter(func(z): return z is Iso7Dron and z.vivo()).size(); if vivos > 0: _espera_ = 1.6 if _tanda < Iso7Ajustes.TANDAS.size() else 2.4; return
	_espera_ -= dt; if _espera_ > 0.0: return
	if _tanda < Iso7Ajustes.TANDAS.size():
		for i in Iso7Ajustes.TANDAS[_tanda]: _dron(Vector2(14.0 - i * 9.0, -58.0 + i * 11.0))
		_tanda += 1; j.son.toca("dron-ve", 0.6)
	elif not j.hud.hablando(): _la_luz()

# ---------- C7-04, la luz ----------
func _la_luz() -> void:
	va = 5; _t = 0.0; _para(); _quieta = false; _escena = true; _luz_t = 0.0; var p: Vector2 = j.josefa.pos; j.josefa.v = Vector2.ZERO; j.son.para("dron"); mira_a = Vector3(p.x, 1.6, p.y)
	for q in ellos: ellos[q].sigue = false; ellos[q].hasta = null; ellos[q].hace = "quieto"; ellos[q].mira = (p - ellos[q].pos).normalized()
	for z in j.poseidos.duplicate(): if z is Iso7Dron and z.pos.distance_to(p) < 3.2: j.poseidos.erase(z); z.queue_free() # para que se vea la linterna en el asfalto
	_nave = _dron(p); j.poseidos.erase(_nave); _nave.estado = "quieto"; _nave._cuerpo.scale = Vector3.ONE * 1.25; _nave.alto = 22.0; _nave._luz.visible = false; linterna.position = Vector3(p.x + 0.55, j.mundo.piso(p.x, p.y) + 0.06, p.y + 0.35); linterna.rotation.y = 0.5
	j.despues(0.5, func(): j.son.toca("dron-ve", 0.9, null, -0.35)); j.despues(Iso7Ajustes.LUZ_BAJA + 0.5, func(): j.josefa.hacer("susto", 60.0); j.son.toca("golpe", 0.35); linterna.visible = true)
func _con_luz(dt: float) -> void:
	if _luz_t < 0.0: return
	_luz_t += dt; var T: Iso6Josefa = j.josefa; var A := Iso7Ajustes; var lleva := (_luz_t - A.LUZ_BAJA - 1.6) / A.LUZ_TARDA; var sube := maxf(0.0, _luz_t - A.LUZ_BAJA - 2.4 - A.LUZ_TARDA); var y0 := T.position.y; var p := T.pos
	_nave.pos = p; _nave.foco = p; _nave.alto = lerpf(22.0, 7.4, smoothstep(0.0, 1.0, _luz_t / A.LUZ_BAJA)) + sube * sube * 9.0; _nave._f += dt; _nave._acomoda(dt); _nave._cuerpo.rotation = Vector3(0, _luz_t * 0.25, 0)
	var f := smoothstep(A.LUZ_BAJA - 0.6, A.LUZ_BAJA, _luz_t) * smoothstep(0.7, 0.0, sube); f *= 0.94 + 0.06 * sin(_luz_t * 31.0); _apaga = move_toward(_apaga, 1.0 if sube <= 0.0 else 0.25, dt * 0.7); var h := _nave.alto - 0.6
	_haz.visible = f > 0.01; _haz_luz.visible = f > 0.01; _haz.position = Vector3(p.x, y0 + h / 2, p.y); _haz.scale.y = h; _haz_mat.set_shader_parameter("fuerza", f * 0.62); _haz_luz.position = Vector3(p.x, y0 + 7.0, p.y); _haz_luz.light_energy = f * 15.0; if f > 0.05: j.son.sigue("estatica", 0.16 * f)
	if lleva > -0.4 and T.mallas[0].material_override != _borra: for m in T.mallas: m.material_override = _borra
	var corte := y0 + lerpf(-0.2, 2.0, clampf(lleva, 0.0, 1.0)); _borra.set_shader_parameter("corte", corte if lleva > 0.0 else -10.0); _borra.set_shader_parameter("claro", clampf(lleva * 2.0 + 1.0, 0.0, 1.0))
	if lleva > 0.0 and lleva < 1.0: j.sacude(0.35); for i in 3: j.chispas.salta(Vector3(p.x + randf_range(-0.28, 0.28), corte, p.y + randf_range(-0.28, 0.28)), 1, Color("d8f0ff"), 1.3, Vector3.UP * 1.6, 0.9, 1.0, -4.0)
	if lleva > 0.45 and not _hecho("c7Luz"): _espe_baja()
	if lleva >= 1.0 and T.visible: T.visible = false; j.son.toca("deshace", 0.5)
	if sube > 2.6: _luz_t = -1.0; _haz.visible = false; _haz_luz.visible = false; _nave.visible = false; _se_van()
	if sube > 0.0: mira_a = Vector3(p.x, lerpf(1.6, 0.8, minf(1.0, sube)), p.y)
func _espe_baja() -> void:
	espe.visible = true; espe.sigue = false; espe.vida = -1; espe.planta(j.mundo.saca(autos.al_lado(1, Vector2(-0.6, 1.4)), 0.25), (j.josefa.pos - autos.pos(1)).normalized()); j.son.toca("puerta-abre", 0.6, espe.pos); espe.apura = 3.2
	j.dice("c7Luz"); var d: Vector2 = (espe.pos - j.josefa.pos).normalized(); espe.anda(j.mundo.saca(j.josefa.pos + d * 1.9, 0.25), func(): espe.mira = -d; espe.hace = "asustada")

# ---------- C7-05, Espe se salva ----------
func _se_van() -> void:
	va = 6; _t = 0.0; var q := Vector2(linterna.position.x, linterna.position.z); var e: Vector2 = (espe.pos - q).normalized(); espe.apura = 1.1
	j.despues(1.0, func(): espe.anda(j.mundo.saca(q + e * 0.45, 0.2), func(): espe.mira = -e; espe.hace = "agacha"; j.despues(1.0, func(): linterna.visible = false; _mano.visible = true; j.son.toca("agarra", 0.5); espe.hace = "quieto"; j.despues(1.2, _los_dos)))); ellos.voluntaria.apura = 1.6; j.despues(2.2, func(): ellos.voluntaria.anda(j.mundo.saca(q + e.rotated(1.2) * 1.5, 0.3), func(): ellos.voluntaria.mira = (espe.pos - ellos.voluntaria.pos).normalized())); ellos.chofer.anda(j.mundo.saca(autos.al_lado(0, Vector2(2.6, -0.6)), 0.3))
func _los_dos() -> void: mira_a = Vector3(espe.pos.x, 0.8, espe.pos.y); j.dice("c7Atras", false); j.al_callar(_todos_atras)
func _todos_atras() -> void:
	_al_auto(espe, 1, Vector2(-0.6, 1.4), 0.2); _al_auto(ellos.voluntaria, 1, Vector2(-0.4, 1.5), 0.7); _al_auto(ellos.soldado, 1, Vector2(0.3, 1.4), 1.0); _al_auto(ellos.chofer, 1, Vector2(0.3, -1.4), 0.2); _al_auto(ellos.pibe, 1, Vector2(-0.6, -1.4), 0.8)
	_cuando(func(): return not espe.visible and ellos.values().all(func(c): return not c.visible), _arranca_uno, 11.0)
func _arranca_uno() -> void: autos.sale(1); _t = 0.0; j.despues(4.6, func(): j.fin())
func a_cuidar() -> Iso6Companero: return super() if va < 2 else null
func _process(_dt: float) -> void:
	if not _mano.visible: return
	if espe.visible: _mano.position = espe.position + Vector3(espe.mira.x * 0.35, 0.75, espe.mira.y * 0.35); _mano.light_energy = 2.4
	else: _mano.position = autos.l[1].n.position + Vector3(0, 1.0, 0); _mano.light_energy = 1.5; _mano.omni_range = 3.0
	if va == 6 and autos.l[1].v > 0.5: mira_a = Vector3(autos.pos(0).x, 0.8, autos.pos(0).y).lerp(autos.l[1].n.position, 0.35)
