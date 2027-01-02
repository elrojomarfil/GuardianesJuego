class_name Iso5HistoriaCampamento
extends Iso5Historia
## El campamento en la cancha del Gambarte: lo mismo que campamento.gd del capítulo publicado. Es un lugar seguro: no hay ninguno, y las armas no se usan.
## va: 0 llega, 1 lleva la lona, 2 va por la camilla, 3 la lleva, 4 la dejó, 8 al auto, 9 ya tiene el FAL.

var enfermera: Iso5Companero
var voluntaria: Iso5Companero
var medica: Iso5Companero
var chofer: Iso5Companero
var pibe: Iso5Companero
var soldado: Iso5Companero
var avioneta: Iso5Avioneta
var auto: Node3D
var cielo: MeshInstance3D
var gente: Array = [] ## los que están en lo suyo: {c, l: por dónde anda, i, espera}
var _camilleros: Array[Iso5Companero] = []
var _carga: Node3D ## lo que llevan entre dos, o nada
var _lado := Vector2.RIGHT ## de Tomero a la que lleva la otra punta
var _cruza := -1.0
var _duerme := false
var _tarde := 1.0
var _vuela := -1.0 ## la cámara que da la vuelta al llegar: cuánto lleva
const VUELO := 11.5

## Quién, por dónde anda y qué hace cuando para.
const RONDAS := [["soldado", [Vector2(44, -20), Vector2(28, -21), Vector2(20, -17.4), Vector2(34, -9)], "quieto"], ["portero", [Vector2(-42, -21), Vector2(-28, -22.6), Vector2(-20, -11), Vector2(-34, -7)], "quieto"],
	["enfermera", [Vector2(24.6, -21.2), Vector2(28, -10.6), Vector2(21.4, -16.)], "atiende"], ["enfermera", [Vector2(-2, -20), Vector2(-12.4, -11.4), Vector2(-9.8, -19.6)], "atiende"],
	["chofer", [Vector2(-19.6, -20.4), Vector2(4., -19.8), Vector2(26.8, -22.6)], "lleva"], ["medico", [Vector2(27, -11), Vector2(12.6, -17.4), Vector2(-12.6, -11.2)], "atiende"],
	["vecina", [Vector2(-31, -23.4), Vector2(-22, -8.), Vector2(7, -11.6)], "quieto"], ["vecino", [Vector2(34, -22.6), Vector2(42, -8.), Vector2(14, -9.4)], "quieto"]]
## Los que no se mueven de donde están.
const QUIETOS := [["senior", Vector2(9.4, -8.86), Vector2(-1, 0.4), "sentado"], ["seniora", Vector2(6.6, -7.8), Vector2(1, 0.1), "sentado"], ["vecina", Vector2(9.7, -6.4), Vector2(-0.6, -1), "sentado"], ["enfermera", Vector2(26.2, -6.5), Vector2(0, -1), "atiende"], ["senior", Vector2(-9., -10.6), Vector2(-1, 0.6), "habla"], ["seniora", Vector2(-10., -10.1), Vector2(1, -0.6), "quieto"],
	["enfermera", Vector2(13.9, -27.4), Vector2(-1, -0.3), "atiende"], ["enfermera", Vector2(20.6, -23.), Vector2(1, 0.4), "atiende"]]

func arma(juego: Node) -> void:
	j = juego; remate = "CAMPAMENTO GAMBARTE"
	enfermera = _uno("enfermera"); voluntaria = _uno("voluntaria"); medica = _uno("medica"); chofer = _uno("chofer"); pibe = _uno("pibe"); soldado = _uno("soldado"); medica.apura = 1.2
	for q in RONDAS: var c := _uno(q[0]); gente.append({"c": c, "l": q[1], "i": randi() % q[1].size(), "espera": randf() * 5.0, "que": q[2]}); if q[2] == "lleva": var k := _cajon(); c.add_child(k); c.set_meta("cajon", k)
	for q in QUIETOS: var c := _uno(q[0]); c.planta(q[1], q[2], q[3]); gente.append({"c": c, "l": [], "que": q[3]})
	for q in ["pibe", "vecino"]: _camilleros.append(_uno(q))
	for c in amigos: _sin_nada(c)
	var M: Iso5Mundo = j.mundo; avioneta = Iso5Avioneta.new(); M.add_child(avioneta); avioneta.arma(j); var a := M.lugar("avioneta"); avioneta.pone(Vector3(a.x, 0.15, a.y)); avioneta.avanza(0.0, 0.0); avioneta.basis = Basis(Vector3.UP, deg_to_rad(a.z)) * avioneta.basis
	auto = M.modelo("camioneta-sana"); var q := M.lugar("auto"); auto.position = Vector3(q.x, 0.15, q.y); auto.rotation_degrees.y = q.z; M.add_child(auto)
	cielo = MeshInstance3D.new(); var g := QuadMesh.new(); g.size = Vector2.ONE; cielo.mesh = g; cielo.extra_cull_margin = 9000.0; cielo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := ShaderMaterial.new(); m.shader = load("res://iso_cap5/shaders/atardecer.gdshader"); m.set_shader_parameter("uSierraA", load("res://iso_cap5/arte/sierra-a.png")); m.set_shader_parameter("uSierraB", load("res://iso_cap5/arte/sierra-b.png")); m.render_priority = -10; cielo.material_override = m; cielo.visible = false; M.add_child(cielo)
	M.objetos.dormido.visible = false; M.objetos.camilla.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
func _uno(q: String) -> Iso5Companero: var c := Iso5Companero.new(); j.vp.add_child(c); c.pone(j, q, Vector2.ZERO, Vector2.RIGHT); c.pelea = false; c.apura = 1.15; amigos.append(c); return c
## Acá trabajan: nadie anda con la maza ni con la pala en la mano. El soldado sí tiene su fusil.
func _sin_nada(c: Iso5Companero) -> void: for m in c.mallas: if c.quien != "soldado" and not String(m.name).begins_with("cuerpo"): m.visible = false
func _cajon() -> MeshInstance3D: var o := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.42, 0.34, 0.5); o.mesh = b; o.position = Vector3(0.46, 1.0, 0); var m := StandardMaterial3D.new(); m.albedo_color = Color("a8865a"); m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED; o.material_override = m; return o
func segura() -> bool: return true
func sin_fal() -> bool: return va < 9
func llueve() -> float: return 0.0
func musica_() -> String: return "res://musica/gambarte.mp3"

func desde(cual: int) -> Dictionary: return {"pos": [Vector2(-39.0, -14.5), Vector2(11.4, -17.6)][cual], "va": [0, 8][cual], "hechos": {} if cual == 0 else {"c5Llega": true, "c5Enfermera": true, "c5Voluntaria": true, "c5Lona": true, "c5Camilla": true, "c5Llegan": true, "c5Medica": true, "vuelo": true}, "muertos": {}, "cartuchos": Iso5Ajustes.CARTUCHOS, "balas": 0}
func acomoda(donde: int) -> void:
	va = donde; mira_a = null; pasea = []; guia = null; _quieta = false; _lo_ve = 0.0; _t = 0.0; _duerme = false; _vuela = -1.0; cielo.visible = false; _suelta_carga(); var M: Iso5Mundo = j.mundo; var H: Dictionary = j._hechos; j.tomero.visible = true
	_tarde = _meta_tarde(); M.hora(_tarde); M.objetos.dormido.visible = false; M.objetos.armazon.visible = va < 2; M.objetos.lona.visible = va >= 2; M.objetos.paciente.visible = va >= 4; M.objetos.rollo.visible = false; M.objetos.camilla.visible = va < 3; _en_el_piso()
	var ca := M.lugar2("carpa"); var au := _au(); var ar := M.lugar2("armazon")
	enfermera.visible = va == 0 and not H.has("c5Recibido"); enfermera.planta(Vector2(-29.6, -17.2), Vector2(-1, 0.3)); medica.planta(M.lugar2("medica"), Vector2(0.4, -1), "atiende")
	voluntaria.planta([Vector2(-17.6, -18.6), Vector2(-27, -18), M.lugar2("camilla") + Vector2(1.7, 0.3), Vector2(3, -17), ca + Vector2(1.5, 0.8)][va] if va < 5 else au + Vector2(-2.6, -1.8), Vector2(-1, 0.4)); chofer.planta(au + Vector2(-3.0, 0.6), Vector2(-1, 0)); pibe.planta(au + Vector2(-0.2, -2.2), Vector2(-0.6, -1)); soldado.planta(au + Vector2(-1.6, 2.3), Vector2(-1, 0.3))
	for g in gente: if g.l: g.c.planta(M.saca(g.l[g.i], 0.3), Vector2.RIGHT); g.c.pos = M.saca(g.l[g.i], 0.3)
	_cruza = -1.0; _cruzan(0.0)
	if va in [1, 3]: _levanta("rollo" if va == 1 else "camilla")
	if va == 0 and not H.has("vuelo"): _llega()
	elif va == 9: j.tomero.con_fal = true
func entra() -> void: super.entra(); for o in amigos: o.position.y = 0.15
func sale() -> void: super.sale(); _suelta_carga(); j.tomero.visible = true; _vuela = -1.0
func _meta_tarde() -> float: return 1.0 if va < 2 else 0.8 if va == 2 else 0.6 if va < 5 else 0.0

# ---------- la llegada: la cámara da la vuelta a la cancha, de la popular de la Costanera a la cordillera ----------
func _llega() -> void: _vuela = 0.0; _quieta = true; j._hechos.vuelo = true; cielo.visible = true; j.despues(0.8, func(): if _vuela >= 0.0: j.hud.capitulo("CAPÍTULO 5", ["CAMPAMENTO", "GAMBARTE"]))
## Dónde va la cámara mientras tanto: el lugar y para dónde mira. Nada, si es la de siempre.
func vuelo() -> Variant:
	if _vuela < 0.0: return null
	var k := smoothstep(0.0, 1.0, clampf((_vuela - 0.6) / (VUELO - 2.2), 0.0, 1.0)); var g := lerpf(-52.0, 68.0, k); return Transform3D(Basis.from_euler(Vector3(deg_to_rad(lerpf(-5.0, 1.0, k)), deg_to_rad(g), 0)), Vector3(lerpf(-6.0, 14.0, k), lerpf(8.0, 9.5, k), lerpf(16.0, 10.0, k)))
func saltea() -> bool:
	if _vuela >= 0.0 and _vuela < VUELO - 0.6 and _vuela > 0.8: _vuela = VUELO - 0.6; return true
	return false
func _fin_vuelo() -> void: _vuela = -1.0; cielo.visible = false; _quieta = false; j._negro = 1.0; j._mide_pantalla(); j.foco = j.tomero.position + Vector3(0, 0.8, 0); j.guarda(0); j.despues(0.6, func(): if va == 0: j.hud._cap_t = 99.0; j._hechos.c5Llega = true; j.dice(j.trae.get("llega", "c5Llega"), false)) # según de dónde viene: del vuelo a la Ciudad, del sur o de Tunuyán

# ---------- lo que llevan entre dos ----------
func _levanta(que: String) -> void:
	_carga = j.mundo.objetos[que]; _carga.visible = true; j.tomero.carga_ = true; var d: Vector2 = voluntaria.pos - j.tomero.pos; _lado = d.normalized() if d.length() > 0.2 else Vector2.RIGHT; voluntaria.visible = true; j.son.toca("lona", 0.7)
func _suelta_carga() -> void:
	if _carga: _carga.visible = false; j.son.toca("lona", 0.6)
	_carga = null; if j: j.tomero.carga_ = false
func _en_el_piso() -> void: var o: Node3D = j.mundo.objetos.camilla; var p: Vector2 = j.mundo.lugar2("camilla"); o.position = Vector3(p.x, 0.24, p.y); o.rotation.y = PI / 2
func _llevan(dt: float) -> void:
	var T: Iso5Tomero = j.tomero; var largo := 2.9; if T.v.length() > 0.2: _lado = Vector2.from_angle(rotate_toward(_lado.angle(), T.v.angle(), dt * 1.5)) # ella va adelante
	var p: Vector2 = j.mundo.saca(T.pos + _lado * largo, 0.3); var antes := voluntaria.pos; voluntaria.pos = antes.lerp(p, minf(1.0, dt * 10.0)); var ve := antes.distance_to(voluntaria.pos) / maxf(dt, 0.001); var d := (voluntaria.pos - T.pos).normalized(); voluntaria._va = null; voluntaria.mira = d; voluntaria.hace = "llevaq" if ve < 0.25 else "lleva"
	T.mira = d; var c := (voluntaria.pos + T.pos) / 2.0; _carga.position = Vector3(c.x, 0.15 + 0.92 + (0.03 * absf(sin(j.mundo.reloj * 6.0)) if ve > 0.25 else 0.0), c.y); _carga.rotation.y = atan2(-d.y, d.x) + PI / 2
	if voluntaria.pos.distance_to(T.pos) > largo + 0.8: _lado = d

# ---------- lo que se puede hacer ----------
func lugares() -> Array:
	var l := []; var M: Iso5Mundo = j.mundo; if _quieta or _carga: return l
	if va == 2 and voluntaria._va == null: l.append([M.lugar("camilla"), 2.8, "LEVANTAR", _agarra_la_camilla])
	if M.adentro(j.tomero.pos.x, j.tomero.pos.y) > 0:
		l.append([M.lugar("frascos"), 1.7, "FRASCOS", func(): j.dice("c5Frascos", false)]); l.append([M.lugar("bebedero"), 1.6, "BEBEDERO", func(): j.dice("c5NoTomar", false)]); if va != 4: l.append([M.lugar("cama"), 1.9, "DORMIR", _se_acuesta])
	if va == 9: l.append([M.lugar_en(_au()), 3.4, "SUBIR", _sube])
	return l
func tesoros() -> Array: return []
const LLEGA := 1.5 ## a cuánto del armazón, de cualquiera de los cuatro lados, alcanza para dejar la lona
const ARMAZON := Vector2(5.0, 3.2) ## la mitad de lo que mide (herramientas/gambarte.py, campamento())
const FRENTE := 4.8 ## del medio del armazón al lugar "armazon", que está adelante
## Cuánto falta hasta los caños, sin importar de qué lado se llegue.
func _al_armazon(p: Vector2) -> float: var d: Vector2 = (p - j.mundo.lugar2("armazon") + Vector2(0, FRENTE)).abs() - ARMAZON; return d.max(Vector2.ZERO).length()
## Adónde va lo que llevan, para que la pantalla lo marque: [el lugar, qué se hace ahí].
func destino() -> Array:
	if _carga == null or _quieta: return []
	return [j.mundo.lugar("armazon") + Vector3(0, 1.0, -1.6), "DEJAR LA LONA"] if va == 1 else [j.mundo.lugar("carpa") + Vector3(0, 2.0, 0), "ENTRAR LA CAMILLA"]

func avanza(dt: float) -> void:
	_t += dt; var T: Iso5Tomero = j.tomero; var M: Iso5Mundo = j.mundo; j.son.musica(musica_(), 0.3); var n := move_toward(_tarde, _meta_tarde(), dt * 0.012); if n != _tarde: _tarde = n; M.hora(n)
	(cielo.material_override as ShaderMaterial).set_shader_parameter("tarde", _tarde); (cielo.material_override as ShaderMaterial).set_shader_parameter("uR", Vector2(j.vp.size))
	if _vuela >= 0.0:
		_vuela += dt; j._negro = maxf(clampf(1.0 - _vuela / 0.7, 0.0, 1.0), clampf((_vuela - VUELO + 0.6) / 0.6, 0.0, 1.0)); if _vuela > VUELO: _fin_vuelo()
	_rondan(dt); _cruzan(dt); if _carga: _llevan(dt)
	if _quieta or j._muerto > 0.0 or j.acaba > 0.0: return
	var H: Dictionary = j._hechos
	match va:
		0: if enfermera.visible and T.pos.distance_to(enfermera.pos) < 3.4: _recibe()
		1: if _carga and (T.pos.distance_to(M.lugar2("armazon")) < 2.6 or minf(_al_armazon(T.pos), _al_armazon(voluntaria.pos)) < LLEGA): _arman()
		3: if _carga and (T.pos.distance_to(M.lugar2("carpa")) < 3.0 or M.adentro(T.pos.x, T.pos.y) > 0): _entran()
		4: if T.pos.distance_to(medica.pos) < 3.0: _la_medica()
		8: if T.pos.distance_to(_au()) < 6.0: _la_lista()
	if va == 0 and H.has("c5Recibido") and not H.has("c5Voluntaria") and M.adentro(T.pos.x, T.pos.y) == 0 and not j._fundiendo: _viene_la_voluntaria()

func _recibe() -> void:
	_para(); _se_miran(enfermera); enfermera.hace = "habla"; j.dice("c5Enfermera")
	j.al_callar(func(): enfermera.hace = "quieto"; j.hud.elegir([["DESCANSAR", func():
		j._hechos.c5Recibido = true; j.funde(func(): enfermera.visible = false; j.tomero.pos = j.mundo.lugar2("cama") + Vector2(-1.0, 1.4); j.tomero.position = Vector3(j.tomero.pos.x, 0.15, j.tomero.pos.y); _acostado())], ["DAR UNA MANO", func(): j._hechos.c5Recibido = true; _viene_la_voluntaria()]]))
## La enfermera se va corriendo, que la llaman, y viene la que lo hace trabajar.
func _viene_la_voluntaria() -> void:
	_para(); j._hechos.c5Voluntaria = true; if enfermera.visible: enfermera.apura = 3.2; enfermera.anda(Vector2(-3, -18)); j.despues(9.0, func(): enfermera.visible = false)
	var T: Iso5Tomero = j.tomero; var p: Vector2 = j.mundo.saca(T.pos + Vector2(2.3, 0.4), 0.3); if voluntaria.pos.distance_to(p) > 16.0: voluntaria.planta(j.mundo.saca(T.pos + Vector2(-13, 1), 0.3))
	voluntaria.apura = 3.0; voluntaria.anda(p); _cuando(func(): return voluntaria._va == null, func():
		_se_miran(voluntaria); j.dice("c5Voluntaria", false); j.al_callar(func(): va = 1; _quieta = false; voluntaria.apura = 1.15; _levanta("rollo"); j.guarda(1); j.hud.ayuda("Llevá la lona hasta el armazón de caños.", 6.0)))
func _arman() -> void:
	_para(); j.funde(func(): _suelta_carga(); va = 2; j.mundo.objetos.armazon.visible = false; j.mundo.objetos.lona.visible = true; _se_miran(voluntaria); j.guarda(2); j.despues(0.9, func(): j.dice("c5Lona"); j.al_callar(func(): _quieta = false; voluntaria.apura = 2.6; voluntaria.anda(j.mundo.lugar2("camilla") + Vector2(1.9, 0.3)))))
func _agarra_la_camilla() -> void:
	_para(); _se_miran(voluntaria); j.dice("c5Camilla"); j.al_callar(func(): j.tomero.pos = j.mundo.lugar2("camilla") + Vector2(-1.45, 0); voluntaria.pos = j.mundo.lugar2("camilla") + Vector2(1.45, 0); va = 3; _quieta = false; voluntaria.apura = 1.15; _levanta("camilla"); j.guarda(3))
func _entran() -> void:
	_para(); j.funde(func(): _suelta_carga(); va = 4; j.mundo.objetos.paciente.visible = true; j.tomero.pos = j.mundo.lugar2("carpa_en") + Vector2(-0.3, -0.4); voluntaria.planta(j.mundo.lugar2("carpa_en") + Vector2(1.5, -0.5), Vector2(-1, 0.1)); _se_miran(voluntaria); j.guarda(4); j.despues(0.9, func(): j.dice("c5Llegan"); j.al_callar(func(): _quieta = false)))
func _la_medica() -> void:
	_para(); _se_miran(medica); medica.hace = "quieto"; j.dice("c5Medica"); j.al_callar(func(): medica.mira = Vector2(0.4, -1); medica.hace = "atiende"; va = 8; _quieta = false; j.guarda(8); var au: Vector2 = _au(); voluntaria.planta(au + Vector2(-2.6, -1.8), Vector2(-1, 0.4)); j.hud.ayuda("Los del auto están del lado de la Costanera, pasando la ambulancia.", 7.0))
func _la_lista() -> void:
	_para(); for c: Iso5Companero in [voluntaria, chofer, soldado]: c.mira = (j.tomero.pos - c.pos).normalized()
	j.tomero.mira = (chofer.pos - j.tomero.pos).normalized(); j.dice("c5Lista"); j.al_callar(func(): va = 9; j.tomero.balas = Iso5Ajustes.BALAS_FAL; j.tomero.con_fal = true; j.son.toca("amartilla", 0.8); _quieta = false; j.guarda(9); j.hud.cartel("FAL"); j.hud.ayuda("El FAL tira de a tres. Afuera, para volver a la escopeta %s." % ("tocá el dibujo del arma" if j.controles.dedos else "apretá R"), 8.0))
func _sube() -> void: _para(); j.son.toca("puerta-cierra", 0.7); j.funde(func(): j.a_otra_parte(SIGUE))
const SIGUE := 40
## La camioneta: el tercer número del lugar es para dónde mira.
func _au() -> Vector2: var q: Vector3 = j.mundo.lugar("auto"); return Vector2(q.x, q.y)
func _se_miran(c: Iso5Companero) -> void: var d: Vector2 = (c.pos - j.tomero.pos).normalized(); j.tomero.mira = d; c.mira = -d
var _espero: Array = []
func _cuando(si: Callable, que: Callable) -> void: _espero = [si, que, 0.0]
func _process(dt: float) -> void:
	if j and j.pausado: return
	if _espero and j.historia == self: _espero[2] += dt; if _espero[0].call() or _espero[2] > 9.0: var q: Callable = _espero[1]; _espero = []; q.call()

# ---------- la cama ----------
func _se_acuesta() -> void: _para(); j.funde(_acostado)
## Se lo ve en el catre, con el sombrero en la cara; al despertar tiene toda la vida y la partida guardada.
func _acostado() -> void:
	_para(); _duerme = true; j.tomero.visible = false; j.mundo.objetos.dormido.visible = true; var p: Vector2 = j.mundo.lugar2("cama"); mira_a = Vector3(p.x, 0.8, p.y); j.foco = mira_a
	j.despues(4.2, func(): if _duerme: j.funde(func():
		_duerme = false; mira_a = null; j.tomero.visible = true; j.mundo.objetos.dormido.visible = false; j.tomero.vida = Iso5Ajustes.VIDAS; j.tomero.pos = j.mundo.saca(p + Vector2(-1.0, 1.3), 0.3); j.tomero.mira = Vector2(-0.6, 1); _quieta = false; j.guarda(va); var bien: bool = j.guarda_en_la_cama(); j.hud.cartel("PARTIDA GUARDADA" if bien else "ESTE NAVEGADOR NO DEJA GUARDAR"); if not j._hechos.has("c5Durmio"): j.despues(1.4, func(): j.dice("c5Durmio"))))

# ---------- los que están en lo suyo ----------
func _rondan(dt: float) -> void:
	for g in gente:
		var c: Iso5Companero = g.c; if c._va != null and g.que == "lleva": c.hace = "lleva"
		if g.l.is_empty() or c._va != null: continue
		g.espera -= dt; if g.espera > 0.0: c.hace = "llevaq" if g.que == "lleva" else g.que; continue
		g.i = (g.i + 1) % g.l.size(); g.espera = randf_range(3.0, 9.0); c.anda(j.mundo.saca(g.l[g.i] + Vector2(randf_range(-0.6, 0.6), randf_range(-0.6, 0.6)), 0.35)); if g.que != "lleva": c.hace = "quieto"
## Cada tanto pasan dos corriendo con una camilla.
func _cruzan(dt: float) -> void:
	_cruza += dt; var si := _cruza > 0.0 and _cruza < 13.0; if _cruza > 13.0: _cruza = -9.0
	for i in 2: var c := _camilleros[i]; c.visible = si; if si: var x := lerpf(50.0, 14.0, _cruza / 13.0) + i * 2.7; c.pos = Vector2(x, -13.2 + 0.8 * sin(x * 0.12)); c.mira = Vector2.LEFT; c.hace = "lleva"
	var o: Node3D = j.mundo.objetos.camilla2 if j.mundo.objetos.has("camilla2") else null
	if o: o.visible = si; if si: o.position = Vector3(_camilleros[0].pos.x + 1.35, 1.06 + 0.03 * absf(sin(_cruza * 7.0)), _camilleros[0].pos.y); o.rotation.y = -PI / 2
