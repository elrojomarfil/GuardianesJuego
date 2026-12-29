class_name Manchas
extends Node3D
## La sangre que vuela y queda pegada en el piso, el techo y las paredes, y la huella de baba del 7 A.

const MAX := 1100
const MAX_GOTAS := 380
var material := ShaderMaterial.new()
var _fijas := MultiMesh.new()
var _vuelan := MultiMesh.new()
var _n := 0
var _baba := 0
var afuera := false ## al aire libre no hay techo ni paredes donde pegarse
var piso := Datos.PISO ## donde rebota lo que cae sin manchar
var _gotas: Array[Dictionary] = []
var _mm_fijas := MultiMeshInstance3D.new()

func _ready() -> void:
	material.shader = preload("res://shaders/mancha.gdshader")
	var q := QuadMesh.new()
	for par: Array in [[_fijas, MAX, _mm_fijas], [_vuelan, MAX_GOTAS, MultiMeshInstance3D.new()]]:
		var m: MultiMesh = par[0]
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.use_colors = true
		m.use_custom_data = true
		m.mesh = q
		m.instance_count = par[1]
		m.visible_instance_count = 0
		var nodo: MultiMeshInstance3D = par[2]
		nodo.multimesh = m
		nodo.material_override = material
		nodo.custom_aabb = AABB(Vector3(-300, -900, -1200), Vector3(14000, 1100, 2400))
		add_child(nodo)

static func _base(u: Vector3, v: Vector3, n: Vector3) -> Basis:
	return Basis(u, v, n)

func _pone(m: MultiMesh, i: int, c: Vector3, b: Basis, color: Color, brillo: float, con_luz: float) -> void:
	m.set_instance_transform(i, Transform3D(b, c))
	m.set_instance_color(i, color)
	m.set_instance_custom_data(i, Color(brillo, con_luz, 0, 0))

func _fija(c: Vector3, b: Basis, color: Color, brillo := 0.0, con_luz := 0.0) -> void:
	var i := _n
	if i >= MAX: # se pisan las más viejas, sin tocar la huella
		i = _baba + (_n - _baba) % (MAX - _baba)
	_n += 1
	_pone(_fijas, i, c, b, color, brillo, con_luz)
	_fijas.visible_instance_count = mini(_n, MAX)

## La huella de baba verde del 7 A, hasta el baño.
func huella_de_baba() -> void:
	var x := 1012
	var i := 0
	while x < 1500:
		var w := 4 + (i * 13) % 6
		var z := 14.0 + sin(i * 0.37) * 13.0 + ((x - 1420) * 0.55 if x > 1420 else 0.0)
		var d := 3 + i % 3
		var k := Color8(48, 120, 48) if i % 3 else Color8(72, 144, 72)
		_fija(Datos.p3(x + w / 2.0, Datos.PISO - 0.5, z + 2.0 - d / 2.0), _base(Vector3(w, 0, 0), Vector3(0, 0, -d), Vector3.UP), k, 0.0, 1.1)
		if i % 4 == 1:
			_fija(Datos.p3(x + 3, Datos.PISO - 0.5, z - 5.0), _base(Vector3(2, 0, 0), Vector3(0, 0, -2), Vector3.UP), k, 0.0, 1.1)
		x += 5 + (i * 7) % 5
		i += 1
	_baba = _n

func limpiar_sangre() -> void:
	_n = _baba
	_fijas.visible_instance_count = _n
	_gotas.clear()

static func color_sangre() -> Color:
	var r := randf()
	return Color8(120, 14, 30) if r < 0.45 else Color8(176, 40, 58) if r < 0.75 else Color8(200, 114, 108) if r < 0.92 else Color8(125, 255, 166)

## La de los poseídos es verde oscura.
static func color_savia() -> Color:
	var r := randf()
	return Color8(34, 74, 34) if r < 0.5 else Color8(60, 120, 50) if r < 0.85 else Color8(70, 200, 90)

## De quién es la sangre: "" (Ramírez), "josefa" o "poseido".
func salpica(x: float, y: float, n: int, fuerza: float, de := "") -> void:
	for i in n:
		if _gotas.size() >= MAX_GOTAS:
			return
		var a := randf() * TAU
		var v := randf_range(40, 190) * fuerza
		_gotas.append({"p": Vector3(x, y, randf_range(-6, 6)), "v": Vector3(cos(a) * v, sin(a) * v - 60.0 * fuerza, randf_range(-60, 90) * fuerza), "s": randf_range(2, 4.5) if randf() < 0.35 else 1.2, "c": Color(randf_range(0.32, 0.5), 0.03, 0.04) if de == "josefa" else color_savia() if de == "poseido" else color_sangre()})

## Lo que salta de un golpe: sale para dir, en abanico, y mancha el piso de ese lado.
func chorro(x: float, y: float, dir: int, n: int, fuerza: float, de := "") -> void:
	for i in n:
		if _gotas.size() >= MAX_GOTAS:
			return
		var a := randf_range(-0.9, 0.5)
		var v := randf_range(40, 170) * fuerza
		_gotas.append({"p": Vector3(x + dir * 3.0, y, randf_range(-5, 5)), "v": Vector3(cos(a) * v * dir, sin(a) * v - 20.0, randf_range(-50, 50) * fuerza), "s": randf_range(2, 4.5) if randf() < 0.35 else 1.2, "c": Color(randf_range(0.32, 0.5), 0.03, 0.04) if de == "josefa" else color_savia() if de == "poseido" else color_sangre()})

## Lo que va perdiendo uno que quedó tirado en x.
func charco_de(x: float, n: int, ancho: float) -> void:
	for i in n:
		_pega(Vector3(x + randf_range(-ancho, ancho) * randf(), Datos.PISO, randf_range(-7, 7)), "piso", randf_range(1.5, 4.0), color_savia())

## Agua, polvo o escombro: vuela, cae y desaparece sin manchar.
func suelta(p: Vector3, v: Vector3, s: float, c: Color, vida := 1.0, pesa := 1.0, brillo := 0.0) -> void:
	if _gotas.size() < MAX_GOTAS:
		_gotas.append({"p": p, "v": v, "s": s, "c": c, "vida": vida, "pesa": pesa, "brillo": brillo})

## Un agujero negro en el canto de un escalón.
func hueco(p: Vector2, ancho: float, alto: float) -> void:
	_fija(Datos.p3(p.x, p.y + alto / 2.0, -14.0), _base(Vector3(ancho, 0, 0), Vector3(0, alto, 0), Vector3(0, 0, 1)), Color(0.02, 0.025, 0.02))

## Pisa el agua en x.
func chapoteo(x: float, n: int) -> void:
	for i in n:
		suelta(Vector3(x + randf_range(-5, 5), Datos.PISO - 1.0, randf_range(-8, 8)), Vector3(randf_range(-25, 25), randf_range(-80, -30), randf_range(-14, 14)), 1.0, Color(0.6, 0.74, 0.84), randf_range(0.35, 0.6), 0.6)

func charco(x: float) -> void:
	for i in 40:
		_pega(Vector3(x + randf_range(-60, 60), Datos.PISO, randf_range(-26, 30)), "piso", randf_range(1.5, 6), color_sangre())

func _pega(p: Vector3, donde: String, s: float, c: Color) -> void:
	var brillo := 0.9 if c.g > 0.8 else 0.0
	var k := c * randf_range(0.8, 1.1)
	k.a = 1.0
	var e := randf_range(0.2, 0.7) # apenas despegadas, para que no titilen entre ellas
	match donde:
		"piso": _fija(Datos.p3(p.x, Datos.PISO - e, p.z), _base(Vector3(s * 2.0, 0, 0), Vector3(0, 0, -s), Vector3.UP), k, brillo)
		"techo": _fija(Datos.p3(p.x, Datos.TECHO + e, p.z), _base(Vector3(s * 2.0, 0, 0), Vector3(0, 0, s), Vector3.DOWN), k, brillo)
		"lado":
			var l := 1.0 if p.x < 1200.0 else -1.0
			var h := s * 2.0 + randf() * 6.0
			_fija(Datos.p3((Planta.W0 + e if l > 0 else Planta.W1 - e), p.y + h / 2.0, p.z), _base(Vector3(0, 0, -s * l), Vector3(0, h, 0), Vector3(l, 0, 0)), k, brillo)
		_:
			var h := s
			_fija(Datos.p3(p.x, p.y, Datos.FONDO - e), _base(Vector3(s, 0, 0), Vector3(0, h, 0), Vector3(0, 0, 1)), k, brillo)
			if randf() < 0.6: # chorrea
				var c2 := randf_range(2, 11)
				_fija(Datos.p3(p.x, p.y + c2 / 2.0, Datos.FONDO - e), _base(Vector3(1, 0, 0), Vector3(0, c2, 0), Vector3(0, 0, 1)), k * Color(0.8, 0.8, 0.8), brillo)

func paso(dt: float) -> void:
	var i := _gotas.size() - 1
	while i >= 0:
		var g := _gotas[i]
		g.v.y += 420.0 * dt * float(g.get("pesa", 1.0))
		g.p += g.v * dt
		var p: Vector3 = g.p
		if g.has("vida"):
			g.vida -= dt
			if p.y > piso:
				g.p.y = piso
				g.v = Vector3(g.v.x * 0.5, g.v.y * -0.3, g.v.z * 0.5)
			if g.vida <= 0.0:
				_gotas.remove_at(i)
			i -= 1
			continue
		var donde := "piso" if p.y >= Datos.PISO else "" if afuera else "techo" if p.y <= Datos.TECHO else "lado" if p.x > 950.0 and (p.x <= Planta.W0 or p.x >= Planta.W1) else "fondo" if p.z >= Datos.FONDO else ""
		if donde != "":
			_pega(p, donde, g.s, g.c)
			_gotas.remove_at(i)
		i -= 1
	_vuelan.visible_instance_count = _gotas.size()
	for j in _gotas.size():
		var g := _gotas[j]
		_pone(_vuelan, j, Datos.p3(g.p.x, g.p.y, g.p.z), Basis.from_scale(Vector3(g.s, g.s, 1)), g.c, float(g.get("brillo", 0.9 if g.c.g > 0.8 else 0.0)), 0.0)
