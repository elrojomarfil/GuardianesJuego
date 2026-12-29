class_name SpriteMundo
extends MeshInstance3D
## Un personaje: el cuadro de la hoja puesto como un panel en z = 0, y su silueta para cortar la luz.

var hoja := ""
var cuadro := Rect2()
var esquina := Vector2.ZERO
var espejo := false
var baja := 0.0 ## cuánto más abajo que el piso se lo dibuja: si la que está parada en un escalón de más arriba es Josefa
var metido := 0.0 ## cuánto se mete el camino hacia el fondo donde está parado, si no va derecho
var hondo := 0.0 ## cuánto se corre del plano del camino: negativo, hacia la cámara
var silueta: Sprite2D
var _hojas := {}
var _puesta := ""

func preparar(nombre: String, textura: Texture2D, relieve: Texture2D, tinta: Color, vp_siluetas: SubViewport) -> void:
	hoja = nombre
	var q := QuadMesh.new()
	mesh = q
	extra_cull_margin = 100.0
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/personaje.gdshader")
	m.set_shader_parameter("uHoja", textura)
	m.set_shader_parameter("uRelieve", relieve)
	material_override = m
	silueta = Sprite2D.new()
	silueta.texture = textura
	silueta.centered = false
	silueta.region_enabled = true
	var s := ShaderMaterial.new()
	s.shader = preload("res://shaders/silueta.gdshader")
	s.set_shader_parameter("uTinta", tinta)
	silueta.material = s
	vp_siluetas.add_child(silueta)

## Le pone los dibujos a un personaje que se preparó sin ellos, porque todavía no se habían bajado.
func viste(textura: Texture2D, relieve: Texture2D) -> void:
	(material_override as ShaderMaterial).set_shader_parameter("uHoja", textura)
	(material_override as ShaderMaterial).set_shader_parameter("uRelieve", relieve)
	silueta.texture = textura

## Pone el cuadro con la esquina de arriba a la izquierda en (x, y) del piso.
func poner(clave: String, x: float, y: float, da_vuelta: bool, golpe := 0.0) -> void:
	var h := _hoja_de(clave)
	if h != _puesta and _hojas.has(h):
		_puesta = h
		(material_override as ShaderMaterial).set_shader_parameter("uHoja", _hojas[h][0])
		(material_override as ShaderMaterial).set_shader_parameter("uRelieve", _hojas[h][1])
		silueta.texture = _hojas[h][0]
	var c: Array = Datos.cuadros[h][clave]
	cuadro = Rect2(c[0], c[1], c[2], c[3])
	esquina = Vector2(roundf(x), roundf(y))
	espejo = da_vuelta
	(mesh as QuadMesh).size = cuadro.size
	position = Datos.p3(esquina.x + cuadro.size.x / 2.0, esquina.y + baja + cuadro.size.y / 2.0, hondo + metido)
	var m := material_override as ShaderMaterial
	m.set_shader_parameter("uCuadro", Vector4(c[0], c[1], c[2], c[3]))
	m.set_shader_parameter("uPos", esquina)
	m.set_shader_parameter("uEspejo", 1.0 if espejo else 0.0)
	m.set_shader_parameter("uGolpe", golpe)
	m.set_shader_parameter("uHondoZ", hondo + metido)
	silueta.region_rect = cuadro
	silueta.flip_h = espejo

## Algunos dibujos del personaje están en otra hoja: se cambia sola cuando hace falta.
func sumar_hoja(nombre: String, textura: Texture2D, relieve: Texture2D) -> void:
	if _hojas.is_empty():
		var m := material_override as ShaderMaterial
		_hojas[hoja] = [m.get_shader_parameter("uHoja"), m.get_shader_parameter("uRelieve")]
	_hojas[nombre] = [textura, relieve]

## Si ya tiene puesta esa hoja.
func tiene_hoja(nombre: String) -> bool:
	return _hojas.has(nombre)

func _hoja_de(clave: String) -> String:
	for h: String in _hojas:
		if Datos.cuadros[h].has(clave):
			return h
	return hoja

## x, y, ancho y alto de un dibujo en su hoja.
func medida(clave: String) -> Array:
	return Datos.cuadros[_hoja_de(clave)][clave]

func acomodar_silueta(cam_x: float) -> void:
	silueta.visible = visible
	silueta.position = Vector2(roundf(esquina.x - cam_x), esquina.y)

## Los que pasan más cerca de la cámara que el camino se ven más grandes y más abajo: su silueta también, y no le corta la luz a la linterna.
func silueta_adelante(cam_x: float, ojo: Vector3) -> void:
	var e := 400.0 / (400.0 + hondo)
	silueta.scale = Vector2(e, e)
	silueta.position = Vector2(ojo.x + (esquina.x - cam_x - ojo.x) * e, ojo.y + (esquina.y + baja - ojo.y) * e)
	(silueta.material as ShaderMaterial).set_shader_parameter("uTinta", Color(0, 1, 0))
