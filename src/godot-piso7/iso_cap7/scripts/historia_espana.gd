class_name Iso7HistoriaEspana
extends Iso7HistoriaTomero
## C7-08, la llegada a San Francisco, y C7-10. España 1224: los rodean, suenan las campanas y se van detrás del sonido. Después la puerta de la basílica; y a la salida, por Necochea, ven de lejos la luz que se lleva a Josefa y unos vecinos les abren.
## Que lleguen a la iglesia, que escapen y que se refugien en una casa con otros es de Cris; lo demás, propuesta.
## va: 10 llegan al edificio, 11 la horda, 12 las campanas, 13 frente a la iglesia, 30 salen por el costado, 31 la luz, 32 los rodean, 33 abren, 34 adentro de la casa.

const EDIFICIO := Vector2(-5.6, 86.0)
const VIENEN := [Vector2(-3, 114), Vector2(5, 118), Vector2(3, 60), Vector2(-4, 56), Vector2(9, 100), Vector2(9, 72), Vector2(10, 84), Vector2(-3, 108), Vector2(2, 64)]
const SE_VAN7: Array[Vector2] = [Vector2(1, 48), Vector2(0, 10), Vector2(0, -40)] ## por España, para el lado de la basílica
const HAY13 := [["poseido", Vector2(-9, -146)], ["mujer", Vector2(-14, -155)]]
const DOBLAN := 44.0 ## la z en que doblan: siguen por la otra cuadra y aparecen frente a la iglesia
const LUZ := Vector2(1.3, -52.0) ## donde se lleva a Josefa, visto desde acá
const PUERTA := Vector2(-91.0, -134.46) ## la de los vecinos, en Necochea
const CASA := Rect2(-99.9, -143.6, 11.8, 9.0) ## su casa, pegada a la iglesia
const DE_ATRAS := [Vector2(-60, -123), Vector2(-58, -118), Vector2(-62, -128), Vector2(-94, -114), Vector2(-70, -113), Vector2(-96, -127), Vector2(-66, -131)]
var vecino: Iso7Gente5
var vecina: Iso7Gente5
var otros: Array[Iso7Gente5] = []
var casa: Iso7Casa
var _crece := 0.0
var _tan := 0
var _tan_t := 0.0
var _eran := 1
var _luz_t := -1.0
var _hoja: Node3D
var _zaguan: OmniLight3D

func arma(juego: Node) -> void:
	super(juego); vecino = _uno("padre"); vecina = _uno("madre"); for q in ["rubia", "senora", "muchacho"]: otros.append(_uno(q))
	_puerta()
func _uno(cual: String) -> Iso7Gente5: var c := Iso7Gente5.new(); j.vp.add_child(c); c.pone(j, cual, Vector2(300, 300), Vector2.RIGHT); c.visible = false; amigos.append(c); return c
## La puerta de los vecinos: el marco, una hoja que se abre y la luz del zaguán.
func _puerta() -> void:
	_frente()
	var y: float = j.mundo.piso(PUERTA.x, PUERTA.y + 0.8); var n := Node3D.new(); n.position = Vector3(PUERTA.x, y, PUERTA.y); j.mundo.add_child(n); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var P := Color("c8b89c"); var O := Color("120c0c")
	for q in [[Vector3(-0.68, 1.25, 0), Vector3(0.2, 2.5, 0.22), P], [Vector3(0.68, 1.25, 0), Vector3(0.2, 2.5, 0.22), P], [Vector3(0, 2.6, 0), Vector3(1.7, 0.24, 0.3), P], [Vector3(0, 0.05, 0.12), Vector3(1.4, 0.1, 0.5), P], [Vector3(0, 1.25, -0.03), Vector3(1.2, 2.5, 0.06), O]]: Iso7Adentro.caja(st, Transform3D(Basis.IDENTITY, q[0]), q[1], q[2])
	st.generate_normals(); _malla(n, st.commit()); _hoja = Node3D.new(); _hoja.position = Vector3(-0.58, 0.1, 0.04); n.add_child(_hoja); var s2 := SurfaceTool.new(); s2.begin(Mesh.PRIMITIVE_TRIANGLES)
	Iso7Adentro.caja(s2, Transform3D(Basis.IDENTITY, Vector3(0.58, 1.17, 0)), Vector3(1.16, 2.34, 0.07), Color("5a3422")); for y0 in [0.62, 1.72]: Iso7Adentro.caja(s2, Transform3D(Basis.IDENTITY, Vector3(0.58, y0, 0.04)), Vector3(0.8, 0.8, 0.03), Color("6e4430"))
	Iso7Adentro.caja(s2, Transform3D(Basis.IDENTITY, Vector3(1.04, 1.12, 0.06)), Vector3(0.07, 0.07, 0.07), Color("d8b058")); s2.generate_normals(); _malla(_hoja, s2.commit()); _zaguan = OmniLight3D.new(); _zaguan.light_color = Color("ffc070"); _zaguan.omni_range = 5.5; _zaguan.position = Vector3(0, 1.6, 0.6); _zaguan.light_energy = 0.0; n.add_child(_zaguan)
func _frente() -> void:
	var y: float = j.mundo.piso(PUERTA.x, PUERTA.y + 0.8); var m := CASA.get_center(); j.mundo._suma({"c": m, "m": CASA.size / 2, "r": 0.0, "x": Vector2.RIGHT, "y": Vector2.DOWN, "alto": 4.8, "tipo": "casa"})
	_plano("vecinos-frente", Vector2(CASA.size.x, 4.8), Vector3(m.x, y + 2.4, CASA.end.y), Vector3.ZERO); _plano("vecinos-techo", CASA.size, Vector3(m.x, y + 4.3, m.y), Vector3(-90, 0, 0))
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); for q in [[Vector3(m.x, 4.84, CASA.end.y - 0.12), Vector3(CASA.size.x, 0.16, 0.44)], [Vector3(CASA.position.x + 0.12, 4.5, m.y), Vector3(0.24, 0.5, CASA.size.y)], [Vector3(CASA.end.x - 0.12, 2.35, m.y), Vector3(0.24, 4.7, CASA.size.y)]]: Iso7Adentro.caja(st, Transform3D(Basis.IDENTITY, q[0] + Vector3(0, y, 0)), q[1], Color("bca888"))
	st.generate_normals(); _malla(j.mundo, st.commit())
func _plano(cual: String, t: Vector2, p: Vector3, giro: Vector3) -> void: var n := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = t; n.mesh = q; n.position = p; n.rotation_degrees = giro; var k := StandardMaterial3D.new(); k.albedo_texture = load("res://iso_cap7/arte/%s.png" % cual); k.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST; k.roughness = 1.0; k.metallic_specular = 0.0; k.cull_mode = BaseMaterial3D.CULL_DISABLED; n.material_override = k; j.mundo.add_child(n)
## Se abre la puerta y la luz les da de frente: los que están encima reculan y queda un hueco para entrar.
func _los_encandila() -> void: for z in j.poseidos: if z.vivo() and not z.manso() and z.pos.distance_to(PUERTA) < 11.0: z.suelta((z.pos - PUERTA).normalized())
func _malla(p: Node3D, m: Mesh) -> void: var n := MeshInstance3D.new(); n.mesh = m; n.material_override = Iso5Cuerpo._mat; n.set_instance_shader_parameter("tinte", Color.WHITE); n.set_instance_shader_parameter("golpe", 0.0); p.add_child(n)

func desde(cual: int) -> Dictionary:
	var g := a_quien_da(18, 24); g.va = cual; g.pos = {10: Vector2(3.0, 116.0), 13: Vector2(2.5, -168.0)}.get(cual, j.mundo.lugar2("costado") + Vector2(0, 1.6)); for q in ["primera", "perro", "c7Lento", "c5Perro", "rodeado", "grune"]: g.hechos[q] = true
	return g
func acomoda(donde: int) -> void:
	_de_nuevo(donde, Vector2(0, -1) if donde < 13 else Vector2(0, 1)); _crece = 0.0; _tan = 0; _luz_t = -1.0; _hoja.rotation.y = 0.0; _zaguan.light_energy = 0.0; j.lluvia.cuanta = 0.0; for o in amigos: if o != clara: o.visible = false; o.sigue = false
	_amanece({10: 0.0, 11: 0.0, 12: 0.12, 13: 0.38}.get(donde, 0.5)); if casa: casa.visible = false
	match donde:
		10: j.despues(0.8, func(): if va == 10: j.hud.cartel("AV. ESPAÑA"))
		11: j.tomero.cartuchos = maxi(j.tomero.cartuchos, 16); j.tomero.balas = maxi(j.tomero.balas, 18); _cuida(true); j.hud.cartel("LOS RODEAN")
		12: j.hud.cartel("SEGUÍ LAS CAMPANAS")
		13: for q in HAY13: j.nuevo(q[0], q[1], "puerta"); j.despues(0.8, func(): if va == 13: j.hud.cartel("SAN FRANCISCO"))
		30: clara.tope = Iso7Ajustes.CLARA_ESCAPA; j.despues(0.6, _la_luz_lejos)
		32: clara.tope = Iso7Ajustes.CLARA_ESCAPA; _los_corren()
func sale() -> void: super(); _cuida(false)
func _cuida(si: bool) -> void: j.tomero.minimo = 1 if si else 0; clara.minimo = 1 if si else 0

func lugares() -> Array:
	if quieta(): return []
	match va:
		10, 12: return [[j.mundo.lugar("servicio"), 2.0, "ENTRAR", func(): j.son.toca("puerta-cerrada", 0.7)]] if va == 12 else []
		13: return [[j.mundo.lugar_en(j.mundo.lugar2("puerta")) + Vector3(0, 1.1, 0), 4.4, "ENTRAR", _a_la_iglesia]]
		33: return [[j.mundo.lugar_en(PUERTA) + Vector3(0, 1.2, 0.3), 2.2, "ENTRAR", _adentro]]
	return []

func avanza(dt: float) -> void:
	_t += dt; _pasea(dt); _con_la_luz(dt); if _zaguan.light_energy > 0.0 or va == 33: _hoja.rotation.y = lerpf(_hoja.rotation.y, 1.75 if va == 33 else 0.0, minf(1.0, dt * 4.0)); _zaguan.light_energy = move_toward(_zaguan.light_energy, 2.6 if va == 33 else 0.0, dt * 5.0)
	if j._muerto > 0.0 or j.acaba > 0.0: return
	_musica({11: "horda", 12: "horda" if _tan < Iso5Ajustes.CAMPANADAS else "miedo", 13: "miedo", 30: "encuentro", 31: "encuentro", 32: "encuentro", 33: "encuentro"}.get(va, "miedo"), 0.34); if va == 12: j.son.baja_musica(0.13); _campanadas(dt)
	if quieta(): return
	var T: Iso5Tomero = j.tomero; var H: Dictionary = j._hechos
	match va:
		10: _esperala(dt); if T.pos.distance_to(EDIFICIO) < 9.0 or T.pos.y < 82.0: _es_aca()
		11: _horda(dt)
		12: 
			if not H.has("c7Campanas"): return
			_esperala(dt); if T.pos.y < DOBLAN and clara.pos.distance_to(T.pos) < 11.0 and T.estado == "libre": _para(); j.funde(func(): j.a_otra_parte(13))
		13:
			_esperala(dt); if not H.has("avisa13") and T.pos.y > -161.0 and j.perro.modo == "sigue": H.avisa13 = true; _avisa(j.mundo.lugar2("puerta"))
		32: _aguantan(dt)

# ---------- C7-08, el quinto ----------
func _es_aca() -> void:
	_para(); clara.mira = Vector2(-1, -0.1).normalized(); j.dice("c7Quinto", false); j.al_callar(func():
		_avisa(j.tomero.pos + Vector2(1, 8), func(): _quieta = false; va = 11; _t = 0.0; _cuida(true); j.guarda(11); j.hud.cartel("LOS RODEAN")))
func _horda(dt: float) -> void:
	var A := Iso7Ajustes; var T: Iso5Tomero = j.tomero; var l := _vivos(32.0); _crece = minf(1.0, _crece + dt / A.HORDA_CRECE); _falta -= dt; if _falta <= 0.0 and l.size() < roundi(lerpf(A.HORDA_HAY.x, A.HORDA_HAY.y, _crece)): _falta = lerpf(A.HORDA_CADA.x, A.HORDA_CADA.y, _crece) * randf_range(0.8, 1.2); _llega_de(VIENEN, _crece * 0.6)
	var mal: bool = T.vida <= 2 or clara.vida <= 1 or l.filter(func(z): return z.pos.distance_to(T.pos) < 5.0).size() >= 6 or T.balas + T.cartuchos + T.cargada <= 0
	if _t > A.HORDA_DURA.y or mal and _t > A.HORDA_DURA.x: va = 12; _t = 0.0; _tan = 0; _tan_t = 0.6; _eran = maxi(1, _vivos(40.0).size())
## Las toca Josefa, en el Cap. 6. Con la primera levantan la cabeza; con las otras se van yendo, el que lo tiene agarrado al final.
func _campanadas(dt: float) -> void:
	if j._hechos.has("c7Campanas"):
		_tan_t -= dt; if _tan_t <= 0.0 and _tan < 14: _tan += 1; _tan_t = 3.2; j.son.toca("campana", 0.42)
		return
	if _tan >= Iso5Ajustes.CAMPANADAS and _vivos(24.0).is_empty() and j.tomero.estado == "libre": _se_fueron(); return
	_tan_t -= dt; if _tan_t > 0.0: return
	_tan += 1; _tan_t = 2.4; j.son.toca("campana", minf(0.8, 0.38 + 0.06 * minf(_tan, 8.0))); var l := _vivos(60.0); var norte := Vector2(-20, -150)
	if _tan == 1:
		for z in l: if z.estado != "agarra": z.escucha(norte)
		return
	var se: Array = Iso5Ajustes.ASEDIO_SE_VAN; var pueden := roundi(_eran * (1.0 - float(se[mini(_tan, se.size()) - 1]))); var apego := func(z: Iso5Poseido) -> float: return z.pos.distance_to(j.tomero.pos) - (100.0 if z.estado == "agarra" else 0.0)
	l.sort_custom(func(a, b): return apego.call(a) > apego.call(b)); for i in maxi(0, l.size() - pueden): l[i].escucha(norte, SE_VAN7, randf_range(0.2, 1.0))
	for z in l: if not z.sale and z.estado == "busca" and _tan > 2 and randf() < 0.5: z.escucha(norte)
func _se_fueron() -> void: j._hechos.c7Campanas = true; _cuida(false); _para(); clara.mira = Vector2(0, -1); j.dice("c7Campanas", false); j.al_callar(func(): _quieta = false; j.guarda(12); j.hud.cartel("SEGUÍ LAS CAMPANAS"))
func _process(_dt: float) -> void:
	if j == null or j.pausado or j.parte != "espana": return
	for z in j.poseidos.duplicate(): if z.sale and z.vivo() and z.pos.distance_to(j.tomero.pos) > 30.0: j.poseidos.erase(z); z.queue_free()
	if va == 12 and j._hechos.has("c7Campanas") and j._negro < 0.5: _amanece(lerpf(0.0, 0.3, clampf((90.0 - j.tomero.pos.y) / 50.0, 0.0, 1.0)))

# ---------- C7-09, la puerta ----------
func _a_la_iglesia() -> void: _para(); j.son.toca("madera", 0.6); j.funde(func(): j.a_otra_parte(20))

# ---------- la luz, de lejos ----------
func _la_luz_lejos() -> void:
	if va != 30: return
	va = 31; _para(); guia = j.mundo.saca(j.tomero.pos + Vector2(1.6, 3.4), 0.3); clara.sigue = false; clara.anda(j.mundo.saca(j.tomero.pos + Vector2(-0.4, 3.8), 0.3)); j.despues(2.6, func(): guia = null; _luz_t = 0.0; j.son.toca("dron-ve", 0.45, null, -0.35)); j.despues(9.6, func(): clara.sigue = true; _amanece(0.5); mira_a = null; _quieta = false; va = 32; _t = 0.0; _los_corren(); j.guarda(32))
## Sale de atrás de los edificios, para el lado de la plaza: no se ve qué es, se ve lo que alumbra. Sube, las sombras se acortan, y se apaga.
func _con_la_luz(dt: float) -> void:
	if _luz_t < 0.0: return
	_luz_t += dt; var f := smoothstep(0.0, 0.9, _luz_t) * smoothstep(5.6, 5.0, _luz_t) * (0.93 + 0.07 * sin(_luz_t * 27.0)); var sube := smoothstep(2.6, 5.4, _luz_t); var M: Iso5Mundo = j.mundo; _amanece(0.5); M.sol.light_color = M.sol.light_color.lerp(Color("b4dcff"), f); M.sol.light_energy = lerpf(M.sol.light_energy * (1.0 - 0.8 * f), 2.6, f * 0.9)
	M.ambiente.ambient_light_energy *= 1.0 - 0.5 * f; M.sol.basis = Basis.looking_at(-(Iso5Ajustes.ASOL as Vector3).normalized().slerp(Vector3(0.66, lerpf(0.34, 1.7, sube), 0.72).normalized(), 1.0 if f > 0.02 else 0.0)); var d := Vector2(LUZ.x - clara.pos.x, LUZ.y - clara.pos.y).normalized(); clara.mira = clara.mira.slerp(d, minf(1.0, dt * 4.0)); j.tomero.mira = j.tomero.mira.slerp(d, minf(1.0, dt * 4.0)); if f > 0.2: j.son.sigue("estatica", 0.05 * f)
	if _luz_t > 6.0: _luz_t = -1.0; _amanece(0.5); M.sol.basis = Basis.looking_at(-(Iso5Ajustes.ASOL as Vector3).normalized())

# ---------- C7-10, la casa ----------
func _los_corren() -> void: _falta = 0.0; j.tomero.cartuchos = maxi(j.tomero.cartuchos, 8); j.hud.cartel("CORRAN"); j.son.toca("grito-lejos", 0.8); for i in 4: _llega_de(DE_ATRAS, 0.7)
func _aguantan(dt: float) -> void:
	var tarda := Iso7Ajustes.PUERTA_TARDA; _esperala(dt); _falta -= dt; if _falta <= 0.0 and _vivos(32.0).size() < 7: _falta = randf_range(1.4, 2.4); _llega_de(DE_ATRAS, 0.6)
	if _t > tarda - 5.0 and not j._hechos.has("golpea"): j._hechos.golpea = true; j.son.toca("puerta-cerrada", 0.9, PUERTA)
	if _t > tarda and j.tomero.estado == "libre": va = 33; _los_encandila(); vecino.visible = true; vecino.planta(j.mundo.saca(PUERTA + Vector2(0.9, 1.1), 0.3), Vector2(0.4, 1).normalized(), "habla"); j.son.toca("puerta-abre", 1.0, PUERTA); j.dice("c7Vecinos", false); j._hechos.erase("golpea"); j.hud.ayuda("La puerta con luz, sobre Necochea.", 6.0)
func _adentro() -> void:
	_para(); _cuida(true); j.son.toca("puerta-cierra", 0.9); j.funde(func():
		for z in j.poseidos: z.queue_free()
		j.poseidos.clear(); va = 34; j.hud._ayuda_t = 0.0; _en_la_casa())
func _en_la_casa() -> void:
	if casa == null: casa = Iso7Casa.new(); j.vp.add_child(casa); casa.arma(j.mundo.piso(Iso7Casa.AQUI.x, Iso7Casa.AQUI.y))
	casa.visible = true; var M: Iso5Mundo = j.mundo; M.sol.light_energy = 0.0; M.ambiente.ambient_light_color = Color("5a6088"); M.ambiente.ambient_light_energy = 0.55; M.final.set_shader_parameter("bruma", 0.0); M.final.set_shader_parameter("rayos", 0.0); _zaguan.light_energy = 0.0
	var C := Iso7Casa; j.tomero.pos = C.en(2.2, 1.6); j.tomero.mira = Vector2(0.8, 0.6); j.tomero.position.y = M.piso(C.AQUI.x, C.AQUI.y); clara.sigue = false; clara.planta(C.en(3.0, 1.2), Vector2(0.7, 0.7)); j.perro.planta(C.en(1.7, 2.7), Vector2.RIGHT, "sentado"); j.perro.a("sentado", j.perro.pos); mira_a = Vector3(C.AQUI.x + 3.7, casa.position.y + 0.7, C.AQUI.y + 2.7)
	for q in [[vecina, 4.6, 1.9, Vector2(-0.8, -0.3), "quieto"], [vecino, 5.9, 2.4, Vector2(-1, -0.1), "quieto"], [otros[0], 2.7, 4.6, Vector2(0.3, -1), "quieto"], [otros[1], 1.6, 4.5, Vector2(0.6, -0.6), "reza"], [otros[2], 6.2, 3.3, Vector2(-1, -0.3), "quieto"]]: q[0].visible = true; q[0].sigue = false; q[0].planta(C.en(q[1], q[2]), q[3], q[4])
	_quieta = true; j.despues(2.2, func(): _hablan(0))
## Clara les pregunta por Espe. Cada línea la dice uno: gesticula mientras habla.
func _hablan(_i: int) -> void: clara.hace = "quieto"; j.dice("c7Casa", false); j.al_callar(func(): j.despues(0.5, func(): j.fin()))
func quieta() -> bool: return _quieta or j.hud.nombra.is_valid()
func a_cuidar() -> Iso5Companero: return null if va == 34 else super()
