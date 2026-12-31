class_name SuCasa
extends SuEscena
## 6. La casa del dibujo. Sale del humo y tiene la hoja de Espe en la mano: hay que llevarla hasta que las líneas calcen con la casa. Adentro no hay nadie: el quinqué prendido, la radio, dos mates servidos, la escopeta en la pared. Por la ventana, el Tomero de espaldas. Es el instante en que empieza el Cap. 1.

const MEDIO := Vector3(146.0, 0.12, 27.6)
const PUERTA := Vector2(145.6, 23.9)
var parte := "afuera" ## afuera, adentro, ventana
var V: IsoVMundo
var corrido := Vector2.ZERO ## cuánto le falta a la hoja, en píxeles del dibujo
var _calza := -1.0
var _telon: MeshInstance3D
var _fondo: ShaderMaterial
var tomero: SuCuerpo
var _marco: Node3D
var _grito := -1.0
var _claro := 1.0
var _techo := 0.0

func arma() -> void:
	V = j.valle; V.visible = true; V.hora(0.0); V.sol.light_energy = 0.92; j.cam.environment.background_color = Color("0a1020"); final("filtro", Color(0.96, 0.98, 1.0)); final("bruma", 0.10); final("color_bruma", Color("16203c")); final("color_humo", Color("d0c0a0")); final("humo", 1.0)
	for n in ["escopeta", "mochila"]: V.muestra(n, true)
	_fondo = ShaderMaterial.new(); _fondo.shader = load("res://iso_sueno/shaders/fondo.gdshader"); _fondo.set_shader_parameter("dibujo", load("res://iso_valle/arte/vistas/cielo-a.png")); _mat = cosa(); _afuera()
func sale() -> void: V.visible = false; for o in [_telon, get_meta("pasto", null)]: if is_instance_valid(o): o.queue_free()
func empieza() -> void: corrido = Vector2(-64, 40); j.son.sigue("zumbido", 0.05)
func _afuera() -> void:
	espejo = -1.0; giro = 0.0; angulo = -9.0; lejos = 5.5; alcance = 21.0; alto = 0.95; j.encuadra(); V.gira(j.cam.basis); V._siembra(Vector2(146, 30), 60); _telon = telon(_fondo, Vector2(60, 14), 17.5); _telon.position.y = 4.8; _fondo.set_shader_parameter("pie", Vector2(451, 160)); _pasto(); j.josefa.puesta("hoja", Vector3(149.6, V.alto(149.6, 31.5), 31.5), Vector2(-0.35, -1).normalized())
## Los yuyos de adelante, en sombra, pegados a la cámara.
func _pasto() -> void:
	var r := RandomNumberGenerator.new(); r.seed = 4; var c := Node3D.new(); j.cam.add_child(c); c.position = Vector3(0, -8.0, -1.0); set_meta("pasto", c); caja(Vector3(0, 1.4, 0), Vector3(60, 3.4, 0.1), Color("0c1614"), 0.02, _mat, c)
	for i in 420: var a := r.randf_range(0.2, 1.3) * (0.7 + 0.5 * sin(i * 0.05)); caja(Vector3(-16.0 + i * 0.077, 3.0 + a / 2, 0.02), Vector3(0.05 + r.randf() * 0.06, a, 0.05), Color("0c1614").lerp(Color("1c2c1e"), r.randf()), 0.02, _mat, c)
func quieta() -> bool: return parte == "afuera" or _grito >= 0.0 or parte == "ventana"
func anda() -> bool: return _calza < 0.0 and _grito < 0.0 and parte != "ventana"
func piso(x: float, z: float) -> float: return V.piso(x, z)
func saca(p: Vector2, r: float) -> Vector2: return V.saca(p, r).clamp(Vector2(141.3, 18.3), Vector2(150.7, 24.5))
func piso_un_pie(_c: bool) -> void: j.son.toca("paso-camina", 0.4)
func camara() -> Vector3:
	match parte:
		"afuera": return MEDIO + Vector3(0, 3.6, 0)
		"ventana": return Vector3(300, 1.55, 0)
	return Vector3(lerpf(146.0, j.josefa.pos.x, 0.5), 0.9, lerpf(21.6, j.josefa.pos.y, 0.5))
func lugares() -> Array:
	if parte != "adentro": return []
	return [[Vector3(144.2, 1.6, 19.0), 1.35, "MIRAR", _ventana]]
func botones() -> Array: return [["grita", "GRITAR"]] if parte == "ventana" and t > 1.6 and _grito < 0.0 else []
func boton(_b: String) -> void: if _grito < 0.0: _grito = 0.0; j.son.para("radio"); j.son.toca("ente-grita-lejos", 1.0); j.josefa.anima("grita", 1.0, 0.05); j.sacude(5.0)
func _adentro() -> void:
	parte = "adentro"; _telon.queue_free(); get_meta("pasto").queue_free(); giro = IsoVAjustes.GIRO; angulo = -46.0; lejos = 42.0; alcance = 90.0; alto = 0.8; j.encuadra(); V.gira(j.cam.basis); final("humo", 0.0); final("rincon", 1.3); var J: SuJosefa = j.josefa; J.suelta(); J.pos = PUERTA; J.mira = Vector2(0, -1); J.malla("hoja").visible = false; J.mueve(Vector2.ZERO, false, 0.0); j.foco = camara(); j.son.toca("puerta-abre", 0.6)
	for m: ShaderMaterial in V.materiales("techo_tomero"): m.set_shader_parameter("saca", 1.0)
	var L: Dictionary = V.mapa.lugares; var a: Array = L.mate; for i in 2: var c := Node3D.new(); add_child(c); c.position = Vector3(a[0] + 0.24 + i * 0.26, a[1], a[2] + 0.10 - i * 0.05); caja(Vector3(0, 0.05, 0), Vector3(0.13, 0.12, 0.13), Color("7a4a26"), 0.02, _mat, c); caja(Vector3(0, 0.115, 0), Vector3(0.09, 0.02, 0.09), Color("5a7a34"), 0.02, _mat, c); caja(Vector3(0.03, 0.17, 0.0), Vector3(0.025, 0.14, 0.025), Color("d0d4d8"), 0.02, _mat, c); set_meta("mate%d" % i, c.position)
func _ventana() -> void:
	parte = "ventana"; t = 0.0; V.visible = false; giro = 0.0; angulo = -4.0; lejos = 20.0; alcance = 60.0; alto = 0.50; j.encuadra(); aire(Color("0a1020"), Color("5468a8"), 0.55); _telon = telon(_fondo, Vector2(60, 14), 55.0); _telon.position.y = 5.78; _fondo.set_shader_parameter("pie", Vector2(412, 92)); final("humo", 0.0); final("bruma", 0.05)
	_marco = Node3D.new(); add_child(_marco); _marco.position = Vector3(300, 0, 0); var p := Color("9a5a40"); var m := Color("4a3424"); for q in [[Vector3(-6.7, 1.5, 0), Vector3(10, 9, 0.3), p, 0.32], [Vector3(6.7, 1.5, 0), Vector3(10, 9, 0.3), p, 0.32], [Vector3(0, -2.0, 0), Vector3(3.6, 5.6, 0.3), p, 0.32], [Vector3(0, 5.4, 0), Vector3(3.6, 5.0, 0.3), p, 0.32], [Vector3(-1.66, 1.85, 0.1), Vector3(0.12, 2.2, 0.3), m, 0.12], [Vector3(1.66, 1.85, 0.1), Vector3(0.12, 2.2, 0.3), m, 0.12], [Vector3(0, 0.78, 0.1), Vector3(3.6, 0.12, 0.4), m, 0.12], [Vector3(0, 2.92, 0.1), Vector3(3.6, 0.12, 0.3), m, 0.12], [Vector3(0, 1.85, 0.05), Vector3(0.07, 2.1, 0.1), m, 0.12]]: caja(q[0], q[1], q[2], q[3], _mat, _marco)
	luz(Vector3(300.9, 1.3, 1.6), Color("ffb060"), 5.0, 1.5); caja(Vector3(0, -0.05, -9.0), Vector3(40, 0.1, 16), Color("46603a"), 0.42, _mat, _marco); for i in 9: caja(Vector3(-8.0 + i * 2.0, 0.45, -16.6), Vector3(0.12, 0.9, 0.12), Color("4a3424"), 0.12, _mat, _marco)
	luz(Vector3(300.4, 2.6, -17.0), Color("7dffb8"), 6.0, 1.6); var s := sol(Color("7dffb8"), 0.5, Vector3(0.2, -0.5, 1.0), false); s.set_meta("p", 1)
	tomero = SuCuerpo.new(); add_child(tomero); tomero.carga("tomero", "res://iso_valle/modelos/%s.glb"); var ands := Array(tomero.ap.get_animation_list()); var a: String = ands.filter(func(q): return String(q).begins_with("camina"))[0]; tomero.repite([a]); tomero.malla("escopeta").visible = false; tomero.scale = Vector3.ONE * 0.66; tomero.position = Vector3(299.3, 0.0, -13.5); tomero.encara(Vector2(0, -1)); tomero.anima(a, 0.55); set_meta("quieto", ands.filter(func(q): return String(q).begins_with("quieto"))[0])
	j.josefa.puesta("quieto0", Vector3(300.95, 0.0, 1.6), Vector2(-0.25, -1).normalized()); j.foco = camara()
func avanza(dt: float) -> void:
	if j.titulo > 0.0: return
	V.avanza(dt, Vector2(146, 24)) if V.visible else null; if V.visible: V.tiembla(dt)
	j.josefa.pone("golpe", 0.0); _fondo.set_shader_parameter("late", 0.5 + 0.5 * sin(t * 2.2)); j.son.sigue("radio", 0.05 if parte == "afuera" else 0.16 if parte == "adentro" else 0.06) if _grito < 0.0 else null
	match parte:
		"afuera":
			_claro = maxf(0.0, _claro - dt * 0.55); final("humo", _claro * _claro); if _calza < 0.0 and _claro < 0.5:
				corrido += j.controles.mueve * SuAjustes.DIBUJO_VEL * 0.42 * dt; corrido = corrido.clamp(Vector2(-150, -90), Vector2(150, 90)); if corrido.length() < SuAjustes.DIBUJO_CERCA: _calza = 0.0; j.son.toca("papel", 0.6); j.son.toca("golpe-musica", 0.35)
				if t > 5.0 and corrido.is_equal_approx(Vector2(-64, 40)) and j.hud._ayuda_t <= 0.0: j.hud.ayuda("Mové la hoja.", 5.0)
			if _calza >= 0.0: _calza += dt; corrido = corrido.lerp(Vector2.ZERO, minf(1.0, dt * 9.0)); if _calza > 2.3: j.negro = 1.0; j._abre = 2.5; _adentro()
		"adentro": for i in 2: if randf() < dt * 5.0: j.chispas.salta(get_meta("mate%d" % i) + Vector3(0, 0.2, 0), 1, Color("9aa0b0"), 0.3, Vector3.UP, 1.0, 1.0, -0.2)
		"ventana":
			tomero.avanza(dt); if _grito < 0.0: tomero.position.z -= dt * 0.35; tomero.position.x -= dt * 0.05
			else:
				_grito += dt; j.sacude(1.2 if _grito < 1.7 else 0.0); if _grito > 0.55: tomero.anima(get_meta("quieto"), 1.0, 0.2)
				if _grito > 1.15: tomero.rotation.y = lerp_angle(tomero.rotation.y, -PI / 2, minf(1.0, dt * 5.0))
				if _grito > 2.5: _grito = -99.0; j.corta(0.12)
func dibuja(h: SuHud) -> void:
	if parte != "afuera" or _claro > 0.6: return
	var a := clampf((0.6 - _claro) * 3.0, 0.0, 1.0); var k: float = SuAjustes.PPM * j.escala; if _calza > 1.2: a *= clampf((2.1 - _calza) * 1.4, 0.0, 1.0)
	var o: Vector2 = j.en_pantalla(MEDIO) + corrido * j.escala; var r := Rect2(o + Vector2(-7.4, -7.2) * k, Vector2(14.8, 8.4) * k); h.draw_rect(r, Color(0.93, 0.89, 0.78, 0.20 * a)); for q in [Rect2(r.position, Vector2(r.size.x, h.e)), Rect2(r.position + Vector2(0, r.size.y), Vector2(r.size.x, h.e)), Rect2(r.position, Vector2(h.e, r.size.y)), Rect2(r.position + Vector2(r.size.x, 0), Vector2(h.e, r.size.y))]: h.draw_rect(q, Color(0.95, 0.91, 0.8, 0.7 * a))
	SuDibujo.casa(h, o, k / 7.6, j.escala * 2.0, a, 1.0)
