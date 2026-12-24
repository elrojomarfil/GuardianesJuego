class_name Dibujos
extends MeshInstance3D
## Muchos cuadros de una misma hoja en una sola malla, que se arma de nuevo en cada cuadro: los tentáculos, los vecinos de la bajada.
## Se usa así: empezar(), pone(...) las veces que haga falta, y listo().

var hoja := ""
var _p := PackedVector3Array()
var _uv := PackedVector2Array()
var _c := PackedColorArray()
var _malla := ArrayMesh.new()

func preparar(nombre: String, textura: Texture2D, relieve: Texture2D) -> void:
	hoja = nombre
	mesh = _malla
	custom_aabb = AABB(Vector3(-400, -900, -400), Vector3(12000, 1200, 800))
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/dibujos.gdshader")
	m.set_shader_parameter("uHoja", textura)
	m.set_shader_parameter("uRelieve", relieve)
	material_override = m

func empezar() -> void:
	_p.clear()
	_uv.clear()
	_c.clear()

func medida(clave: String) -> Vector2:
	var c: Array = Datos.cuadros[hoja][clave]
	return Vector2(c[2], c[3])

## El cuadro con su esquina de arriba a la izquierda en (x, y). golpe: lo aclara. brilla: luz propia. se_ve: de 0 a 1.
func pone(clave: String, x: float, y: float, z := 0.0, vuelta := false, golpe := 0.0, brilla := 0.0, se_ve := 1.0) -> void:
	var c: Array = Datos.cuadros[hoja][clave]
	x = roundf(x)
	y = roundf(y)
	var u0: float = c[0] + (c[2] if vuelta else 0.0)
	var u1: float = c[0] + (0.0 if vuelta else c[2])
	var k := Color(1.0 if vuelta else 0.0, golpe, brilla, se_ve)
	var v0: float = c[1]
	var v1: float = v0 + c[3]
	var a := Vector3(x, -y, -z)
	var b := Vector3(x + c[2], -(y + c[3]), -z)
	_p.append(a) # las seis esquinas, a mano: hay cientos por cuadro
	_p.append(Vector3(b.x, a.y, a.z))
	_p.append(b)
	_p.append(a)
	_p.append(b)
	_p.append(Vector3(a.x, b.y, a.z))
	_uv.append(Vector2(u0, v0))
	_uv.append(Vector2(u1, v0))
	_uv.append(Vector2(u1, v1))
	_uv.append(Vector2(u0, v0))
	_uv.append(Vector2(u1, v1))
	_uv.append(Vector2(u0, v1))
	for i in 6:
		_c.append(k)

## El cuadro centrado en c, girado y dado vuelta de costado o de cabeza.
func pone_girado(clave: String, c: Vector2, angulo: float, vuelta := false, de_cabeza := false, golpe := 0.0, se_ve := 1.0) -> void:
	var m := medida(clave)
	var n := _p.size()
	pone(clave, 0, 0, 0.0, vuelta, golpe, 0.0, se_ve)
	c = c.round()
	for i in range(n, _p.size()):
		var q := Vector2(_p[i].x, -_p[i].y) - m / 2.0
		if de_cabeza:
			q.y = -q.y
		q = q.rotated(angulo) + c
		_p[i] = Vector3(q.x, -q.y, 0.0)

func listo() -> void:
	_malla.clear_surfaces()
	if _p.is_empty():
		return
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = _p
	a[Mesh.ARRAY_TEX_UV] = _uv
	a[Mesh.ARRAY_COLOR] = _c
	_malla.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)

## Lo mismo con los pedazos del Ente (herramientas/ente.py), que llegan a 12 de radio y tienen pliegues.
func tentaculo_negro(pts: Array, hasta: int, golpe := 0.0, ventosas := true) -> void:
	var junta := 0.0
	var falta := 0.0
	for i in range(1, mini(hasta, pts.size())):
		var a: Vector4 = pts[i - 1]
		var b: Vector4 = pts[i]
		var l := Vector2(b.x - a.x, b.y - a.y).length()
		var d := falta
		while d < l:
			var q := a.lerp(b, d / l)
			var r := clampi(roundi(q.w), 1, 12)
			junta += 1.0
			pone(("aro_%d" if int(junta) % 3 == 0 else "seg_%d") % r, q.x - r - 1.0, q.y - r - 1.0, q.z, false, golpe)
			if ventosas and int(junta) % 3 == 1 and r > 2:
				var v := 3 if r > 6 else 2 if r > 4 else 1
				pone("vent_%d" % v, q.x - v - 1.0, q.y + r * 0.45 - v, q.z - 0.3, false, golpe)
			d += maxf(1.6, q.w * 0.55)
		falta = d - l

## Un tentáculo a lo largo de puntos [x, y, z, grosor]: un disco cada dos píxeles, más finos hacia la punta. hasta: cuántos puntos.
func tentaculo(pts: Array, hasta: int, golpe := 0.0) -> void:
	var junta := 0.0
	for i in range(1, mini(hasta, pts.size())):
		var a: Vector4 = pts[i - 1]
		var b: Vector4 = pts[i]
		var n := maxi(1, ceili(Vector2(b.x - a.x, b.y - a.y).length() / 2.0))
		for k in range(1, n + 1):
			var q := a.lerp(b, float(k) / n)
			var s := "asc_seg_%d" % clampi(roundi(q.w) - 1, 0, 8)
			var m := medida(s)
			pone(s, q.x - m.x / 2.0, q.y - m.y / 2.0, q.z, false, golpe)
			junta += 2.0
			if junta > 6.0 and q.w > 2.0:
				junta = 0.0
				var v := "asc_vent_%d" % (2 if q.w > 3.5 else 1)
				pone(v, q.x - medida(v).x / 2.0, q.y + q.w - 3.0, q.z - 0.3, false, golpe)
