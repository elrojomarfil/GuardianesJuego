class_name Objetos
extends Node3D
## Lo que se mueve con la física de Godot: latas, botellas, libros y cajas sueltas, los casquillos y las lámparas colgantes.
## Medidas en píxeles del juego (Josefa mide unos 44).

const SUELTOS := [ # tipo, x, z, giro, color
	["lata", 1126, 6, 0.0, Color8(176, 60, 52)], ["lata", 1133, -9, 0.0, Color8(190, 190, 196)], ["botella", 1168, 12, 0.0, Color8(54, 92, 58)],
	["botella", 1236, -14, 0.0, Color8(90, 60, 36)], ["libro", 1282, 10, 0.4, Color8(70, 96, 140)], ["libro", 1284, 10, 0.9, Color8(150, 50, 50)],
	["caja", 1320, -26, 0.3, Color8(166, 126, 82)], ["lata", 1345, 4, 0.0, Color8(60, 120, 196)], ["botella", 1402, 16, 0.0, Color8(54, 92, 58)],
	["libro", 1424, -8, 1.4, Color8(206, 178, 96)], ["lata", 1470, 2, 0.0, Color8(176, 60, 52)], ["caja", 1482, 40, 0.7, Color8(150, 112, 72)],
	["lata", 660, 10, 0.0, Color8(190, 190, 196)], ["botella", 812, -10, 0.0, Color8(54, 92, 58)], ["libro", 300, 14, 0.5, Color8(110, 70, 120)]]
const FORMAS := {"lata": [Vector3(3, 5, 3), 0.4], "botella": [Vector3(3, 10, 3), 0.7], "libro": [Vector3(9, 2, 7), 0.8], "caja": [Vector3(14, 11, 12), 1.6]}

var materiales: Array[ShaderMaterial] = []
var sonido: Sonido
var _cuerpos: Array[RigidBody3D] = []
var _inicio: Array[Transform3D] = []
var _casquillos: Array[RigidBody3D] = []
var _mallas: Dictionary = Datos.piso.sueltos
var _lamparas: Array[Dictionary] = []

func _ready() -> void:
	_pared(Vector3.UP, -Datos.PISO)
	_pared(Vector3(0, 0, 1), -Datos.FONDO + 1.0)
	_pared(Vector3(0, 0, -1), -130.0)
	for x: float in [10, 462, 930, 990, 1570]:
		var c := StaticBody3D.new()
		var f := CollisionShape3D.new()
		var b := BoxShape3D.new()
		b.size = Vector3(20, 200, 400)
		f.shape = b
		c.add_child(f)
		c.position = Vector3(x, -100, 0)
		add_child(c)
	for s: Array in SUELTOS:
		var d: Array = FORMAS[s[0]]
		var cuerpo := _cuerpo(d[0], d[1], s[4] if s[0] == "libro" else Color.WHITE, s[0])
		cuerpo.position = Datos.p3(s[1], Datos.PISO - (d[0] as Vector3).y / 2.0 - (2.1 if s[1] == 1284 else 0.0), s[2])
		cuerpo.rotation.y = s[3]
		add_child(cuerpo)
		_cuerpos.append(cuerpo)
		_inicio.append(cuerpo.transform)

func _pared(n: Vector3, d: float) -> void:
	var c := StaticBody3D.new()
	var f := CollisionShape3D.new()
	var w := WorldBoundaryShape3D.new()
	w.plane = Plane(n, d)
	f.shape = w
	c.add_child(f)
	add_child(c)

func _material(color: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/mancha.gdshader")
	m.set_shader_parameter("uTinte", color)
	m.set_shader_parameter("uSuelto", 1.0)
	materiales.append(m)
	return m

func _cuerpo(medida: Vector3, masa: float, color: Color, tipo: String) -> RigidBody3D:
	var c := RigidBody3D.new()
	c.mass = masa
	c.angular_damp = 1.2
	c.linear_damp = 0.4
	c.can_sleep = true
	var f := CollisionShape3D.new()
	var v := MeshInstance3D.new()
	if tipo in ["lata", "botella"]:
		var s := CylinderShape3D.new()
		s.radius = medida.x / 2.0
		s.height = medida.y
		f.shape = s
	else:
		var s := BoxShape3D.new()
		s.size = medida
		f.shape = s
	if _mallas.has(tipo):
		v.mesh = _mallas[tipo]
	else:
		var m := BoxMesh.new()
		m.size = medida
		v.mesh = m
	v.material_override = _material(color)
	c.add_child(f)
	c.add_child(v)
	return c

## Una lámpara que cuelga del techo: un péndulo que se mueve con los golpes y los tiros.
func lampara(nodo: Node3D, pivote: Vector3) -> void:
	_lamparas.append({"n": nodo, "p": pivote, "a": 0.0, "v": 0.0})

func empujar(x: float, fuerza: float) -> void:
	for c in _cuerpos:
		var dx := c.position.x - x
		if absf(dx) < 34.0 and c.position.y < -Datos.PISO + 30.0:
			var k := (1.0 - absf(dx) / 40.0) * fuerza
			c.apply_impulse(Vector3(signf(dx) * k, k * 0.8, randf_range(-0.4, 0.4) * k) * c.mass, Vector3(0, randf_range(0, 2), 0))
	for l in _lamparas:
		var d: float = l.p.x - x
		if absf(d) < 90.0:
			l.v += signf(d if d != 0.0 else 1.0) * fuerza / 70.0 * (1.0 - absf(d) / 90.0)

## Una patada a lo que hay en el piso. Devuelve si movió algo.
func golpe(x: float, dir: int, fuerza: float) -> bool:
	var dio := false
	for c in _cuerpos:
		if absf(c.position.x - x) < 16.0 and absf(c.position.z) < 22.0 and c.position.y < -Datos.PISO + 24.0:
			c.apply_impulse(Vector3(dir * fuerza, fuerza * 0.6, randf_range(-20, 40)) * c.mass, Vector3(0, 1.0, 0))
			dio = true
	return dio

## Los pies de Josefa corren lo que hay en el piso.
func patear(x: float, dir: int, rapidez: float) -> void:
	for c in _cuerpos:
		if absf(c.position.z) < 14.0 and absf(c.position.x - x - dir * 5.0) < 6.0 and c.linear_velocity.length() < rapidez:
			c.apply_impulse(Vector3(dir * rapidez * 0.9, rapidez * 0.35, randf_range(-20, 30)) * c.mass, Vector3(0, 1.0, 0))
			sonido.toca_en("cosa", c.position.x, 0.25, randf_range(0.5, 0.9))

## El tiro que pasa cerca de un objeto lo hace saltar. Devuelve true si le dio.
func tiro(p: Vector2, dir: Vector2) -> bool:
	for c in _cuerpos:
		if absf(c.position.z) < 18.0 and Vector2(c.position.x, -c.position.y).distance_to(p) < 6.0:
			c.apply_impulse(Vector3(dir.x * 170.0, 130.0, randf_range(-50, 50)) * c.mass, Vector3(0, -1.0, 0))
			sonido.toca_en("cosa", p.x, 0.7, 1.4)
			return true
	for l in _lamparas:
		if absf(l.p.x - p.x) < 10.0 and p.y > 55.0 and p.y < 80.0:
			l.v += signf(dir.x) * 3.0
			sonido.toca_en("cosa", p.x, 0.7, 1.8)
			return true
	return false

func casquillo(p: Vector2, mirando: int) -> void:
	var c: RigidBody3D
	if _casquillos.size() < 15:
		c = _cuerpo(Vector3(1.0, 2.0, 1.0), 0.1, Color8(255, 208, 110), "casquillo")
		add_child(c)
	else:
		c = _casquillos.pop_front()
	_casquillos.append(c)
	c.position = Datos.p3(p.x - mirando * 6.0, p.y - 1.0, -2.0)
	c.linear_velocity = Vector3(-mirando * randf_range(20, 50), randf_range(90, 130), randf_range(10, 40))
	c.angular_velocity = Vector3(randf_range(-20, 20), 0, randf_range(-20, 20))

func reiniciar() -> void:
	for i in _cuerpos.size():
		_cuerpos[i].linear_velocity = Vector3.ZERO
		_cuerpos[i].angular_velocity = Vector3.ZERO
		_cuerpos[i].transform = _inicio[i]

func _physics_process(dt: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for l in _lamparas:
		l.v += (-22.0 * l.a - 0.55 * l.v + sin(t * 0.8 + l.p.x) * 0.05) * dt
		l.a = clampf(l.a + l.v * dt, -1.2, 1.2)
		var techo: Vector3 = l.p + Vector3(0, -Datos.TECHO, 0)
		var giro := Basis(Vector3(0, 0, 1), l.a)
		(l.n as Node3D).transform = Transform3D(giro, techo + giro * Vector3(0, Datos.TECHO, 0))
